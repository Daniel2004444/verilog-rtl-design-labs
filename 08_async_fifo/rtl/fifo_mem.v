module fifo_mem #(
    parameter A_SIZE = 3,
    parameter D_SIZE = 8,
    parameter F_DEPTH = 8,
    parameter P_SIZE = 4
)(
    input wire w_clk,
    input wire w_rstn,
    input wire w_full,
    input wire w_inc,
    input wire [A_SIZE-1:0] w_addr,
    input wire [A_SIZE-1:0] r_addr,
    input wire [D_SIZE-1:0] w_data,
    output wire [D_SIZE-1:0] r_data
);

reg [D_SIZE-1:0] value [F_DEPTH-1:0];
integer i;

// Write only when requested and not full.
always @(posedge w_clk or negedge w_rstn)
begin
    if (!w_rstn)
    begin
        for (i = 0; i < F_DEPTH; i = i + 1)
            value[i] <= 0;
    end
    else if (w_inc && !w_full)
    begin
        value[w_addr] <= w_data;
    end
end

// Asynchronous read: data is valid only when FIFO is not empty.
assign r_data = value[r_addr];

endmodule
