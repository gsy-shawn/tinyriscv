OUTPUT_ARCH( "riscv" )      /* 输出目标架构 */
ENTRY(_start)               /* 入口函数 */


MEMORY        /* 定义内存区域 */
{
  flash (wxa!ri) : ORIGIN = 0x00000000, LENGTH = 32K
  ram (wxa!ri) :   ORIGIN = 0x10000000, LENGTH = 32K
}


SECTIONS    /* 内存段 */
{
   __stack_size = DEFINED(__stack_size) ? __stack_size : 8K;      /* 默认栈大小为8K */

  .init           :           /* start.S 的 _start、trap_entry.S 的 trap_entry 都在 .text.entry，必须保留 */
  {
    KEEP (*(SORT_NONE(.init)))  /* KEEP() 告诉链接器即使 --gc-sections 垃圾回收也不能删这段 */
  } >flash AT>flash           /* >flash AT>flash：VMA（运行地址）和 LMA（加载地址）都在 flash */

  .text           :
  {
    *(.text.unlikely .text.unlikely.*)
    *(.text.startup .text.startup.*)
    *(.text .text.*)
    *(.gnu.linkonce.t.*)
  } >flash AT>flash 

  . = ALIGN(4);

  PROVIDE (__etext = .);    /* 定义代码段末尾符号，三个别名兼容不同工具链习惯。PROVIDE 的意思是"如果别处没定义这个符号，就在这里定义"。 */
  PROVIDE (_etext = .);
  PROVIDE (etext = .);

  .preinit_array  :       /* C++ 全局构造函数/析构函数的列表。tinyriscv 跑纯 C，这些段基本是空的，保留是为了工具链兼容性。 */
  {
    PROVIDE_HIDDEN (__preinit_array_start = .);
    KEEP (*(.preinit_array))
    PROVIDE_HIDDEN (__preinit_array_end = .);
  } >flash AT>flash 

  .init_array     :
  {
    PROVIDE_HIDDEN (__init_array_start = .);
    KEEP (*(SORT_BY_INIT_PRIORITY(.init_array.*) SORT_BY_INIT_PRIORITY(.ctors.*)))
    KEEP (*(.init_array EXCLUDE_FILE (*crtbegin.o *crtbegin?.o *crtend.o *crtend?.o ) .ctors))
    PROVIDE_HIDDEN (__init_array_end = .);
  } >flash AT>flash 

  .fini_array     :
  {
    PROVIDE_HIDDEN (__fini_array_start = .);
    KEEP (*(SORT_BY_INIT_PRIORITY(.fini_array.*) SORT_BY_INIT_PRIORITY(.dtors.*)))
    KEEP (*(.fini_array EXCLUDE_FILE (*crtbegin.o *crtbegin?.o *crtend.o *crtend?.o ) .dtors))
    PROVIDE_HIDDEN (__fini_array_end = .);
  } >flash AT>flash 

  .ctors          :
  {
    /* gcc uses crtbegin.o to find the start of
       the constructors, so we make sure it is
       first.  Because this is a wildcard, it
       doesn't matter if the user does not
       actually link against crtbegin.o; the
       linker won't look for a file to match a
       wildcard.  The wildcard also means that it
       doesn't matter which directory crtbegin.o
       is in.  */
    KEEP (*crtbegin.o(.ctors))
    KEEP (*crtbegin?.o(.ctors))
    /* We don't want to include the .ctor section from
       the crtend.o file until after the sorted ctors.
       The .ctor section from the crtend file contains the
       end of ctors marker and it must be last */
    KEEP (*(EXCLUDE_FILE (*crtend.o *crtend?.o ) .ctors))
    KEEP (*(SORT(.ctors.*)))
    KEEP (*(.ctors))
  } >flash AT>flash 

  .dtors          :
  {
    KEEP (*crtbegin.o(.dtors))
    KEEP (*crtbegin?.o(.dtors))
    KEEP (*(EXCLUDE_FILE (*crtend.o *crtend?.o ) .dtors))
    KEEP (*(SORT(.dtors.*)))
    KEEP (*(.dtors))
  } >flash AT>flash 

  .lalign         :           /* _data_lma（Load Memory Address）：.data 的初始值存在 flash 哪里 */
  {
    . = ALIGN(4);
    PROVIDE( _data_lma = . );
  } >flash AT>flash 

  .dalign         :           /* _data（Virtual Memory Address）：.data 的运行时地址在 ram 哪里 */
  {
    . = ALIGN(4);
    PROVIDE( _data = . );
  } >ram AT>flash 

  .data          :             /* __global_pointer$ 是 gp 寄存器的初始值，指向 .data 区中部（+0x800），这样 I 型指令的 ±2KB 立即数能覆盖整个小数据区，编译器的 lw t0, offset(gp) 一条指令就能访问全局变量。 */
  {
    *(.rdata)
    *(.rodata .rodata.*)
    *(.gnu.linkonce.r.*)
    *(.data .data.*)
    *(.gnu.linkonce.d.*)
    . = ALIGN(8);
    PROVIDE( __global_pointer$ = . + 0x800 ); /* 0x800 是 .data 区中部 */
    *(.sdata .sdata.*)
    *(.gnu.linkonce.s.*)
    . = ALIGN(8);
    *(.srodata.cst16)
    *(.srodata.cst8)
    *(.srodata.cst4)
    *(.srodata.cst2)
    *(.srodata .srodata.*)
  } >ram AT>flash 

  . = ALIGN(4);
  PROVIDE( _edata = . );
  PROVIDE( edata = . );

  PROVIDE( _fbss = . );
  PROVIDE( __bss_start = . );
  .bss            :         /* .bss 存无初值的全局变量（C 里 int x; 默认为 0）。因为初值全是 0，.bin 文件里不存它们（省空间），启动时 start.S 用循环清零： */
  {
    *(.sbss*)
    *(.gnu.linkonce.sb.*)
    *(.bss .bss.*)
    *(.gnu.linkonce.b.*)
    *(COMMON)
    . = ALIGN(4);
  } >ram AT>ram 

  . = ALIGN(8);
  PROVIDE( _end = . );
  PROVIDE( end = . );

  /* 上电之后启动main，使用这块空间，初始化之后使用vTaskStartScheduler进入死循环，该空间
      将作为堆栈使用，riscv要求栈帧16字节对齐，但是在这里并不是链接脚本显式保证的，把栈画在内存的最顶端
      中断栈复用main函数的栈 */
  .stack ORIGIN(ram) + LENGTH(ram) - __stack_size :
  {
    PROVIDE( _heap_end = . );
    . = __stack_size;
    PROVIDE( _sp = . );
    __freertos_irq_stack_top = .;
  } >ram AT>ram

}
