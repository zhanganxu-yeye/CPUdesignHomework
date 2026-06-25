`include "xgriscv_defines.v"

module xgriscv_tb();
    
   reg                  clk, rstn;
   wire[`ADDR_SIZE-1:0] pc;
   reg [1023:0]         program_file;
   integer              max_cycles;
    
   // instantiation of xgriscv_sc
   xgriscv_pipeline xgriscv(clk, rstn, pc);

   integer counter = 0;
   
   initial begin
      // input instruction for simulation
      if (!$value$plusargs("PROGRAM=%s", program_file))
         program_file = "../test/modelsim/riscv_sidascsorting_sim_02181020.dat";
      if (!$value$plusargs("MAX_CYCLES=%d", max_cycles))
         max_cycles = 1000;
      $display("Loading program: %0s", program_file);
      $readmemh(program_file, xgriscv.U_imem.RAM);
      clk = 1;
      rstn = 1;
      #5 ;
      rstn = 0;
   end
   
   always begin
      #(50) clk = ~clk;
     
      if (clk == 1'b1) 
      begin
         counter = counter + 1;
         if (counter >= max_cycles)
          begin
            $display("Reached MAX_CYCLES=%0d at pc=%h", max_cycles, pc);
            $finish;
          end
      end
      
   end //end always
   
endmodule
