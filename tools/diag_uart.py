'''
串口下载诊断工具
用途：区分 "NACK" 到底是超时(FPGA没回应)还是真的收到NAK(CRC失败)
用法：python diag_uart.py COM9 [波特率]
'''

import os
import sys
import time
import serial

ACK = bytes([0x06])
NAK = bytes([0x15])
FIRST_PACKET_LEN = 131


def calc_crc16(data):
    crc = 0xFFFF
    for pos in data:
        crc ^= pos
        for i in range(8):
            if (crc & 1) != 0:
                crc >>= 1
                crc ^= 0xA001
            else:
                crc >>= 1
    return crc


def build_packet0(bin_path):
    packet = [0] * FIRST_PACKET_LEN
    packet[0] = 0
    name = os.path.basename(bin_path)
    for i, c in enumerate(name):
        packet[1 + i] = ord(c)
    size = os.path.getsize(bin_path)
    packet[61] = (size >> 24) & 0xff
    packet[62] = (size >> 16) & 0xff
    packet[63] = (size >> 8) & 0xff
    packet[64] = (size >> 0) & 0xff
    crc = calc_crc16(packet[1:129])
    packet[129] = (crc >> 0) & 0xff
    packet[130] = (crc >> 8) & 0xff
    return bytes(packet)


def main():
    port = sys.argv[1]
    baud = int(sys.argv[2]) if len(sys.argv) > 2 else 115200
    bin_path = sys.argv[3] if len(sys.argv) > 3 else '..\\tests\\example\\gpio\\gpio.bin'

    print('port     :', port)
    print('baudrate :', baud)
    print('bin file :', bin_path)

    ser = serial.Serial(port=port, baudrate=baud, bytesize=serial.EIGHTBITS,
                        parity=serial.PARITY_NONE, stopbits=serial.STOPBITS_ONE,
                        timeout=0.1)
    if not ser.is_open:
        print('串口打开失败')
        return

    # 清空残留缓冲
    ser.reset_input_buffer()
    ser.reset_output_buffer()

    pkt = build_packet0(bin_path)
    print('packet0 前 8 字节:', ' '.join('%02x' % b for b in pkt[:8]))
    print('文件大小:', os.path.getsize(bin_path))

    ser.write(pkt)
    print('已发送 packet0 (%d 字节)，等待应答 ...' % len(pkt))

    resp = b''
    deadline = time.time() + 3.0
    while time.time() < deadline:
        chunk = ser.read(64)
        if chunk:
            resp += chunk
            break

    if not resp:
        print('\n=== 结果：超时，FPGA 完全没有回应 ===')
        print('可能原因（按可能性排序）：')
        print('  1. uart_debug_pin 没有拉高 -> 检查 AG28 引脚电平')
        print('  2. 串口号选错 -> 试 COM8（CP210x 那个）')
        print('  3. TX/RX 接反 -> 板子 TX 接 PC RX，板子 RX 接 PC TX')
        print('  4. FPGA 没烧 bitstream 或 clk_wiz 未锁相')
    elif resp[0] == ACK[0]:
        print('\n=== 结果：ACK (0x06)，通信正常 ===')
        print('说明波特率匹配，可以直接用主下载脚本')
    elif resp[0] == NAK[0]:
        print('\n=== 结果：NAK (0x15)，收到数据但 CRC 校验失败 ===')
        print('最可能原因：波特率不匹配')
        print('  本板 clk_wiz 输出 100MHz，脚本用 50MHz 的分频系数 0x1B8')
        print('  实际波特率约 230400，PC 端却用 115200')
        print('  验证方法：python diag_uart.py %s 230400' % port)
    else:
        print('\n=== 结果：收到未知字节:', ' '.join('%02x' % b for b in resp[:16]))
        print('几乎可以确定是波特率不匹配（收到乱码）')
        print('  验证方法：python diag_uart.py %s 230400' % port)

    ser.close()


if __name__ == '__main__':
    if len(sys.argv) < 2:
        print('Usage: python diag_uart.py COMx [baudrate] [bin_file]')
    else:
        main()
