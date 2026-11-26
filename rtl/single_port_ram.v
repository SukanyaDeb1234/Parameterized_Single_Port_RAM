`timescale 1ns / 1ps
module single_port_ram #(
  parameter ADDR_WIDTH = 7,
parameter DATA_WIDTH = 16
)(
    input wire clk,
    input wire cs,
    input wire we,
    input wire oe,

    input wire [ADDR_WIDTH-1:0] addr,

    inout wire [DATA_WIDTH-1:0] data
);

    // Calculate memory depth
    localparam DEPTH = (1 << ADDR_WIDTH);

    // Memory array declaration
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];


    // Synchronous write operation
    always @(posedge clk) begin
        if (cs && we) begin
            mem[addr] <= data;
        end
    end


    // Combinational read operation
    assign data = (cs && !we && oe) ?
                  mem[addr] :
                  {DATA_WIDTH{1'bz}};

endmodule