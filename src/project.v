`default_nettype none

module tt_um_counter (
    input  wire [7:0] ui_in,    // 固定输入
    output wire [7:0] uo_out,   // 固定输出
    input  wire [7:0] uio_in,   // 双向 IO 输入通路
    output wire [7:0] uio_out,  // 双向 IO 输出通路
    output wire [7:0] uio_oe,   // 双向使能：1=输出，0=输入
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n     // 低电平复位
);

    reg [7:0] cnt;
    // 计数器：复位清零，时钟上升沿 +1
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt <= 8'd0;
        end else begin
            cnt <= cnt + 8'd1;
        end
    end

    assign uo_out  = cnt;
    assign uio_out = 8'd0;
    assign uio_oe  = 8'd0;

    // 标记未使用信号，消除综合警告
    wire _unused = &{ena, ui_in, uio_in, 1'b0};

endmodule
