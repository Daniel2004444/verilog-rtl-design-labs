module FIFO_RD #(
    parameter A_SIZE = 3,
    parameter P_SIZE = 4
)(
    input wire CLK,
    input wire RST,
    input wire rinc,
    input wire [P_SIZE-1:0] wptr_sync,
    output reg rempty,
    output wire [A_SIZE-1:0] raddr,
    output wire [P_SIZE-1:0] rptr
);

reg [P_SIZE-1:0] rbin;
wire [P_SIZE-1:0] rbin_next;
wire [P_SIZE-1:0] rptr_next;
wire empty_condition;

assign rbin_next = rbin + (rinc && !rempty);
assign raddr = rbin[A_SIZE-1:0];
assign rptr = rbin ^ (rbin >> 1);
assign rptr_next = rbin_next ^ (rbin_next >> 1);

assign empty_condition = (rptr_next == wptr_sync);

always @(posedge CLK or negedge RST)
begin
    if (!RST)
    begin
        rbin <= 0;
        rempty <= 1'b1;
    end
    else
    begin
        rbin <= rbin_next;
        rempty <= empty_condition;
    end
end

endmodule
