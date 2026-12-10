 /*                                                                      
 Copyright 2019 Blue Liang, liangkangnan@163.com
                                                                         
 Licensed under the Apache License, Version 2.0 (the "License");         
 you may not use this file except in compliance with the License.        
 You may obtain a copy of the License at                                 
                                                                         
     http://www.apache.org/licenses/LICENSE-2.0                          
                                                                         
 Unless required by applicable law or agreed to in writing, software    
 distributed under the License is distributed on an "AS IS" BASIS,       
 WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 See the License for the specific language governing permissions and     
 limitations under the License.                                          
 */

//码值	        含义	        PC	    if_id	            id_ex
//000	        正常运行	    走	    走	                走          
//001	        总线占用	    停	    走（收 NOP）	     走             hold pc总线被jtag/uart抢占，只影响取指
//010	        保留档位	    停	    冲刷	            走          
//011	        跳转/中断/除法	停	    冲刷	            冲刷            hold id两级都冲刷，rib仍在读取，旧路径不执行

//该模块并不会输出hold if

`include "defines.v"

// 控制模块
// 发出跳转、暂停流水线信号

module ctrl(

    input wire rst,

    // from ex，执行级决定跳转
    input wire jump_flag_i,
    input wire[`InstAddrBus] jump_addr_i,
    input wire hold_flag_ex_i,//除法运算未完成

    // from rib
    input wire hold_flag_rib_i,

    // from jtag
    input wire jtag_halt_flag_i,

    // from clint
    input wire hold_flag_clint_i,

    output reg[`Hold_Flag_Bus] hold_flag_o,

    // to pc_reg
    output reg jump_flag_o,
    output reg[`InstAddrBus] jump_addr_o

    );


    always @ (*) begin
        jump_addr_o = jump_addr_i;
        jump_flag_o = jump_flag_i;
        // 默认不暂停
        hold_flag_o = `Hold_None;   //默认不暂停
        // 按优先级处理不同模块的请求，跳转是透明转发的，已取指的指令作废，除法未算完，等待中断
        if (jump_flag_i == `JumpEnable || hold_flag_ex_i == `HoldEnable || hold_flag_clint_i == `HoldEnable) begin
            // 暂停整条流水线
            hold_flag_o = `Hold_Id;
        end else if (hold_flag_rib_i == `HoldEnable) begin
            // 暂停PC，即取指地址不变，cpu独享取指时拉低，其他情况这一排都会hold，hold时，取指时指令会变成NOP，所以只需要PC别乱跑就行
            hold_flag_o = `Hold_Pc;
        end else if (jtag_halt_flag_i == `HoldEnable) begin//调试器要求cpu停下
            // 暂停整条流水线
            hold_flag_o = `Hold_Id;
        end else begin
            hold_flag_o = `Hold_None;
        end
    end

endmodule
