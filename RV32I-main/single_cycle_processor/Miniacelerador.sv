module miniacelerador (
    input  logic signed [7:0]  acr_x1,
    input  logic signed [7:0]  acr_w1,
    input  logic signed [7:0]  acr_x2,
    input  logic signed [7:0]  acr_w2,
    output logic signed [31:0] acr_o
);
    logic signed [15:0] p1;
    logic signed [15:0] p2;

    logic signed [16:0] soma;

    always_comb begin
        p1 = acr_x1 * acr_w1;
        p2 = acr_x2 * acr_w2;

        soma = 17'(p1) + 17'(p2);

        if (soma > 17'sd0) begin
            acr_o = 32'(soma);
        end else begin
            acr_o = 32'sd0;
        end
    end
endmodule
