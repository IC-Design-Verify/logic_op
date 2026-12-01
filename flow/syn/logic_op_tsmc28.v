/////////////////////////////////////////////////////////////
// Created by: Synopsys DC Ultra(TM) in wire load mode
// Version   : X-2025.06
// Date      : Mon Nov 30 07:41:55 2026
/////////////////////////////////////////////////////////////


module logic_op ( clk, rst_n, in_en, in1, in2, out, out_en, pclk, presetn, 
        psel, penable, pwrite, paddr, pwdata, prdata, pready );
  input [3:0] in1;
  input [3:0] in2;
  output [3:0] out;
  input [31:0] paddr;
  input [31:0] pwdata;
  output [31:0] prdata;
  input clk, rst_n, in_en, pclk, presetn, psel, penable, pwrite;
  output out_en, pready;
  wire   N33, N34, N35, N36, \u_logic_op_reg_ctrl/N2 , n63, n64, n65, n66,
         \prdata[2] , n68, n69, n70, n71, n72, n73, n74, n75, n76, n77, n78,
         n79, n80, n81, n82, n83, n84, n85, n86, n87, n88, n89, n90, n91, n92,
         n93, n94, n95, n96, n97, n98, n99;
  wire   [1:0] logic_sel;
  assign prdata[31] = \prdata[2] ;
  assign prdata[30] = \prdata[2] ;
  assign prdata[29] = \prdata[2] ;
  assign prdata[28] = \prdata[2] ;
  assign prdata[27] = \prdata[2] ;
  assign prdata[26] = \prdata[2] ;
  assign prdata[25] = \prdata[2] ;
  assign prdata[24] = \prdata[2] ;
  assign prdata[23] = \prdata[2] ;
  assign prdata[22] = \prdata[2] ;
  assign prdata[21] = \prdata[2] ;
  assign prdata[20] = \prdata[2] ;
  assign prdata[19] = \prdata[2] ;
  assign prdata[18] = \prdata[2] ;
  assign prdata[17] = \prdata[2] ;
  assign prdata[16] = \prdata[2] ;
  assign prdata[15] = \prdata[2] ;
  assign prdata[14] = \prdata[2] ;
  assign prdata[13] = \prdata[2] ;
  assign prdata[12] = \prdata[2] ;
  assign prdata[11] = \prdata[2] ;
  assign prdata[10] = \prdata[2] ;
  assign prdata[9] = \prdata[2] ;
  assign prdata[8] = \prdata[2] ;
  assign prdata[7] = \prdata[2] ;
  assign prdata[6] = \prdata[2] ;
  assign prdata[5] = \prdata[2] ;
  assign prdata[4] = \prdata[2] ;
  assign prdata[3] = \prdata[2] ;
  assign prdata[2] = \prdata[2] ;

  DFCNQD1BWP12T40P140 \u_logic_op_reg_ctrl/o_pready_reg  ( .D(
        \u_logic_op_reg_ctrl/N2 ), .CP(pclk), .CDN(presetn), .Q(pready) );
  DFCNQD1BWP12T40P140 \u_logic_op_reg_ctrl/o_reg_logic_sel_reg[0]  ( .D(n66), 
        .CP(pclk), .CDN(presetn), .Q(logic_sel[0]) );
  DFCNQD1BWP12T40P140 \u_logic_op_reg_ctrl/o_datao_reg[0]  ( .D(n65), .CP(pclk), .CDN(presetn), .Q(prdata[0]) );
  DFCNQD1BWP12T40P140 \u_logic_op_reg_ctrl/o_reg_logic_sel_reg[1]  ( .D(n64), 
        .CP(pclk), .CDN(presetn), .Q(logic_sel[1]) );
  DFCNQD1BWP12T40P140 \u_logic_op_reg_ctrl/o_datao_reg[1]  ( .D(n63), .CP(pclk), .CDN(presetn), .Q(prdata[1]) );
  DFCNQD1BWP12T40P140 out_en_reg ( .D(in_en), .CP(clk), .CDN(rst_n), .Q(out_en) );
  DFCNQD1BWP12T40P140 \out_reg[0]  ( .D(N33), .CP(clk), .CDN(rst_n), .Q(out[0]) );
  DFCNQD1BWP12T40P140 \out_reg[1]  ( .D(N34), .CP(clk), .CDN(rst_n), .Q(out[1]) );
  DFCNQD1BWP12T40P140 \out_reg[2]  ( .D(N35), .CP(clk), .CDN(rst_n), .Q(out[2]) );
  DFCNQD1BWP12T40P140 \out_reg[3]  ( .D(N36), .CP(clk), .CDN(rst_n), .Q(out[3]) );
  TIELBWP12T40P140 U45 ( .ZN(\prdata[2] ) );
  INR2D1BWP12T40P140 U46 ( .A1(psel), .B1(penable), .ZN(
        \u_logic_op_reg_ctrl/N2 ) );
  NR4D0BWP12T40P140 U47 ( .A1(paddr[27]), .A2(paddr[26]), .A3(paddr[25]), .A4(
        paddr[24]), .ZN(n71) );
  NR4D0BWP12T40P140 U48 ( .A1(paddr[31]), .A2(paddr[30]), .A3(paddr[29]), .A4(
        paddr[28]), .ZN(n70) );
  NR4D0BWP12T40P140 U49 ( .A1(paddr[19]), .A2(paddr[18]), .A3(paddr[17]), .A4(
        paddr[16]), .ZN(n69) );
  NR4D0BWP12T40P140 U50 ( .A1(paddr[23]), .A2(paddr[22]), .A3(paddr[21]), .A4(
        paddr[20]), .ZN(n68) );
  ND4D0BWP12T40P140 U51 ( .A1(n71), .A2(n70), .A3(n69), .A4(n68), .ZN(n77) );
  NR4D0BWP12T40P140 U52 ( .A1(paddr[11]), .A2(paddr[10]), .A3(paddr[9]), .A4(
        paddr[8]), .ZN(n75) );
  NR4D0BWP12T40P140 U53 ( .A1(paddr[15]), .A2(paddr[14]), .A3(paddr[13]), .A4(
        paddr[12]), .ZN(n74) );
  NR4D0BWP12T40P140 U54 ( .A1(paddr[3]), .A2(paddr[2]), .A3(paddr[1]), .A4(
        paddr[0]), .ZN(n73) );
  NR4D0BWP12T40P140 U55 ( .A1(paddr[7]), .A2(paddr[6]), .A3(paddr[5]), .A4(
        paddr[4]), .ZN(n72) );
  ND4D0BWP12T40P140 U56 ( .A1(n75), .A2(n74), .A3(n73), .A4(n72), .ZN(n76) );
  NR2D0BWP12T40P140 U57 ( .A1(n77), .A2(n76), .ZN(n80) );
  IND2D1BWP12T40P140 U58 ( .A1(pwrite), .B1(\u_logic_op_reg_ctrl/N2 ), .ZN(n78) );
  INR2D1BWP12T40P140 U59 ( .A1(n80), .B1(n78), .ZN(n79) );
  AO22D0BWP12T40P140 U60 ( .A1(logic_sel[1]), .A2(n79), .B1(prdata[1]), .B2(
        n78), .Z(n63) );
  AO22D0BWP12T40P140 U61 ( .A1(logic_sel[0]), .A2(n79), .B1(prdata[0]), .B2(
        n78), .Z(n65) );
  ND4D0BWP12T40P140 U62 ( .A1(penable), .A2(psel), .A3(pwrite), .A4(n80), .ZN(
        n81) );
  CKMUX2D0BWP12T40P140 U63 ( .I0(pwdata[1]), .I1(logic_sel[1]), .S(n81), .Z(
        n64) );
  CKMUX2D0BWP12T40P140 U64 ( .I0(pwdata[0]), .I1(logic_sel[0]), .S(n81), .Z(
        n66) );
  NR2D0BWP12T40P140 U65 ( .A1(logic_sel[1]), .A2(in2[0]), .ZN(n84) );
  INVD0BWP12T40P140 U66 ( .I(logic_sel[0]), .ZN(n94) );
  MUX2ND0BWP12T40P140 U67 ( .I0(n94), .I1(logic_sel[0]), .S(in2[0]), .ZN(n83)
         );
  NR2D0BWP12T40P140 U68 ( .A1(logic_sel[1]), .A2(n94), .ZN(n95) );
  OAI21D0BWP12T40P140 U69 ( .A1(n83), .A2(n95), .B(in1[0]), .ZN(n82) );
  OAI31D0BWP12T40P140 U70 ( .A1(n84), .A2(in1[0]), .A3(n83), .B(n82), .ZN(n85)
         );
  CKAN2D0BWP12T40P140 U71 ( .A1(in_en), .A2(n85), .Z(N33) );
  NR2D0BWP12T40P140 U72 ( .A1(logic_sel[1]), .A2(in2[1]), .ZN(n88) );
  MUX2ND0BWP12T40P140 U73 ( .I0(n94), .I1(logic_sel[0]), .S(in2[1]), .ZN(n87)
         );
  OAI21D0BWP12T40P140 U74 ( .A1(n87), .A2(n95), .B(in1[1]), .ZN(n86) );
  OAI31D0BWP12T40P140 U75 ( .A1(n88), .A2(in1[1]), .A3(n87), .B(n86), .ZN(n89)
         );
  CKAN2D0BWP12T40P140 U76 ( .A1(in_en), .A2(n89), .Z(N34) );
  NR2D0BWP12T40P140 U77 ( .A1(logic_sel[1]), .A2(in2[2]), .ZN(n92) );
  MUX2ND0BWP12T40P140 U78 ( .I0(n94), .I1(logic_sel[0]), .S(in2[2]), .ZN(n91)
         );
  OAI21D0BWP12T40P140 U79 ( .A1(n91), .A2(n95), .B(in1[2]), .ZN(n90) );
  OAI31D0BWP12T40P140 U80 ( .A1(n92), .A2(in1[2]), .A3(n91), .B(n90), .ZN(n93)
         );
  CKAN2D0BWP12T40P140 U81 ( .A1(in_en), .A2(n93), .Z(N35) );
  NR2D0BWP12T40P140 U82 ( .A1(logic_sel[1]), .A2(in2[3]), .ZN(n98) );
  MUX2ND0BWP12T40P140 U83 ( .I0(n94), .I1(logic_sel[0]), .S(in2[3]), .ZN(n97)
         );
  OAI21D0BWP12T40P140 U84 ( .A1(n97), .A2(n95), .B(in1[3]), .ZN(n96) );
  OAI31D0BWP12T40P140 U85 ( .A1(n98), .A2(in1[3]), .A3(n97), .B(n96), .ZN(n99)
         );
  CKAN2D0BWP12T40P140 U86 ( .A1(in_en), .A2(n99), .Z(N36) );
endmodule

