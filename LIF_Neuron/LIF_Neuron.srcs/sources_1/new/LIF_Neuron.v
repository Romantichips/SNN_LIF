`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/12/17 22:13:18
// Design Name: 
// Module Name: LIF_Neuron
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


module LIF_Neuron(
    input wire clk,           // 时钟信号
    input wire reset,         // 复位信号
    input wire spike_in,      // 输入脉冲信号
    output reg spike_out    // 输出脉冲信号
    );
    parameter V_THRESH = 20;  // 阈值电压
    parameter V_RESET = 0;   // 复位电压
    parameter TAU = 2;      // 时间常数
    parameter DELTA_T = 1;   // 时间步长
    parameter REF_PERIOD = 5; // 不应期长度，以时钟周期为单位
    parameter NUM_STATES = 4; // 状态数量

    reg [7:0] membrane_voltage;  // 膜电压，使用 8 位表示，可根据需要调整精度
    reg [3:0] refractory_count; // 不应期计数器，使用 4 位表示，可根据 REF_PERIOD 调整精度
    reg in_refractory;        // 处于不应期标志

    // 状态定义，使用独热码
    localparam IDLE         = 4'b0001; //表示初始化状态
    localparam INTEGRATING  = 4'b0010; //表示操作期状态
    localparam FIRING       = 4'b0100; //表示点火状态
    localparam REFRACTORY   = 4'b1000; //表示不应期状态

    reg [NUM_STATES-1:0] state;          // 状态寄存器，使用独热码

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            membrane_voltage <= V_RESET;  // 复位时将膜电压设置为复位电压
            refractory_count <= 0;      // 复位不应期计数器
            in_refractory <= 0;        // 复位不应期标志
            spike_out <= 0;            // 复位时无输出脉冲
            state <= IDLE;            // 复位状态为空闲
        end else begin
            case (state)
                IDLE: begin
                    if (spike_in) begin
                        membrane_voltage <= membrane_voltage + 5;  // 输入脉冲到达时，膜电压增加
                        state <= INTEGRATING;               // 进入积分状态
                    end else begin
                        state <= IDLE;                    // 保持空闲状态
                    end
                end
                INTEGRATING: begin
                    if (spike_in) begin
                        membrane_voltage <= membrane_voltage + 5;  // 输入脉冲到达时，膜电压增加
                    end else begin
                        membrane_voltage <= membrane_voltage - (membrane_voltage >> TAU);  // 漏电，根据时间常数衰减
                    end
                    if (membrane_voltage >= V_THRESH) begin
                        membrane_voltage <= V_RESET;  // 达到阈值电压时，复位膜电压
                        spike_out <= 1;            // 输出脉冲
                        refractory_count <= REF_PERIOD; // 开始不应期，设置不应期计数器
                        in_refractory <= 1;        // 进入不应期
                        state <= FIRING;           // 进入激发状态
                    end else begin
                        state <= INTEGRATING;       // 继续积分状态
                    end
                end
                FIRING: begin
                    spike_out <= 0;            // 激发状态下无输出脉冲
                    state <= REFRACTORY;       // 进入不应期状态
                end
                REFRACTORY: begin
                    refractory_count <= refractory_count - 1; // 处于不应期，计数器递减
                    if (refractory_count == 0) begin
                        in_refractory <= 0;        // 不应期结束
                        state <= IDLE;            // 回到空闲状态
                    end else begin
                        state <= REFRACTORY;       // 继续不应期状态
                    end
                end
            endcase
        end
    end




endmodule
