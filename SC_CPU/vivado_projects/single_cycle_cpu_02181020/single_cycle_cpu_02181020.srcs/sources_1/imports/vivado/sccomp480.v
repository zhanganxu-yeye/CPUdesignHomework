`timescale 1ns / 1ps

`define WDSel_FromALU 2'b00
`define WDSel_FromMEM 2'b01
`define WDSel_FromPC 2'b10

`define NPC_PLUS4   3'b000
`define NPC_BRANCH  3'b001
`define NPC_JUMP    3'b010
`define NPC_JALR    3'b100

`define ALUOp_nop 5'b00000
`define ALUOp_lui 5'b00001
`define ALUOp_auipc 5'b00010
`define ALUOp_add 5'b00011
`define ALUOp_sub 5'b00100
`define ALUOp_bne 5'b00101
`define ALUOp_blt 5'b00110
`define ALUOp_bge 5'b00111
`define ALUOp_bltu 5'b01000
`define ALUOp_bgeu 5'b01001
`define ALUOp_slt 5'b01010
`define ALUOp_sltu 5'b01011
`define ALUOp_xor 5'b01100
`define ALUOp_or 5'b01101
`define ALUOp_and 5'b01110
`define ALUOp_sll 5'b01111
`define ALUOp_srl 5'b10000
`define ALUOp_sra 5'b10001
`define ALUOp_slti 5'b10010
`define ALUOp_sltiu 5'b10011

