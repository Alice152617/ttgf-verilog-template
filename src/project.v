/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_example #(
    parameter integer MAIN_GREEN_T   = 1500000000,
    parameter integer BRANCH_GREEN_T = 750000000,
    parameter integer YELLOW_T       = 250000000,
    parameter integer ALL_RED_T      = 50000000
) (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

  localparam [2:0] MAIN_GREEN   = 3'd0;
  localparam [2:0] MAIN_YELLOW  = 3'd1;
  localparam [2:0] TO_BRANCH    = 3'd2;
  localparam [2:0] BRANCH_GREEN = 3'd3;
  localparam [2:0] BRANCH_YELLOW = 3'd4;
  localparam [2:0] TO_MAIN      = 3'd5;

  reg [2:0] state;
  reg [31:0] timer;
  reg [5:0] lights;

  always @(posedge clk) begin
    if (!rst_n) begin
      state <= MAIN_GREEN;
      timer <= 32'd0;
    end else begin
      case (state)
        MAIN_GREEN: begin
          if (timer >= MAIN_GREEN_T - 1) begin
            timer <= 32'd0;
            if (ui_in[0])
              state <= MAIN_YELLOW;
          end else begin
            timer <= timer + 1'b1;
          end
        end

        MAIN_YELLOW: begin
          if (timer >= YELLOW_T - 1) begin
            state <= TO_BRANCH;
            timer <= 32'd0;
          end else begin
            timer <= timer + 1'b1;
          end
        end

        TO_BRANCH: begin
          if (timer >= ALL_RED_T - 1) begin
            state <= BRANCH_GREEN;
            timer <= 32'd0;
          end else begin
            timer <= timer + 1'b1;
          end
        end

        BRANCH_GREEN: begin
          if (timer >= BRANCH_GREEN_T - 1) begin
            state <= BRANCH_YELLOW;
            timer <= 32'd0;
          end else begin
            timer <= timer + 1'b1;
          end
        end

        BRANCH_YELLOW: begin
          if (timer >= YELLOW_T - 1) begin
            state <= TO_MAIN;
            timer <= 32'd0;
          end else begin
            timer <= timer + 1'b1;
          end
        end

        TO_MAIN: begin
          if (timer >= ALL_RED_T - 1) begin
            state <= MAIN_GREEN;
            timer <= 32'd0;
          end else begin
            timer <= timer + 1'b1;
          end
        end

        default: begin
          state <= MAIN_GREEN;
          timer <= 32'd0;
        end
      endcase
    end
  end

  always @* begin
    lights = 6'b100001;
    case (state)
      MAIN_GREEN:    lights = 6'b100001;
      MAIN_YELLOW:   lights = 6'b100010;
      TO_BRANCH:     lights = 6'b100100;
      BRANCH_GREEN:  lights = 6'b001100;
      BRANCH_YELLOW: lights = 6'b010100;
      TO_MAIN:       lights = 6'b100100;
      default:       lights = 6'b100001;
    endcase
  end

  assign uo_out  = {2'b00, lights};
  assign uio_out = 8'b0;
  assign uio_oe  = 8'b0;

  wire _unused = &{ena, uio_in, 1'b0};

endmodule
