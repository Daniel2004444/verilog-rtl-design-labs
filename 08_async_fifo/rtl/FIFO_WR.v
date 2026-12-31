module FIFO_WR #(
    parameter A_SIZE = 3,
    parameter P_SIZE = 4
)(
    input wire CLK,
    input wire RST,
    input wire winc,
    input wire [P_SIZE-1:0] rptr_sync,
    output reg wfull,
    output wire [A_SIZE-1:0] waddr,
    output wire [P_SIZE-1:0] wptr
);

reg [P_SIZE-1:0] wbin;
wire [P_SIZE-1:0] wbin_next;
wire [P_SIZE-1:0] wptr_next;
wire full_condition;

assign wbin_next = wbin + (winc && !wfull);
assign waddr = wbin[A_SIZE-1:0];
assign wptr = wbin ^ (wbin >> 1);
assign wptr_next = wbin_next ^ (wbin_next >> 1);

// In Gray code, FULL requires inversion of the two highest bits.
assign full_condition =
    (wptr_next == {~rptr_sync[P_SIZE-1:P_SIZE-2],
                    rptr_sync[P_SIZE-3:0]});

always @(posedge CLK or negedge RST)
begin
    if (!RST)
    begin
        wbin <= 0;
        wfull <= 0;
    end
    else
    begin
        wbin <= wbin_next;
        wfull <= full_condition;
    end
end

endmodule
