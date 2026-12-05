module MS_DFF_SetReset (D, CLK, CLKB, SET, RESET, Q, Q_bar);
  input D, CLK, CLKB, SET, RESET;
  output Q, Q_bar;
  wire s2, s1, m3, m2, m1;
  NOR I11 (.OUT(s2), .A(Q), .B(SET));
  NOR I10 (.OUT(Q), .A(s1), .B(RESET));
  NOR I1 (.OUT(m3), .A(m2), .B(RESET));
  NOR I0 (.OUT(m2), .A(m1), .B(SET));
  TG I9 (.a(s2), .gn(CLKB), .b(s1), .gp(CLK));
  TG I8 (.a(s1), .gn(CLK), .b(m2), .gp(CLKB));
  TG I3 (.a(m3), .gn(CLK), .b(m1), .gp(CLKB));
  TG I2 (.a(m1), .gn(CLKB), .b(D), .gp(CLK));
  INV_QB I16 (.Q_bar(Q_bar), .Q(Q));
endmodule
