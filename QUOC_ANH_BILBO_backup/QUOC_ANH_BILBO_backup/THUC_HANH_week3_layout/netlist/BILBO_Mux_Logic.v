module BILBO_Mux_Logic (C0, C1, Di, Si, D_OUT);
  input C0, C1, Di, Si;
  output D_OUT;
  wire net13, net14, net15;
  NAND2_X1 NAND1 (.Y(net15), .A(Di), .B(C0));
  INV_X1 INV1 (.Y(net14), .A(net15));
  XOR2_X1 XOR1 (.Y(D_OUT), .A(net14), .B(net13));
  NOR2_X1 I7 (.Y(net13), .A(Si), .B(C1));
endmodule
