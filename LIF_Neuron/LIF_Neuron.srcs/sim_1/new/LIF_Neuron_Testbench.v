`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/12/17 22:17:48
// Design Name: 
// Module Name: LIF_Neuron_Testbench
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module LIF_Neuron_Testbench(

   
    );
     // 定义输入和输出信号
    reg clk;
    reg reset;
    reg spike_in;
    wire spike_out;
    reg [7:0] i;

    // 实例化 LIF_Neuron 模块
    LIF_Neuron dut (
      .clk(clk),
      .reset(reset),
      .spike_in(spike_in),
      .spike_out(spike_out)
    );

    // 时钟生成
    always begin
        #5 clk = ~clk; // 时钟周期为 10 个时间单位
    end

    // 测试过程
    initial begin
        // 初始化信号
        clk = 0;
        reset = 1;
        spike_in = 0;

        // 复位
        #10 reset = 0;

        // 测试输入脉冲和状态转换
        for (i = 0; i < 100; i = i + 1) begin
            #10 spike_in = 1; // 发送输入脉冲
            #10 spike_in = 0; // 移除输入脉冲
        end
        #100 $finish;  // 结束测试

        // 观察输出和状态
        $monitor("Time: %0t, spike_in: %b, spike_out: %b, membrane_voltage: %d, refractory_count: %d, state: %b", $time, spike_in, spike_out, dut.membrane_voltage, dut.refractory_count, dut.state);
    end

endmodule
