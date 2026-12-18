`timescale 1ns/1ps
// File-driven self-checking testbench.
// Reads data/vectors.txt  : case_id reset enable input_a input_b expected
// Writes results/observed_output.csv and prints PASS/FAIL per vector.
// Token rules (documented constraints):
//   inputs  : "0" or "1" valid; "x" = missing/empty field (driven as X, never replaced)
//             anything else (e.g. "2") violates the 1-bit constraint -> vector REJECTED, DUT not driven
//   expected: "0", "1", "x" (output must be unknown, not silently 0/1) or "REJECT"
module tb_controller;
    reg  reset, enable, input_a, input_b;
    wire output_y;
    controller dut (.reset(reset), .enable(enable), .input_a(input_a),
                    .input_b(input_b), .output_y(output_y));

    integer fd, fo, rc, n_pass, n_fail, n_total;
    reg [63:0] id, t_rst, t_en, t_a, t_b, t_exp, t_obs;
    reg ok_r, ok_e, ok_a, ok_b;
    reg v_r, v_e, v_a, v_b;

    task decode(input [63:0] tok, output ok, output v);
        begin
            ok = 1'b1;
            if      (tok == "0") v = 1'b0;
            else if (tok == "1") v = 1'b1;
            else if (tok == "x") v = 1'bx;
            else begin ok = 1'b0; v = 1'bx; end
        end
    endtask

    initial begin
        $dumpfile("results/waves.vcd");
        $dumpvars(0, tb_controller);
        n_pass = 0; n_fail = 0; n_total = 0;
        fd = $fopen("data/vectors.txt", "r");
        fo = $fopen("results/observed_output.csv", "w");
        if (fd == 0) begin $display("ERROR: cannot open data/vectors.txt"); $finish; end
        $fdisplay(fo, "case_id,reset,enable,input_a,input_b,expected_output,observed_output,result");
        while (!$feof(fd)) begin
            rc = $fscanf(fd, "%s %s %s %s %s %s\n", id, t_rst, t_en, t_a, t_b, t_exp);
            if (rc == 6) begin
                n_total = n_total + 1;
                decode(t_rst, ok_r, v_r); decode(t_en, ok_e, v_e);
                decode(t_a,   ok_a, v_a); decode(t_b,  ok_b, v_b);
                if (ok_r && ok_e && ok_a && ok_b) begin
                    reset = v_r; enable = v_e; input_a = v_a; input_b = v_b;
                    #10;
                    if      (output_y === 1'b0) t_obs = "0";
                    else if (output_y === 1'b1) t_obs = "1";
                    else                        t_obs = "x";
                end else begin
                    t_obs = "REJECT";
                    $display("[%0s] constraint violation: input not a 1-bit 0/1/x value -> REJECTED", id);
                end
                if (t_obs == t_exp) begin
                    n_pass = n_pass + 1;
                    $display("[%0s] PASS  in=%0s%0s%0s%0s expected=%0s observed=%0s", id, t_rst, t_en, t_a, t_b, t_exp, t_obs);
                    $fdisplay(fo, "%0s,%0s,%0s,%0s,%0s,%0s,%0s,PASS", id, t_rst, t_en, t_a, t_b, t_exp, t_obs);
                end else begin
                    n_fail = n_fail + 1;
                    $display("[%0s] FAIL  in=%0s%0s%0s%0s expected=%0s observed=%0s", id, t_rst, t_en, t_a, t_b, t_exp, t_obs);
                    $fdisplay(fo, "%0s,%0s,%0s,%0s,%0s,%0s,%0s,FAIL", id, t_rst, t_en, t_a, t_b, t_exp, t_obs);
                end
            end
        end
        $display("SUMMARY: total=%0d pass=%0d fail=%0d", n_total, n_pass, n_fail);
        $fclose(fd); $fclose(fo);
        $finish;
    end
endmodule
