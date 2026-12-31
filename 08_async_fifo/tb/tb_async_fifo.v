`timescale 1ns/1ps

module tb_async_fifo;
parameter A_SIZE=3, D_SIZE=8, F_DEPTH=8, P_SIZE=4;
reg w_clk, r_clk, w_rstn, r_rstn, w_inc, r_inc;
reg [D_SIZE-1:0] w_data;
wire [D_SIZE-1:0] r_data;
wire w_full, r_empty;
integer write_count, read_count;

ASYNC_FIFO #(
    .A_SIZE(A_SIZE), .D_SIZE(D_SIZE),
    .F_DEPTH(F_DEPTH), .P_SIZE(P_SIZE)
) DUT (
    .w_clk(w_clk), .r_clk(r_clk),
    .w_rstn(w_rstn), .r_rstn(r_rstn),
    .w_inc(w_inc), .r_inc(r_inc),
    .w_data(w_data), .r_data(r_data),
    .w_full(w_full), .r_empty(r_empty)
);

// 100 MHz write domain and 40 MHz read domain
always #5 w_clk = ~w_clk;
always #12.5 r_clk = ~r_clk;

initial begin
    w_clk=0; r_clk=0;
    w_rstn=0; r_rstn=0;
    w_inc=0; r_inc=0;
    w_data=0;
    write_count=0;
    read_count=0;
    #30;
    w_rstn=1;
    r_rstn=1;
end

always @(negedge w_clk) begin
    if (!w_rstn) begin
        w_inc=0;
        w_data=0;
    end else begin
        w_inc=(write_count<9);
        w_data=8'hA0+write_count;
    end
end

// Record only writes actually accepted by the FIFO.
always @(posedge w_clk) begin
    if (w_rstn && w_inc && !w_full) begin
        $display("WRITE data=%h time=%0t", w_data, $time);
        write_count=write_count+1;
    end
end

always @(negedge r_clk) begin
    if (!r_rstn)
        r_inc=0;
    else
        r_inc=(read_count<9) && !r_empty;
end

// Memory read is asynchronous: r_data is sampled BEFORE r_addr
// advances at this edge. Compare only on an accepted read.
always @(posedge r_clk) begin
    if (r_rstn && r_inc && !r_empty) begin
        if (r_data !== (8'hA0+read_count)) begin
            $display("FAIL expected=%h got=%h at %0t",
                     (8'hA0+read_count),r_data,$time);
            $stop;
        end
        $display("READ data=%h time=%0t",r_data,$time);
        read_count=read_count+1;
        if (read_count==9) begin
            $display("PASS: all 9 bytes read in order");
            #1;
            $stop;
        end
    end
end

initial begin
    #2000;
    $display("FAIL: simulation timeout");
    $stop;
end
endmodule
