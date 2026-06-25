`timescale 1ns / 1ps

`define dm_word 3'b000
`define dm_halfword 3'b001
`define dm_halfword_unsigned 3'b010
`define dm_byte 3'b011
`define dm_byte_unsigned 3'b100

module DM_480(
    input           clk,
    input           rstn,
    input           DMWr,
    input [31:0]    addr,
    input [31:0]    din,
    input [2:0]     DMType,
    input [15:0]    sw_i,
    output reg [31:0] dout,
    output [31:0]   seg7_data
    );

    reg [7:0] dmem[511:0];
    reg [31:0] seg7_reg;

    wire is_switch_addr = (addr == 32'hffff0004);
    wire is_seg7_addr   = (addr == 32'hffff000c);
    wire is_dmem_addr   = (addr[31:9] == 23'b0);
    wire [8:0] dmem_addr = addr[8:0];

    assign seg7_data = seg7_reg;

    integer i;
    initial begin
        for(i=0;i<=511;i=i+1)
            dmem[i]=0;
        seg7_reg=0;
    end

    always@(posedge clk or negedge rstn) begin
       if(!rstn&&!sw_i[1]) begin
          for(i=0;i<=511;i=i+1)
             dmem[i]=0;
          seg7_reg=0;
       end
       else if(DMWr==1'b1&&sw_i[1]==1'b0) begin
          if(is_seg7_addr)
             seg7_reg<=din;
          else if(is_dmem_addr) begin
             case(DMType)
             `dm_byte:dmem[dmem_addr]<=din[7:0];
             `dm_halfword:begin
                dmem[dmem_addr]<=din[7:0];
                dmem[dmem_addr+1]<=din[15:8];
             end
             `dm_word:begin
                dmem[dmem_addr]<=din[7:0];
                dmem[dmem_addr+1]<=din[15:8];
                dmem[dmem_addr+2]<=din[23:16];
                dmem[dmem_addr+3]<=din[31:24];
             end
             endcase
          end
       end
    end

    always@(*) begin
       if(is_switch_addr)
          dout={16'b0,sw_i};
       else if(is_seg7_addr)
          dout=seg7_reg;
       else if(!is_dmem_addr)
          dout=32'b0;
       else begin
          case(DMType)
          `dm_byte: dout={{24{dmem[dmem_addr][7]}},dmem[dmem_addr][7:0]};
          `dm_halfword: dout={{16{dmem[dmem_addr+1][7]}},dmem[dmem_addr+1][7:0],dmem[dmem_addr][7:0]};
          `dm_word: dout={dmem[dmem_addr+3][7:0],dmem[dmem_addr+2][7:0],dmem[dmem_addr+1][7:0],dmem[dmem_addr][7:0]};
          `dm_byte_unsigned:dout={{24{1'b0}},dmem[dmem_addr][7:0]};
          `dm_halfword_unsigned:dout={{16{1'b0}},dmem[dmem_addr+1][7:0],dmem[dmem_addr][7:0]};
          default:dout={dmem[dmem_addr+3][7:0],dmem[dmem_addr+2][7:0],dmem[dmem_addr+1][7:0],dmem[dmem_addr][7:0]};
          endcase
       end
    end
endmodule
