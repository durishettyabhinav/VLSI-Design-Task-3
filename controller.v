// SYNTHETIC PRACTICE DESIGN - fictional digital controller, not a real client design.
// Behaviour inferred from practice-data.csv (all 16 truth-table rows):
//   output_y = 1 only when reset=0 AND enable=1 AND input_a=1 AND input_b=1
//   reset is active-high and has priority over everything else.
// Combinational (no clock) because expected_output depends only on current inputs.
module controller (
    input  wire reset,
    input  wire enable,
    input  wire input_a,
    input  wire input_b,
    output wire output_y
);
    assign output_y = (~reset) & enable & input_a & input_b;
endmodule
