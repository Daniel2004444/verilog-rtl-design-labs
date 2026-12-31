module ASYNC_FIFO #(
    parameter A_SIZE = 3,
    parameter D_SIZE = 8,
    parameter F_DEPTH = 8,
    parameter P_SIZE = 4
)(
    input wire w_clk,
    input wire r_clk,
    input wire w_rstn,
    input wire r_rstn,
    input wire w_inc,
    input wire r_inc,
    input wire [D_SIZE-1:0] w_data,
    output wire [D_SIZE-1:0] r_data,
    output wire w_full,
    output wire r_empty
);

wire [A_SIZE-1:0] w_addr, r_addr;
wire [P_SIZE-1:0] wptr, rptr;
wire [P_SIZE-1:0] wptr_sync, rptr_sync;

fifo_mem #(
    .A_SIZE(A_SIZE), .D_SIZE(D_SIZE),
    .F_DEPTH(F_DEPTH), .P_SIZE(P_SIZE)
) MEM (
    .w_clk(w_clk), .w_rstn(w_rstn),
    .w_full(w_full), .w_inc(w_inc),
    .w_addr(w_addr), .r_addr(r_addr),
    .w_data(w_data), .r_data(r_data)
);

FIFO_WR #(.A_SIZE(A_SIZE), .P_SIZE(P_SIZE)) WR (
    .CLK(w_clk), .RST(w_rstn), .winc(w_inc),
    .rptr_sync(rptr_sync), .wfull(w_full),
    .waddr(w_addr), .wptr(wptr)
);

FIFO_RD #(.A_SIZE(A_SIZE), .P_SIZE(P_SIZE)) RD (
    .CLK(r_clk), .RST(r_rstn), .rinc(r_inc),
    .wptr_sync(wptr_sync), .rempty(r_empty),
    .raddr(r_addr), .rptr(rptr)
);

DF_SYNC #(.P_SIZE(P_SIZE), .N_STAGES(2)) SYNC_W2R (
    .CLK(r_clk), .RST(r_rstn),
    .ASYNC(wptr), .SYNC(wptr_sync)
);

DF_SYNC #(.P_SIZE(P_SIZE), .N_STAGES(2)) SYNC_R2W (
    .CLK(w_clk), .RST(w_rstn),
    .ASYNC(rptr), .SYNC(rptr_sync)
);

endmodule
