/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_olivermcmillen34_speedtrap (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);
    reg btn_last;
    always @(posedge clk) begin
        btn_last <= ui_in[0];
    end
    wire press = ui_in[0] &&! btn_last;
    reg[3:0] show;
    reg[6:0] seg; 
        always @(*) begin
       case (show)
           4'd0: seg = 7'b0111111;
           4'd1: seg = 7'b0000110;
           4'd2: seg = 7'b1011011;
           4'd3: seg = 7'b1001111;
           4'd4: seg = 7'b1100110;
           4'd5: seg = 7'b1101101;
           4'd6: seg = 7'b1111101;
           4'd7: seg = 7'b0000111;
           4'd8: seg = 7'b1111111;
           4'd9: seg = 7'b1100111;
           4'd10: seg = 7'b1110011;
           4'd11: seg = 7'b1110001;
           default: seg = 7'b0000000;
       endcase
        end
           reg [3:0] level;
reg [21:0] limit;

always @(*) begin
    case (level)
        4'd1: limit = 22'd2500000;
        4'd2: limit = 22'd2000000;
        4'd3: limit = 22'd1600000;
        4'd4: limit = 22'd1280000;
        4'd5: limit = 22'd1024000;
        4'd6: limit = 22'd819200;
        4'd7: limit = 22'd655360;
        4'd8: limit = 22'd524288;
        4'd9: limit = 22'd419430;
        default: limit = 22'd2500000;
    endcase
end
    reg [21:0] tick;
    always @(posedge clk) begin
        if (!rst_n || tick >= limit) begin
            tick<=0;
        end
        else begin tick <= tick + 1;
        end
    end
    wire go = (tick == limit);
     reg [3:0] q;
    always @(posedge clk) begin
        if (!rst_n) begin
            q<=4'd0;
        end
        else if ( go && q == 4'd9) begin
            q<=4'd0;
    end
        else if (go) begin q <= q + 4'd1;
        end
    end
    reg [1:0] state;
    always@(posedge clk) begin
        if (!rst_n) begin
        state <= 2'd0;
        level <= 4'd1;
        end
 else if (press && state == 2'd0) begin
        if (q == 4'd7) state <= 2'd1;
        else state <= 2'd2;
    end
        else if (press && state == 2'd1) begin
            state <= 2'd0;
            if (level == 4'd9) level<= 4'd1;
            else level <= level + 4'd1;
        end
        else if (press && state == 2'd2) begin 
            state <= 2'd0;
            level <= 4'd1;
        end
    end
    always @(*) begin
        if (state == 2'd0) show = q;
        else if ( state == 2'd1) show = 4'd10;
        else show = 4'd11;
    end
    
  // All output pins must be assigned. If not used, assign to 0.
    assign uo_out  = {1'b0, seg};  // Example: ou_out is the sum of ui_in and uio_in
  assign uio_out = 0;
  assign uio_oe  = 0;

  // List all unused inputs to prevent warnings
            wire _unused = &{ena, ui_in, uio_in, 1'b0};

endmodule
