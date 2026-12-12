module BILBO_CELL (C0, C1, Di, Si, CLK, RST, Q, QB);
  input C0, C1, Di, Si, CLK, RST;
  output Q, QB;
  wire net17, I1_net13, I1_net14, I1_net15;
  NAND2_X1 I1_NAND1 (.Y(I1_net15), .A(Di), .B(C0));
  INV_X1 I1_INV1 (.Y(I1_net14), .A(I1_net15));
  XOR2_X1 I1_XOR1 (.Y(net17), .A(I1_net14), .B(I1_net13));
  NOR2_X1 I1_I7 (.Y(I1_net13), .A(Si), .B(C1));
  TSPC_DFF_R_OPT I0 (.QB(QB), .Q(Q), .RST(RST), .CLK(CLK), .D(net17));
endmodule
