/* Startup sim commands
project compileoutofdate; vsim -gui work.device_manager_tb
add wave -position end  sim:/device_manager_tb/clk_125MHZ
add wave -position end  sim:/device_manager_tb/reset
add wave -position end  sim:/device_manager_tb/SMI_MDC
add wave -position end  sim:/device_manager_tb/SMI_MDIO
add wave -position end  sim:/device_manager_tb/SMI_MDINT

add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CLK[0]
add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CTL[0]
add wave -position end -hex {RGMII_RX_DATA0 {
sim:/device_manager_tb/uut/RGMII_RX_DATA[3]
sim:/device_manager_tb/uut/RGMII_RX_DATA[2]
sim:/device_manager_tb/uut/RGMII_RX_DATA[1]
sim:/device_manager_tb/uut/RGMII_RX_DATA[0]}}

add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CLK[1]
add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CTL[1]
add wave -position end -hex {RGMII_RX_DATA1 {
sim:/device_manager_tb/uut/RGMII_RX_DATA[7]
sim:/device_manager_tb/uut/RGMII_RX_DATA[6]
sim:/device_manager_tb/uut/RGMII_RX_DATA[5]
sim:/device_manager_tb/uut/RGMII_RX_DATA[4]}}

add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CLK[2]
add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CTL[2]
add wave -position end -hex {RGMII_RX_DATA2 {
sim:/device_manager_tb/uut/RGMII_RX_DATA[11]
sim:/device_manager_tb/uut/RGMII_RX_DATA[10]
sim:/device_manager_tb/uut/RGMII_RX_DATA[9]
sim:/device_manager_tb/uut/RGMII_RX_DATA[8]}}

add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CLK[3]
add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CTL[3]
add wave -position end -hex {RGMII_RX_DATA3 {
sim:/device_manager_tb/uut/RGMII_RX_DATA[15]
sim:/device_manager_tb/uut/RGMII_RX_DATA[14]
sim:/device_manager_tb/uut/RGMII_RX_DATA[13]
sim:/device_manager_tb/uut/RGMII_RX_DATA[12]}}

add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CLK[4]
add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CTL[4]
add wave -position end -hex {RGMII_RX_DATA4 {
sim:/device_manager_tb/uut/RGMII_RX_DATA[19]
sim:/device_manager_tb/uut/RGMII_RX_DATA[18]
sim:/device_manager_tb/uut/RGMII_RX_DATA[17]
sim:/device_manager_tb/uut/RGMII_RX_DATA[16]}}

add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CLK[5]
add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CTL[5]
add wave -position end -hex {RGMII_RX_DATA5 {
sim:/device_manager_tb/uut/RGMII_RX_DATA[23]
sim:/device_manager_tb/uut/RGMII_RX_DATA[22]
sim:/device_manager_tb/uut/RGMII_RX_DATA[21]
sim:/device_manager_tb/uut/RGMII_RX_DATA[20]}}

add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CLK[6]
add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CTL[6]
add wave -position end -hex {RGMII_RX_DATA6 {
sim:/device_manager_tb/uut/RGMII_RX_DATA[27]
sim:/device_manager_tb/uut/RGMII_RX_DATA[26]
sim:/device_manager_tb/uut/RGMII_RX_DATA[25]
sim:/device_manager_tb/uut/RGMII_RX_DATA[24]}}

add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CLK[7]
add wave -position end  sim:/device_manager_tb/uut/RGMII_RX_CTL[7]
add wave -position end -hex {RGMII_RX_DATA7 {
sim:/device_manager_tb/uut/RGMII_RX_DATA[31]
sim:/device_manager_tb/uut/RGMII_RX_DATA[30]
sim:/device_manager_tb/uut/RGMII_RX_DATA[29]
sim:/device_manager_tb/uut/RGMII_RX_DATA[28]}}

add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CLK[0]
add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CTL[0]
add wave -position end -hex {RGMII_TX_DATA0 {
sim:/device_manager_tb/uut/RGMII_TX_DATA[3]
sim:/device_manager_tb/uut/RGMII_TX_DATA[2]
sim:/device_manager_tb/uut/RGMII_TX_DATA[1]
sim:/device_manager_tb/uut/RGMII_TX_DATA[0]}}

add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CLK[1]
add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CTL[1]
add wave -position end -hex {RGMII_TX_DATA1 {
sim:/device_manager_tb/uut/RGMII_TX_DATA[7]
sim:/device_manager_tb/uut/RGMII_TX_DATA[6]
sim:/device_manager_tb/uut/RGMII_TX_DATA[5]
sim:/device_manager_tb/uut/RGMII_TX_DATA[4]}}

add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CLK[2]
add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CTL[2]
add wave -position end -hex {RGMII_TX_DATA2 {
sim:/device_manager_tb/uut/RGMII_TX_DATA[11]
sim:/device_manager_tb/uut/RGMII_TX_DATA[10]
sim:/device_manager_tb/uut/RGMII_TX_DATA[9]
sim:/device_manager_tb/uut/RGMII_TX_DATA[8]}}

add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CLK[3]
add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CTL[3]
add wave -position end -hex {RGMII_TX_DATA3 {
sim:/device_manager_tb/uut/RGMII_TX_DATA[15]
sim:/device_manager_tb/uut/RGMII_TX_DATA[14]
sim:/device_manager_tb/uut/RGMII_TX_DATA[13]
sim:/device_manager_tb/uut/RGMII_TX_DATA[12]}}

add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CLK[4]
add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CTL[4]
add wave -position end -hex {RGMII_TX_DATA4 {
sim:/device_manager_tb/uut/RGMII_TX_DATA[19]
sim:/device_manager_tb/uut/RGMII_TX_DATA[18]
sim:/device_manager_tb/uut/RGMII_TX_DATA[17]
sim:/device_manager_tb/uut/RGMII_TX_DATA[16]}}

add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CLK[5]
add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CTL[5]
add wave -position end -hex {RGMII_TX_DATA5 {
sim:/device_manager_tb/uut/RGMII_TX_DATA[23]
sim:/device_manager_tb/uut/RGMII_TX_DATA[22]
sim:/device_manager_tb/uut/RGMII_TX_DATA[21]
sim:/device_manager_tb/uut/RGMII_TX_DATA[20]}}

add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CLK[6]
add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CTL[6]
add wave -position end -hex {RGMII_TX_DATA6 {
sim:/device_manager_tb/uut/RGMII_TX_DATA[27]
sim:/device_manager_tb/uut/RGMII_TX_DATA[26]
sim:/device_manager_tb/uut/RGMII_TX_DATA[25]
sim:/device_manager_tb/uut/RGMII_TX_DATA[24]}}

add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CLK[7]
add wave -position end  sim:/device_manager_tb/uut/RGMII_TX_CTL[7]
add wave -position end -hex {RGMII_TX_DATA7 {
sim:/device_manager_tb/uut/RGMII_TX_DATA[31]
sim:/device_manager_tb/uut/RGMII_TX_DATA[30]
sim:/device_manager_tb/uut/RGMII_TX_DATA[29]
sim:/device_manager_tb/uut/RGMII_TX_DATA[28]}}

project compileoutofdate; restart -force; run 800 us; wave zoom full
*/

