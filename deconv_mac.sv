module mac_array #(
    parameter int unsigned P_ICH = 4,
    parameter int unsigned A_BIT = 8,
    parameter int unsigned W_BIT = 8,
    parameter int unsigned B_BIT = 32
) (
    input  logic                    clk,
    input  logic                    rst_n,
    input  logic                    en,
    input  logic                    dat_vld,
    input  logic                    clr,
    input  logic        [A_BIT-1:0] x_vec  [P_ICH],
    input  logic signed [W_BIT-1:0] w_vec  [P_ICH],
    output logic signed [B_BIT-1:0] acc
);

    logic signed [B_BIT-1:0] psum;
    logic signed[B_BIT-1:0] mult_res[P_ICH];

    
    always_comb begin
        psum = '0;
        for (int i = 0; i < P_ICH; i++) begin
            
            mult_res[i] = $signed(x_vec[i]) * w_vec[i];
            psum = psum + mult_res[i];
        end
    end

    logic signed [B_BIT-1:0] acc_r;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            acc_r <= '0;
        end else if (en) begin
            if (dat_vld) begin
                if (clr) begin
                    acc_r <= psum;
                end else begin
                    acc_r <= acc_r + psum;
                end
            end else if (clr) begin 
                acc_r <= '0;
            end
        end
    end

    assign acc = acc_r;

endmodule