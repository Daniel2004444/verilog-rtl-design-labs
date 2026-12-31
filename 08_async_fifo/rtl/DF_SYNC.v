module DF_SYNC #(
    parameter P_SIZE = 4,
    parameter N_STAGES = 2
)(
    input wire CLK,
    input wire RST,
    input wire [P_SIZE-1:0] ASYNC,
    output wire [P_SIZE-1:0] SYNC
);

reg [N_STAGES-1:0] sync_reg [P_SIZE-1:0];
integer i;

always @(posedge CLK or negedge RST)
begin
    if (!RST)
    begin
        for (i = 0; i < P_SIZE; i = i + 1)
            sync_reg[i] <= 0;
    end
    else
    begin
        for (i = 0; i < P_SIZE; i = i + 1)
            sync_reg[i] <= {sync_reg[i][N_STAGES-2:0], ASYNC[i]};
    end
end

genvar j;
generate
    for (j = 0; j < P_SIZE; j = j + 1)
    begin: OUTPUT_BITS
        assign SYNC[j] = sync_reg[j][N_STAGES-1];
    end
endgenerate

endmodule
