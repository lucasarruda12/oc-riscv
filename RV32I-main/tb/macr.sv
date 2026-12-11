`timescale 1ns/1ps

module tb_macr;

 logic signed [7:0]  x1, w1, x2, w2;
    logic signed [31:0] y;

    miniacelerador dut (
        .acr_x1 (x1),
        .acr_w1 (w1),
        .acr_x2 (x2),
        .acr_w2 (w2),
        .acr_o  (y)
    );

    task automatic testar(
        input logic signed [7:0]  in_x1,
        input logic signed [7:0]  in_w1,
        input logic signed [7:0]  in_x2,
        input logic signed [7:0]  in_w2,
        input logic signed [31:0] esperado
    );
        x1 = in_x1;
        w1 = in_w1;
        x2 = in_x2;
        w2 = in_w2;
        #10;

        if (y !== esperado) begin
            $error("FALHA: x1=%0d, w1=%0d, x2=%0d, w2=%0d | Obtido=%0d, Esperado=%0d",
                   x1, w1, x2, w2, y, esperado);
        end else begin
            $display("OK   : (%0d * %0d) + (%0d * %0d) -> ReLU = %0d",
                     x1, w1, x2, w2, y);
        end
    endtask

    initial begin
      $dumpfile("wave.vcd"); 
      $dumpvars(0, tb_macr);

        testar(3, 4, 2, 5, 22);

        testar(-5, 4, 2, 3, 0);

        testar(4, -3, 6, 2, 0);

        testar(-10, -3, -2, 5, 20);

        testar(-128, -128, -128, -128, 32768);

        testar(-128, 127, -128, 127, 0);
    end

endmodule
