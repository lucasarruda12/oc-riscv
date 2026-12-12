/***************************************************************************
* Module: AcceleratorInterface.sv
*
* Description:
*
* Interface do miniacelerador com registradores internos.
*   acc_load rs1, rs2 : guarda um par (x = rs1[7:0], w = rs2[7:0]).
*                       O primeiro acc_load preenche (x1, w1), o segundo (x2, w2).
*   acc_exec rd       : y = max(0, x1*w1 + x2*w2) com os operandos guardados.
*                       Depois dele, o proximo acc_load volta a preencher (x1, w1).
***************************************************************************/

module AcceleratorInterface
(
    input  logic               clk_i,
    input  logic               reset_i,
    input  logic               load_i,   // acc_load
    input  logic               exec_i,   // acc_exec
    input  logic signed [7:0]  x_i,      // rs1[7:0]
    input  logic signed [7:0]  w_i,      // rs2[7:0]
    output logic signed [31:0] result_o
);
    logic signed [7:0] x1_q, w1_q, x2_q, w2_q;
    logic slot_q; // 0: proximo acc_load vai para o par 1; 1: para o par 2

    always_ff @(posedge clk_i, posedge reset_i)
    begin
        if (reset_i)
        begin
            x1_q   <= '0;
            w1_q   <= '0;
            x2_q   <= '0;
            w2_q   <= '0;
            slot_q <= 1'b0;
        end
        else if (load_i)
        begin
            if (!slot_q)
            begin
                x1_q <= x_i;
                w1_q <= w_i;
            end
            else
            begin
                x2_q <= x_i;
                w2_q <= w_i;
            end
            slot_q <= ~slot_q;
        end
        else if (exec_i)
        begin
            slot_q <= 1'b0;
        end
    end

    miniacelerador acc
    (
        .acr_x1 (x1_q),
        .acr_w1 (w1_q),
        .acr_x2 (x2_q),
        .acr_w2 (w2_q),
        .acr_o  (result_o)
    );

endmodule