module sccomp480(clk, rstn, sw_i, disp_seg_o, disp_an_o);
    input clk;
    input rstn;
    input [15:0] sw_i;
    output [7:0] disp_an_o;
    output [7:0] disp_seg_o;

    reg [31:0] clkdiv;
    wire Clk_CPU;

    always @(posedge clk or negedge rstn) begin
        if (!rstn) clkdiv <= 0;
        else clkdiv <= clkdiv + 1'b1;
    end

    assign Clk_CPU=(sw_i[15]) ? clkdiv[27] : clkdiv[24];

    reg [63:0] display_data;
    reg [5:0] led_data_addr;
    reg [63:0] led_disp_data;
    parameter LED_DATA_NUM = 48;
    reg [63:0] LED_DATA[47:0];

    initial begin
        LED_DATA[0]= 64'hFFFFFFFEFEFEFEFE;
        LED_DATA[1]= 64'hFFFEFEFEFEFEFFFF;
        LED_DATA[2]= 64'hDEFEFEFEFFFFFFFF;
        LED_DATA[3]= 64'hCEFEFEFFFFFFFFFF;
        LED_DATA[4]= 64'hC2FFFFFFFFFFFFFF;
        LED_DATA[5]= 64'hC1FEFFFFFFFFFFFF;
        LED_DATA[6]= 64'hF1FCFFFFFFFFFFFF;
        LED_DATA[7]= 64'hFDF8F7FFFFFFFFFF;
        LED_DATA[8]= 64'hFFF8F3FFFFFFFFFF;
        LED_DATA[9]= 64'hFFFBF1FEFFFFFFFF;
        LED_DATA[10]= 64'hFFFFF9F8FFFFFFFF;
        LED_DATA[11]= 64'hFFFFFDF8F7FFFFFF;
        LED_DATA[12]= 64'hFFFFFFF9F1FFFFFF;
        LED_DATA[13]= 64'hFFFFFFFFF1FCFFFF;
        LED_DATA[14]= 64'hFFFFFFFFF9F8FFFF;
        LED_DATA[15]= 64'hFFFFFFFFFFF8F3FF;
        LED_DATA[16]= 64'hFFFFFFFFFFFBF1FE;
        LED_DATA[17]= 64'hFFFFFFFFFFFFF9BC;
        LED_DATA[18]= 64'hFFFFFFFFFFFFBDBC;
        LED_DATA[19]= 64'hFFFFFFFFBFBFBFBD;
        LED_DATA[20]= 64'hFFFFBFBFBFBFBFFF;
        LED_DATA[21]= 64'hFFBFBFBFBFBFFFFF;
        LED_DATA[22]= 64'hAFBFBFBFFFFFFFFF;
        LED_DATA[23]= 64'h2737FFFFFFFFFFFF;
        LED_DATA[24]= 64'h277777FFFFFFFFFF;
        LED_DATA[25]= 64'h7777777777FFFFFF;
        LED_DATA[26]= 64'hFFFF7777777777FF;
        LED_DATA[27]= 64'hFFFFFF7777777777;
        LED_DATA[28]= 64'hFFFFFFFFFF777771;
        LED_DATA[29]= 64'hFFFFFFFFFFFF7770;
        LED_DATA[30]= 64'hFFFFFFFFFFFFFFC8;
        LED_DATA[31]= 64'hFFFFFFFFFFFFF7CE;
        LED_DATA[32]= 64'hFFFFFFFFFFFFC7CF;
        LED_DATA[33]= 64'hFFFFFFFFFFDEC7FF;
        LED_DATA[34]= 64'hFFFFFFFFF7CEDFFF;
        LED_DATA[35]= 64'hFFFFFFFFC7CFFFFF;
        LED_DATA[36]= 64'hFFFFFFFEC7EFFFFF;
        LED_DATA[37]= 64'hFFFFFFCECFFFFFFF;
        LED_DATA[38]= 64'hFFFFE7CEFFFFFFFF;
        LED_DATA[39]= 64'hFFFFC7CFFFFFFFFF;
        LED_DATA[40]= 64'hFFDEC7FFFFFFFFFF;
        LED_DATA[41]= 64'hF7CEDFFFFFFFFFFF;
        LED_DATA[42]= 64'hA7CFFFFFFFFFFFFF;
        LED_DATA[43]= 64'hA7AFFFFFFFFFFFFF;
        LED_DATA[44]= 64'hAFBFBFBFFFFFFFFF;
        LED_DATA[45]= 64'hBFBFBFBFBFFFFFFF;
        LED_DATA[46]= 64'hFFFFBFBFBFBFBFFF;
        LED_DATA[47]= 64'hFFFFFFFFBFBFBFBD;
    end

    always @(posedge Clk_CPU or negedge rstn) begin
        if(!rstn) begin
            led_data_addr <= 6'd0;
            led_disp_data <= 64'b1;
        end
        else if(sw_i[0] == 1'b1) begin
            if(led_data_addr == LED_DATA_NUM) begin
                led_data_addr <= 6'd0;
                led_disp_data <= 64'b1;
            end
            led_disp_data <= LED_DATA[led_data_addr];
            led_data_addr <= led_data_addr + 1'b1;
        end
        else led_data_addr <= led_data_addr;
    end

    wire [31:0] instr;
    reg [31:0] reg_data;
    reg [31:0] alu_disp_data;
    reg [31:0] dmem_data;
    wire [31:0] seg7_data;
    wire cpu_seg7_active = (seg7_data != 32'b0);

    always @(*) begin
        if (cpu_seg7_active) begin
            display_data = {32'b0, seg7_data};
        end
        else begin
            if (sw_i[0] == 1'b0) begin
                case(sw_i[14:11])
                    4'b1000: display_data = {32'b0, instr};
                    4'b0100: display_data = {32'b0, reg_data};
                    4'b0010: display_data = {32'b0, alu_disp_data};
                    4'b0001: display_data = {32'b0, dmem_data};
                    default: display_data = {32'b0, instr};
                endcase
            end
            else begin
                display_data = led_disp_data;
            end
        end
    end

    parameter IM_CODE_NUM = 60;
    reg [31:0] pc;
    wire [31:0] rom_addr = pc[31:2];
    dist_mem_gen_0 IP_core_480(.a(rom_addr),.spo(instr));

    wire [6:0] Op = instr[6:0];
    wire [6:0] Funct7 = instr[31:25];
    wire [2:0] Funct3 = instr[14:12];
    wire [4:0] rs1 = instr[19:15];
    wire [4:0] rs2 = instr[24:20];
    wire [4:0] rd = instr[11:7];
    wire [11:0] iimm = instr[31:20];
    wire [11:0] simm = {instr[31:25],instr[11:7]};
    wire [4:0] iimm_shamt = instr[24:20];
    wire [19:0] jimm = {instr[31],instr[19:12],instr[20],instr[30:21]};
    wire [11:0] bimm = {instr[31],instr[7],instr[30:25],instr[11:8]};
    wire [19:0] uimm = instr[31:12];

    wire Zero;
    wire RegWrite;
    wire MemWrite;
    wire [5:0] EXTOp;
    wire [4:0] ALUOp;
    wire ALUSrc;
    wire [2:0] DMType;
    wire [1:0] WDSel;
    wire [2:0] NPCOp;

    ctrl_480 U_CTRL_480(
        .Op(Op),
        .Funct3(Funct3),
        .Funct7(Funct7),
        .Zero(Zero),
        .RegWrite(RegWrite),
        .MemWrite(MemWrite),
        .EXTOp(EXTOp),
        .ALUOp(ALUOp),
        .NPCOp(NPCOp),
        .ALUSrc(ALUSrc),
        .DMType(DMType),
        .WDSel(WDSel)
    );

    wire [31:0] immout;
    EXT_480 U_EXT_480(
        .iimm_shamt(iimm_shamt),
        .iimm(iimm),
        .simm(simm),
        .bimm(bimm),
        .uimm(uimm),
        .jimm(jimm),
        .EXTOp(EXTOp),
        .immout(immout)
    );

    wire [31:0] RD1;
    wire [31:0] RD2;
    wire [31:0] WD;
    reg [4:0] reg_addr;
    parameter MAXREGNUM = 15;

    RF_480 U_RF_480(
        .clk(Clk_CPU),
        .rstn(rstn),
        .RFWr(RegWrite),
        .A1(rs1),
        .A2(rs2),
        .A3(rd),
        .WD(WD),
        .sw_i(sw_i),
        .RD1(RD1),
        .RD2(RD2)
    );

    always@(posedge Clk_CPU or negedge rstn) begin
        if(!rstn) begin
            reg_addr = 5'd0;
            reg_data = U_RF_480.rf[reg_addr];
        end
        else if(sw_i[13]==1'b1) begin
            reg_addr = reg_addr + 1'b1;
            reg_data = U_RF_480.rf[reg_addr];
            if (reg_addr == MAXREGNUM)
                reg_addr = 5'd0;
        end
        else reg_addr = reg_addr;
    end

    wire signed [31:0] A;
    wire signed [31:0] B;
    wire signed [31:0] aluout;
    reg [2:0] alu_addr = 0;

    assign A=RD1;
    alu_mux_480 U_alu_mux_480(
        .immout(immout),
        .RD2(RD2),
        .ALUSrc(ALUSrc),
        .B(B)
    );

    alu_480 U_alu_480(
        .clk(clk),
        .rstn(rstn),
        .A(A),
        .B(B),
        .rom_addr(pc),
        .ALUOp(ALUOp),
        .C(aluout),
        .Zero(Zero)
    );

    always@(posedge Clk_CPU or negedge rstn) begin
        if(!rstn) alu_addr=3'b000;
        else if(sw_i[12]==1'b1) begin
            if(alu_addr==3'b100) begin
                alu_addr=3'b000;
                alu_disp_data=32'hffffffff;
            end
            else begin
                case(alu_addr)
                3'b001:alu_disp_data=U_alu_480.A;
                3'b010:alu_disp_data=U_alu_480.B;
                3'b011:alu_disp_data=U_alu_480.C;
                3'b100:alu_disp_data=U_alu_480.Zero;
                default:alu_disp_data=32'hFFFFFFFF;
                endcase
                alu_addr=alu_addr+1'b1;
            end
        end
        else alu_disp_data=alu_disp_data;
    end

    wire [31:0] dm_addr = aluout;
    wire [31:0] dm_din = RD2;
    wire [31:0] dm_dout;
    reg [8:0] dmem_addr=0;
    parameter DM_DATA_NUM=16;

    DM_480 U_DM_480(
        .clk(Clk_CPU),
        .rstn(rstn),
        .DMWr(MemWrite),
        .addr(dm_addr),
        .din(dm_din),
        .DMType(DMType),
        .sw_i(sw_i),
        .dout(dm_dout),
        .seg7_data(seg7_data)
    );

    always@(posedge Clk_CPU or negedge rstn) begin
        if(!rstn) begin
            dmem_addr=9'b0;
            dmem_data={24'b0,U_DM_480.dmem[dmem_addr][7:0]};
        end
        else if (sw_i[11]==1'b1) begin
            dmem_addr = dmem_addr+1'b1;
            dmem_data = {dmem_addr[7:0],20'b0,U_DM_480.dmem[dmem_addr][7:0]};
            if (dmem_addr==DM_DATA_NUM) begin
                dmem_addr = 9'b0;
                dmem_data = 32'hffffffff;
            end
        end
    end

    rf_mux_480 U_RF_mux_480(
        .WDSel(WDSel),
        .dout(dm_dout),
        .PC_out(pc),
        .aluout(aluout),
        .WD(WD)
    );

    wire [31:0] pc_plus4 = pc + 32'd4;
    reg [31:0] next_pc;

    always@(*) begin
        case(NPCOp)
        `NPC_PLUS4: next_pc = pc_plus4;
        `NPC_BRANCH: begin
            case(ALUOp)
            `ALUOp_sub:  next_pc = (Zero==1) ? pc + immout : pc_plus4;
            `ALUOp_bne:  next_pc = (Zero==0) ? pc + immout : pc_plus4;
            `ALUOp_blt:  next_pc = (aluout==1) ? pc + immout : pc_plus4;
            `ALUOp_bge:  next_pc = (aluout==1) ? pc + immout : pc_plus4;
            `ALUOp_bltu: next_pc = (aluout==1) ? pc + immout : pc_plus4;
            `ALUOp_bgeu: next_pc = (aluout==1) ? pc + immout : pc_plus4;
            default:     next_pc = pc_plus4;
            endcase
        end
        `NPC_JUMP: next_pc = pc + immout;
        `NPC_JALR: next_pc = aluout & 32'hffff_fffe;
        default: next_pc = pc_plus4;
        endcase
    end

    always@(posedge Clk_CPU or negedge rstn) begin
        if(!rstn) begin
            if(sw_i[1]==1'b0) pc <= 32'b0;
        end
        else begin
            if(sw_i[1] == 1'b0)
                pc <= next_pc % (IM_CODE_NUM << 2);
            else if(sw_i[1]==1'b1)
                pc <= pc;
        end
    end

    seg7x16_480 u_seg7x16_480(
        .clk(clk),
        .rstn(rstn),
        .i_data(display_data),
        .disp_mode(cpu_seg7_active ? 1'b0 : sw_i[0]),
        .o_seg(disp_seg_o),
        .o_sel(disp_an_o)
    );
endmodule