`timescale 1ns/100ps

module device_manager_tb;

PUR PUR_INST(.PUR(1'b1));
GSR GSR_INST(.GSR(1'b1));

reg			clk_125MHZ;
reg			clk_25MHZ;
reg			clk_2_5MHZ;
reg			reset;
reg 		MDIO_driver;
reg 		SMI_MDINT;

reg 		RX_ACTIVE;

reg 		SDR_SEL;
reg [1:0]	LINK_RATE	[7:0];

wire		SMI_MDC;
wire		SMI_MDIO;
wire		PHY_NRESET;
wire [7:0]	RGMII_RX_CLK;
wire [7:0]	RGMII_RX_DATA_CLK;
wire [31:0] RGMII_RX_DATA;
wire [7:0]	RGMII_RX_CTL;
wire [7:0]	RGMII_TX_CLK;
wire [31:0]	RGMII_TX_DATA;
wire [7:0]	RGMII_TX_CTL;

wire [3:0]	SDR_DATA;
wire [3:0]	DDR_DATA;
wire [3:0]	RX_DATA;

device_manager uut (
	.CLK_125MHZ		(clk_125MHZ),
	.GLOBAL_NRESET	(reset),
	.SMI_MDC		(SMI_MDC),
	.SMI_MDIO		(SMI_MDIO),
	.SMI_MDINT		(SMI_MDINT),
	.PHY_NRESET		(PHY_NRESET),
	.RGMII_RX_CLK	(RGMII_RX_CLK),
	.RGMII_RX_DATA	(RGMII_RX_DATA),
	.RGMII_RX_CTL	(RGMII_RX_CTL),
	.RGMII_TX_CLK	(RGMII_TX_CLK),
	.RGMII_TX_DATA	(RGMII_TX_DATA),
	.RGMII_TX_CTL	(RGMII_TX_CTL),
	.RAM_ADDR		(),
	.RAM_DATA		(),
	.RAM_NWE		());    	

reg			SMI_CTRL	= 1'b1;
reg	[15:0]	SMI_REG		= 16'd0;
reg [3:0]	state		= 1'd1;
reg [4:0]	counter		= 5'd1;
reg 		RX_EN		= 1'b0;
reg [6:0]	test_packet_counter	= 7'd0;
reg [7:0]	test_packet [2048:0];

genvar i;
integer j;

parameter	start	= 4'd1,
			listen	= 4'd2,
			read	= 4'd3,
			respond	= 4'd4,
	 		write	= 4'd5,
	 		smi_done= 4'd6;

assign #4 clk_125MHZ = ~clk_125MHZ;
assign #20 clk_25MHZ = ~clk_25MHZ;
assign #200 clk_2_5MHZ = ~clk_2_5MHZ;
assign SMI_MDIO = MDIO_driver;
for(i = 0; i < 8; i = i + 1) begin
	assign #2 RGMII_RX_CLK[i] = RX_ACTIVE ? (LINK_RATE[i][1] ? clk_125MHZ : (LINK_RATE[i][0] ? clk_25MHZ : clk_2_5MHZ)) : {8{1'bz}};
	assign	RGMII_RX_DATA_CLK[i] = RX_ACTIVE ? (LINK_RATE[i][1] ? clk_125MHZ : (LINK_RATE[i][0] ? clk_25MHZ : clk_2_5MHZ)) : {8{1'bz}};
end

assign RGMII_RX_CTL = RX_ACTIVE ? {{RX_EN}, 7'd0} : {8{1'bz}};
assign DDR_DATA	= RGMII_RX_DATA_CLK[0] ? test_packet[test_packet_counter][7:4] : test_packet[test_packet_counter][3:0];
assign SDR_DATA	= SDR_SEL ? test_packet[test_packet_counter][3:0] : test_packet[test_packet_counter][7:4];
assign RX_DATA	= LINK_RATE[0][1] ? DDR_DATA : SDR_DATA;
assign RGMII_RX_DATA = RX_ACTIVE ? (RGMII_RX_CTL ? {RX_DATA, 28'hDDDDDDD} : 32'hDDDDDDDD) : {32{1'bz}};

always@(posedge RGMII_RX_DATA_CLK[0]) begin
	if(RX_EN) begin
		if(LINK_RATE[0][1] || SDR_SEL) begin
			if(RX_EN) begin
				test_packet_counter	<=	test_packet_counter + 1;
			end else begin
				test_packet_counter	<= 1'b0;
			end
		end 
		SDR_SEL	<= !SDR_SEL;
		
		if(test_packet_counter == 84 && (LINK_RATE[0][1] || SDR_SEL)) begin
			RX_EN <= 1'b0;
		end
	end else begin
		SDR_SEL <= 1'b0;
		test_packet_counter	<= 1'b0;
	end
end

always@(posedge SMI_MDC) begin
	case (state)
		start: begin
			SMI_CTRL <= SMI_MDIO;
			if(SMI_CTRL == 1'b0 && SMI_MDIO == 1'b1) begin
				state <= listen;
				counter <= 5'd2;
			end
		end
		listen: begin
			counter <= counter + 1;
			SMI_CTRL <= SMI_MDIO;
			if(counter == 3) begin
				if(SMI_CTRL == 1'b1 && SMI_MDIO == 1'b0)
					state <= read;
				else if(SMI_CTRL == 1'b0 && SMI_MDIO == 1'b1)begin
					state <= write;
				end
			end
		end
		read: begin
			counter <= counter + 1;
			if(counter < 5'd14) begin
				SMI_REG = SMI_REG << 1;
				SMI_REG[0] <= SMI_MDIO;
			end
			if(counter == 5'd14)
				state <= respond;
		end
		respond: begin
			counter <= counter + 1;
			MDIO_driver <= SMI_REG[counter[3:0]];
			if(counter == 5'd31) begin
				state <= start;
				counter <= 5'd0;
				MDIO_driver <= 1'bZ;
			end
		end
		write: begin
			counter <= counter + 1;
			if(counter == 5'd31) begin
				state <= start;
				counter <= 5'd0;
			end
		end
		default: state <= start;
	endcase
end 

initial
    begin
        clk_125MHZ = 1'b0;
		clk_25MHZ = 1'b0;
		clk_2_5MHZ = 1'b0;
        reset = 1'b0;
		MDIO_driver = 1'bz;
		RX_ACTIVE	= 1'b0;
		SMI_MDINT = 1'b1;
		RX_EN  = 1'b0;
		for(j = 0; j < 8; j = j + 1) begin
			LINK_RATE[j] = 2'b10;
		end
		SDR_SEL	<= 1'b0;
	
		test_packet[0]		<= 8'h55;	
		test_packet[1]		<= 8'h55;	
		test_packet[2]		<= 8'h55;	
		test_packet[3]		<= 8'h55;	
		test_packet[4]		<= 8'h55;	
		test_packet[5]		<= 8'h55;	
		test_packet[6]		<= 8'h5D;
		test_packet[7]		<= 8'hFE;	
		test_packet[8]		<= 8'hDC;	
		test_packet[9]		<= 8'hBA;	
		test_packet[10]		<= 8'h98;	
		test_packet[11]		<= 8'h76;	
		test_packet[12]		<= 8'h54;	
		test_packet[13]		<= 8'h32;	
		test_packet[14]		<= 8'h10;	
		test_packet[15]		<= 8'hDD;	
		test_packet[16]		<= 8'h65;	
		test_packet[17]		<= 8'hD9;	
		test_packet[18]		<= 8'hBE;	
		test_packet[19]		<= 8'h86;	
		test_packet[20]		<= 8'hDD;	
		test_packet[21]		<= 8'h60;	
		test_packet[22]		<= 8'h09;	
		test_packet[23]		<= 8'h0B;	
		test_packet[24]		<= 8'h00;	
		test_packet[25]		<= 8'h00;	
		test_packet[26]		<= 8'h10;	
		test_packet[27]		<= 8'h3A;	
		test_packet[28]		<= 8'hFF;	
		test_packet[29]		<= 8'hFE;	
		test_packet[30]		<= 8'h80;	
		test_packet[31]		<= 8'h00;	
		test_packet[32]		<= 8'h00;	
		test_packet[33]		<= 8'h00;	
		test_packet[34]		<= 8'h00;	
		test_packet[35]		<= 8'h00;	
		test_packet[36]		<= 8'h00;	
		test_packet[37]		<= 8'h04;	
		test_packet[38]		<= 8'h08;	
		test_packet[39]		<= 8'hD1;	
		test_packet[40]		<= 8'h8A;	
		test_packet[41]		<= 8'h6F;	
		test_packet[42]		<= 8'h97;	
		test_packet[43]		<= 8'h44;	
		test_packet[44]		<= 8'h14;	
		test_packet[45]		<= 8'hFF;	
		test_packet[46]		<= 8'h02;	
		test_packet[47]		<= 8'h00;	
		test_packet[48]		<= 8'h00;	
		test_packet[49]		<= 8'h00;	
		test_packet[50]		<= 8'h00;	
		test_packet[51]		<= 8'h00;	
		test_packet[52]		<= 8'h00;	
		test_packet[53]		<= 8'h00;	
		test_packet[54]		<= 8'h00;	
		test_packet[55]		<= 8'h00;	
		test_packet[56]		<= 8'h00;	
		test_packet[57]		<= 8'h00;	
		test_packet[58]		<= 8'h00;	
		test_packet[59]		<= 8'h00;	
		test_packet[60]		<= 8'h02;	
		test_packet[61]		<= 8'h85;	
		test_packet[62]		<= 8'h00;	
		test_packet[63]		<= 8'h2B;	
		test_packet[64]		<= 8'h31;	
		test_packet[65]		<= 8'h00;
		test_packet[66]		<= 8'h00;
		test_packet[67]		<= 8'h00;
		test_packet[68]		<= 8'h00;
		test_packet[69]		<= 8'h01;
		test_packet[70]		<= 8'h01;
		test_packet[71]		<= 8'h10;
		test_packet[72]		<= 8'h9A;
		test_packet[73]		<= 8'hDD;
		test_packet[74]		<= 8'h65;
		test_packet[75]		<= 8'hD9;
		test_packet[76]		<= 8'hBE;
		test_packet[77]		<= 8'hEC;
		test_packet[78]		<= 8'hB4;
		test_packet[79]		<= 8'h73;
		test_packet[80]		<= 8'h17;
		test_packet[81]		<= 8'h2E;
		test_packet[82]		<= 8'hB3;
		test_packet[83]		<= 8'h4C;
		test_packet[84]		<= 8'h8D;
		test_packet[85]		<= 8'h00;
		test_packet[86]		<= 8'h00;
		test_packet[87]		<= 8'h00;
		test_packet[88]		<= 8'h00;
		test_packet[89]		<= 8'h00;
		test_packet[90]		<= 8'h00;
		test_packet[91]		<= 8'h00;
		test_packet[92]		<= 8'h00;
		test_packet[93]		<= 8'h00;
		test_packet[94]		<= 8'h00;
		test_packet[95]		<= 8'h00;
		test_packet[96]		<= 8'h00;
		test_packet[97]		<= 8'h00;
		test_packet[98]		<= 8'h00;
		test_packet[99]		<= 8'h00;
		test_packet[100]	<= 8'h00;
		test_packet[101]	<= 8'h00;
		test_packet[102]	<= 8'h00;
		test_packet[103]	<= 8'h00;
		test_packet[104]	<= 8'h00;
		test_packet[105]	<= 8'h00;
		test_packet[106]	<= 8'h00;
		test_packet[107]	<= 8'h00;
		test_packet[108]	<= 8'h00;
		test_packet[109]	<= 8'h00;
		test_packet[110]	<= 8'h00;
		test_packet[111]	<= 8'h00;
		test_packet[112]	<= 8'h00;
		test_packet[113]	<= 8'h00;
		test_packet[114]	<= 8'h00;
		test_packet[115]	<= 8'h00;
		test_packet[116]	<= 8'h00;
		test_packet[117]	<= 8'h00;
		test_packet[118]	<= 8'h00;
		test_packet[119]	<= 8'h00;
		test_packet[120]	<= 8'h00;
		test_packet[121]	<= 8'h00;
		test_packet[122]	<= 8'h00;
		test_packet[123]	<= 8'h00;
		test_packet[124]	<= 8'h00;
		test_packet[125]	<= 8'h00;
		test_packet[126]	<= 8'h00;
		test_packet[127]	<= 8'h00;

		#2
		clk_25MHZ = 1'b0;
		#30
		reset = 1'b1;
		#32000
		RX_ACTIVE	= 1'b1;
		#580000
		SMI_MDINT = 1'b0;
		#100
		SMI_MDINT = 1'b1;
		#22008
		RX_EN = 1'b1;
		#80000
		RX_EN = 1'b1;
		#700
		RX_EN = 1'b1;
    end
endmodule