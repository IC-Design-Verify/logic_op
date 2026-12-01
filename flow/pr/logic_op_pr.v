module logic_op (clk,
    in_en,
    out_en,
    pclk,
    penable,
    pready,
    presetn,
    psel,
    pwrite,
    rst_n,
    in1,
    in2,
    out,
    paddr,
    prdata,
    pwdata);
 input clk;
 input in_en;
 output out_en;
 input pclk;
 input penable;
 output pready;
 input presetn;
 input psel;
 input pwrite;
 input rst_n;
 input [3:0] in1;
 input [3:0] in2;
 output [3:0] out;
 input [31:0] paddr;
 output [31:0] prdata;
 input [31:0] pwdata;

 wire _000_;
 wire _001_;
 wire _002_;
 wire _003_;
 wire _004_;
 wire _005_;
 wire _006_;
 wire _007_;
 wire _008_;
 wire _009_;
 wire _010_;
 wire _011_;
 wire _012_;
 wire _013_;
 wire _014_;
 wire _015_;
 wire _016_;
 wire _017_;
 wire _018_;
 wire _019_;
 wire _020_;
 wire _021_;
 wire _022_;
 wire _023_;
 wire _024_;
 wire _025_;
 wire _026_;
 wire _027_;
 wire _028_;
 wire _029_;
 wire _030_;
 wire _031_;
 wire _032_;
 wire _033_;
 wire _034_;
 wire _035_;
 wire _036_;
 wire _037_;
 wire _038_;
 wire _039_;
 wire _040_;
 wire _041_;
 wire _042_;
 wire _043_;
 wire _044_;
 wire _045_;
 wire \logic_sel[0] ;
 wire \logic_sel[1] ;
 wire clknet_0_clk;
 wire clknet_1_0__leaf_clk;
 wire clknet_1_1__leaf_clk;
 wire clknet_0_pclk;
 wire clknet_1_0__leaf_pclk;
 wire clknet_1_1__leaf_pclk;

 sky130_fd_sc_hd__lpflow_isobufsrc_1 _046_ (.A(psel),
    .SLEEP(penable),
    .X(_004_));
 sky130_fd_sc_hd__lpflow_inputiso1p_1 _047_ (.A(in2[0]),
    .SLEEP(in1[0]),
    .X(_012_));
 sky130_fd_sc_hd__nand2_1 _048_ (.A(in2[0]),
    .B(in1[0]),
    .Y(_013_));
 sky130_fd_sc_hd__nand2_1 _049_ (.A(_012_),
    .B(_013_),
    .Y(_014_));
 sky130_fd_sc_hd__nand2b_1 _050_ (.A_N(\logic_sel[1] ),
    .B(in2[0]),
    .Y(_015_));
 sky130_fd_sc_hd__nand2b_1 _051_ (.A_N(\logic_sel[0] ),
    .B(\logic_sel[1] ),
    .Y(_016_));
 sky130_fd_sc_hd__o21ai_0 _052_ (.A1(\logic_sel[0] ),
    .A2(_014_),
    .B1(in_en),
    .Y(_017_));
 sky130_fd_sc_hd__a31oi_1 _053_ (.A1(_014_),
    .A2(_015_),
    .A3(_016_),
    .B1(_017_),
    .Y(_000_));
 sky130_fd_sc_hd__lpflow_inputiso1p_1 _054_ (.A(in2[1]),
    .SLEEP(in1[1]),
    .X(_018_));
 sky130_fd_sc_hd__nand2_1 _055_ (.A(in2[1]),
    .B(in1[1]),
    .Y(_019_));
 sky130_fd_sc_hd__nand2_1 _056_ (.A(_018_),
    .B(_019_),
    .Y(_020_));
 sky130_fd_sc_hd__nand2b_1 _057_ (.A_N(\logic_sel[1] ),
    .B(in1[1]),
    .Y(_021_));
 sky130_fd_sc_hd__o21ai_0 _058_ (.A1(\logic_sel[0] ),
    .A2(_020_),
    .B1(in_en),
    .Y(_022_));
 sky130_fd_sc_hd__a31oi_1 _059_ (.A1(_016_),
    .A2(_020_),
    .A3(_021_),
    .B1(_022_),
    .Y(_001_));
 sky130_fd_sc_hd__lpflow_inputiso1p_1 _060_ (.A(in2[2]),
    .SLEEP(in1[2]),
    .X(_023_));
 sky130_fd_sc_hd__nand2_1 _061_ (.A(in2[2]),
    .B(in1[2]),
    .Y(_024_));
 sky130_fd_sc_hd__nand2_1 _062_ (.A(_023_),
    .B(_024_),
    .Y(_025_));
 sky130_fd_sc_hd__nand2b_1 _063_ (.A_N(\logic_sel[1] ),
    .B(in1[2]),
    .Y(_026_));
 sky130_fd_sc_hd__o21ai_0 _064_ (.A1(\logic_sel[0] ),
    .A2(_025_),
    .B1(in_en),
    .Y(_027_));
 sky130_fd_sc_hd__a31oi_1 _065_ (.A1(_016_),
    .A2(_025_),
    .A3(_026_),
    .B1(_027_),
    .Y(_002_));
 sky130_fd_sc_hd__lpflow_inputiso1p_1 _066_ (.A(in2[3]),
    .SLEEP(in1[3]),
    .X(_028_));
 sky130_fd_sc_hd__nand2_1 _067_ (.A(in2[3]),
    .B(in1[3]),
    .Y(_029_));
 sky130_fd_sc_hd__nand2_1 _068_ (.A(_028_),
    .B(_029_),
    .Y(_030_));
 sky130_fd_sc_hd__nand2b_1 _069_ (.A_N(\logic_sel[1] ),
    .B(in1[3]),
    .Y(_031_));
 sky130_fd_sc_hd__o21ai_0 _070_ (.A1(\logic_sel[0] ),
    .A2(_030_),
    .B1(in_en),
    .Y(_032_));
 sky130_fd_sc_hd__a31oi_1 _071_ (.A1(_016_),
    .A2(_030_),
    .A3(_031_),
    .B1(_032_),
    .Y(_003_));
 sky130_fd_sc_hd__lpflow_isobufsrc_1 _072_ (.A(_004_),
    .SLEEP(pwrite),
    .X(_033_));
 sky130_fd_sc_hd__nor4_1 _073_ (.A(paddr[16]),
    .B(paddr[19]),
    .C(paddr[21]),
    .D(paddr[22]),
    .Y(_034_));
 sky130_fd_sc_hd__nor4_1 _074_ (.A(paddr[25]),
    .B(paddr[26]),
    .C(paddr[28]),
    .D(paddr[31]),
    .Y(_035_));
 sky130_fd_sc_hd__nor4_1 _075_ (.A(paddr[1]),
    .B(paddr[2]),
    .C(paddr[4]),
    .D(paddr[7]),
    .Y(_036_));
 sky130_fd_sc_hd__nor4_1 _076_ (.A(paddr[8]),
    .B(paddr[11]),
    .C(paddr[13]),
    .D(paddr[14]),
    .Y(_037_));
 sky130_fd_sc_hd__nand4_1 _077_ (.A(_034_),
    .B(_035_),
    .C(_036_),
    .D(_037_),
    .Y(_038_));
 sky130_fd_sc_hd__nor4_1 _078_ (.A(paddr[17]),
    .B(paddr[18]),
    .C(paddr[20]),
    .D(paddr[23]),
    .Y(_039_));
 sky130_fd_sc_hd__nor4_1 _079_ (.A(paddr[24]),
    .B(paddr[27]),
    .C(paddr[29]),
    .D(paddr[30]),
    .Y(_040_));
 sky130_fd_sc_hd__nor4_1 _080_ (.A(paddr[0]),
    .B(paddr[3]),
    .C(paddr[5]),
    .D(paddr[6]),
    .Y(_041_));
 sky130_fd_sc_hd__nor4_1 _081_ (.A(paddr[9]),
    .B(paddr[10]),
    .C(paddr[12]),
    .D(paddr[15]),
    .Y(_042_));
 sky130_fd_sc_hd__nand4_1 _082_ (.A(_039_),
    .B(_040_),
    .C(_041_),
    .D(_042_),
    .Y(_043_));
 sky130_fd_sc_hd__nor2_1 _083_ (.A(_038_),
    .B(_043_),
    .Y(_044_));
 sky130_fd_sc_hd__lpflow_isobufsrc_1 _084_ (.A(prdata[0]),
    .SLEEP(_033_),
    .X(_045_));
 sky130_fd_sc_hd__a31o_1 _085_ (.A1(\logic_sel[0] ),
    .A2(_033_),
    .A3(_044_),
    .B1(_045_),
    .X(_005_));
 sky130_fd_sc_hd__lpflow_isobufsrc_1 _086_ (.A(prdata[1]),
    .SLEEP(_033_),
    .X(_009_));
 sky130_fd_sc_hd__a31o_1 _087_ (.A1(\logic_sel[1] ),
    .A2(_033_),
    .A3(_044_),
    .B1(_009_),
    .X(_006_));
 sky130_fd_sc_hd__nand3_1 _088_ (.A(psel),
    .B(penable),
    .C(pwrite),
    .Y(_010_));
 sky130_fd_sc_hd__nor3_1 _089_ (.A(_038_),
    .B(_043_),
    .C(_010_),
    .Y(_011_));
 sky130_fd_sc_hd__mux2_1 _090_ (.A0(\logic_sel[0] ),
    .A1(pwdata[0]),
    .S(_011_),
    .X(_007_));
 sky130_fd_sc_hd__mux2_1 _091_ (.A0(\logic_sel[1] ),
    .A1(pwdata[1]),
    .S(_011_),
    .X(_008_));
 sky130_fd_sc_hd__dfrtp_1 _092_ (.D(_000_),
    .Q(out[0]),
    .RESET_B(rst_n),
    .CLK(clknet_1_0__leaf_clk));
 sky130_fd_sc_hd__dfrtp_1 _093_ (.D(_001_),
    .Q(out[1]),
    .RESET_B(rst_n),
    .CLK(clknet_1_1__leaf_clk));
 sky130_fd_sc_hd__dfrtp_1 _094_ (.D(_002_),
    .Q(out[2]),
    .RESET_B(rst_n),
    .CLK(clknet_1_1__leaf_clk));
 sky130_fd_sc_hd__dfrtp_1 _095_ (.D(_003_),
    .Q(out[3]),
    .RESET_B(rst_n),
    .CLK(clknet_1_0__leaf_clk));
 sky130_fd_sc_hd__dfrtp_1 _096_ (.D(in_en),
    .Q(out_en),
    .RESET_B(rst_n),
    .CLK(clknet_1_1__leaf_clk));
 sky130_fd_sc_hd__dfrtp_1 _097_ (.D(_005_),
    .Q(prdata[0]),
    .RESET_B(presetn),
    .CLK(clknet_1_1__leaf_pclk));
 sky130_fd_sc_hd__dfrtp_1 _098_ (.D(_006_),
    .Q(prdata[1]),
    .RESET_B(presetn),
    .CLK(clknet_1_1__leaf_pclk));
 sky130_fd_sc_hd__dfrtp_1 _099_ (.D(_007_),
    .Q(\logic_sel[0] ),
    .RESET_B(presetn),
    .CLK(clknet_1_0__leaf_pclk));
 sky130_fd_sc_hd__dfrtp_1 _100_ (.D(_008_),
    .Q(\logic_sel[1] ),
    .RESET_B(presetn),
    .CLK(clknet_1_0__leaf_pclk));
 sky130_fd_sc_hd__dfrtp_1 _101_ (.D(_004_),
    .Q(pready),
    .RESET_B(presetn),
    .CLK(clknet_1_1__leaf_pclk));
 sky130_fd_sc_hd__conb_1 _102_ (.LO(prdata[2]));
 sky130_fd_sc_hd__conb_1 _103_ (.LO(prdata[3]));
 sky130_fd_sc_hd__conb_1 _104_ (.LO(prdata[4]));
 sky130_fd_sc_hd__conb_1 _105_ (.LO(prdata[5]));
 sky130_fd_sc_hd__conb_1 _106_ (.LO(prdata[6]));
 sky130_fd_sc_hd__conb_1 _107_ (.LO(prdata[7]));
 sky130_fd_sc_hd__conb_1 _108_ (.LO(prdata[8]));
 sky130_fd_sc_hd__conb_1 _109_ (.LO(prdata[9]));
 sky130_fd_sc_hd__conb_1 _110_ (.LO(prdata[10]));
 sky130_fd_sc_hd__conb_1 _111_ (.LO(prdata[11]));
 sky130_fd_sc_hd__conb_1 _112_ (.LO(prdata[12]));
 sky130_fd_sc_hd__conb_1 _113_ (.LO(prdata[13]));
 sky130_fd_sc_hd__conb_1 _114_ (.LO(prdata[14]));
 sky130_fd_sc_hd__conb_1 _115_ (.LO(prdata[15]));
 sky130_fd_sc_hd__conb_1 _116_ (.LO(prdata[16]));
 sky130_fd_sc_hd__conb_1 _117_ (.LO(prdata[17]));
 sky130_fd_sc_hd__conb_1 _118_ (.LO(prdata[18]));
 sky130_fd_sc_hd__conb_1 _119_ (.LO(prdata[19]));
 sky130_fd_sc_hd__conb_1 _120_ (.LO(prdata[20]));
 sky130_fd_sc_hd__conb_1 _121_ (.LO(prdata[21]));
 sky130_fd_sc_hd__conb_1 _122_ (.LO(prdata[22]));
 sky130_fd_sc_hd__conb_1 _123_ (.LO(prdata[23]));
 sky130_fd_sc_hd__conb_1 _124_ (.LO(prdata[24]));
 sky130_fd_sc_hd__conb_1 _125_ (.LO(prdata[25]));
 sky130_fd_sc_hd__conb_1 _126_ (.LO(prdata[26]));
 sky130_fd_sc_hd__conb_1 _127_ (.LO(prdata[27]));
 sky130_fd_sc_hd__conb_1 _128_ (.LO(prdata[28]));
 sky130_fd_sc_hd__conb_1 _129_ (.LO(prdata[29]));
 sky130_fd_sc_hd__conb_1 _130_ (.LO(prdata[30]));
 sky130_fd_sc_hd__conb_1 _131_ (.LO(prdata[31]));
 sky130_fd_sc_hd__clkbuf_4 clkbuf_0_clk (.A(clk),
    .X(clknet_0_clk));
 sky130_fd_sc_hd__clkbuf_4 clkbuf_1_0__f_clk (.A(clknet_0_clk),
    .X(clknet_1_0__leaf_clk));
 sky130_fd_sc_hd__clkbuf_4 clkbuf_1_1__f_clk (.A(clknet_0_clk),
    .X(clknet_1_1__leaf_clk));
 sky130_fd_sc_hd__clkbuf_4 clkbuf_0_pclk (.A(pclk),
    .X(clknet_0_pclk));
 sky130_fd_sc_hd__clkbuf_4 clkbuf_1_0__f_pclk (.A(clknet_0_pclk),
    .X(clknet_1_0__leaf_pclk));
 sky130_fd_sc_hd__clkbuf_4 clkbuf_1_1__f_pclk (.A(clknet_0_pclk),
    .X(clknet_1_1__leaf_pclk));
endmodule
