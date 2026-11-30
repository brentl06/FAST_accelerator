`timescale 1ns / 1ps

// Scanned 8-digit status display for the Nexys A7 (segments and anodes active low).
//   AN7 AN6 AN5 AN4 | AN3 AN2     | AN1 AN0
//   E/- O/- b/- C/- | frame count | descriptor count   (hex, mod 256)
// E = network error, O = marker overflow, b = frame busy, C = camera overflow,
// '-' = flag clear. DP on AN0 blinks about once per 1.3 s as a clock heartbeat.
// status = {AN7..AN0, DP, CG, CF, CE, CD, CC, CB, CA}, matching orb_board.xdc.
// Every input is registered once here; the outputs are registered and
// constrained with set_false_path in orb_board.xdc.
module ssd_status #(
    parameter int SCAN_BITS = 17,   // 2^14 clk per digit = 164 us, refresh ~763 Hz at 100 MHz
    parameter int BEAT_BITS = 27    // heartbeat toggles every 2^26 clk = 0.67 s
)(
    input  logic       clk,
    input  logic       reset,
    input  logic [7:0] descriptor_count,
    input  logic       frame_done,
    input  logic       network_error,
    input  logic       marker_overflow,
    input  logic       frame_busy,
    input  logic       camera_overflow,
    output logic [15:0] status
);
    logic [7:0] count_q, frames;
    logic [3:0] flags_q;
    logic done_q, done_d;
    logic [BEAT_BITS-1:0] scan = '0;   // free-running; power-up value only
    logic [2:0] digit;
    logic [3:0] nibble;
    logic [6:0] seg;      // {g,f,e,d,c,b,a}, active high
    logic [6:0] seg_q;
    logic [7:0] an_q;
    logic dp_q;

    function automatic logic [6:0] hex7(input logic [3:0] v);
        case (v)
            4'h0: return 7'b0111111; 4'h1: return 7'b0000110;
            4'h2: return 7'b1011011; 4'h3: return 7'b1001111;
            4'h4: return 7'b1100110; 4'h5: return 7'b1101101;
            4'h6: return 7'b1111101; 4'h7: return 7'b0000111;
            4'h8: return 7'b1111111; 4'h9: return 7'b1101111;
            4'hA: return 7'b1110111; 4'hB: return 7'b1111100;
            4'hC: return 7'b0111001; 4'hD: return 7'b1011110;
            4'hE: return 7'b1111001; default: return 7'b1110001; // F
        endcase
    endfunction

    localparam logic [6:0] CH_E = 7'b1111001, CH_O = 7'b0111111,
                           CH_B = 7'b1111100, CH_C = 7'b0111001, CH_DASH = 7'b1000000;

    assign digit = scan[SCAN_BITS-1 -: 3];

    always_comb begin
        nibble = '0;
        seg = CH_DASH;
        case (digit)
            3'd0: begin nibble = count_q[3:0]; seg = hex7(nibble); end
            3'd1: begin nibble = count_q[7:4]; seg = hex7(nibble); end
            3'd2: begin nibble = frames[3:0];  seg = hex7(nibble); end
            3'd3: begin nibble = frames[7:4];  seg = hex7(nibble); end
            3'd4: seg = flags_q[0] ? CH_C : CH_DASH;
            3'd5: seg = flags_q[1] ? CH_B : CH_DASH;
            3'd6: seg = flags_q[2] ? CH_O : CH_DASH;
            default: seg = flags_q[3] ? CH_E : CH_DASH;
        endcase
    end

    always_ff @(posedge clk) begin
        // Input stage: one flop per source signal.
        count_q <= descriptor_count;
        flags_q <= {network_error, marker_overflow, frame_busy, camera_overflow};
        done_q  <= frame_done;
        done_d  <= done_q;
        scan    <= scan + 1'b1;
        if (reset)
            frames <= '0;
        else if (done_q && !done_d)
            frames <= frames + 1'b1;
        // Output stage.
        seg_q <= ~seg;
        an_q  <= ~(8'd1 << digit);
        dp_q  <= ~(digit == 3'd0 && scan[BEAT_BITS-1]);
    end

    assign status = {an_q, dp_q, seg_q};
endmodule
