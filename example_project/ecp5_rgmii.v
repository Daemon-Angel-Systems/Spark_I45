module ecp5_rgmii_rx(
	input			NRESET,

	inout			RGMII_RX_CLK,
	inout	[3:0]	RGMII_RX_DATA,
	inout			RGMII_RX_CTL,

	input			DRIVER_EN,
	input			RGMII_RX_CLK_DRIVER,
	input	[3:0]	RGMII_RX_DATA_DRIVER,
	input			RGMII_RX_CTL_DRIVER,

	output			RX_CLK,
	output			RX_DV,
	output			RX_ER,
	output	[7:0]	RX_DATA,
	
	output			DUPLEX,
	output	[1:0]	DATA_RATE,
	output			LINK_UP);

	reg 			DUPLEX_REG;
	reg 	[1:0]	DATA_RATE_REG;
	reg 			LINK_UP_REG;

	wire	[3:0]	RX_DATA_BUFF;
	wire			RX_CTL_BUFF;
	wire 	[1:0]	RX_CTL_DDR;

	genvar	j;

	for(j = 0; j < 4; j = j + 1) begin
		BB IO_DATA_BUFF(
			.I		(RGMII_RX_DATA_DRIVER[j]),
			.O		(RX_DATA_BUFF[j]),
			.B		(RGMII_RX_DATA[j]),
			.T		(!DRIVER_EN));

		IDDRX1F IDDR_DATA(
			.D		(RX_DATA_BUFF[j]),
			.SCLK	(RX_CLK),
			.RST	(!NRESET),
			.Q0		(RX_DATA[j]),
			.Q1		(RX_DATA[j+4]));
	end

	BB IO_CLK_BUFF(
		.I		(RGMII_RX_CLK_DRIVER), 
		.O		(RX_CLK),
		.B		(RGMII_RX_CLK),
		.T		(!DRIVER_EN));

	BB IO_EN_BUFF(
		.I		(RGMII_RX_CTL_DRIVER),
		.O		(RX_CTL_BUFF),
		.B		(RGMII_RX_CTL),
		.T		(!DRIVER_EN));

	IDDRX1F IDDR_EN(
		.D		(RX_CTL_BUFF),
		.SCLK	(RX_CLK),
		.RST	(!NRESET),
		.Q0		(RX_CTL_DDR[0]),
		.Q1		(RX_CTL_DDR[1]));

	assign	RX_DV			= RX_CTL_DDR[0];
	assign	RX_ER 			= RX_CTL_DDR[0] ^ RX_CTL_DDR[1];
	assign	DUPLEX			= DUPLEX_REG;
	assign	DATA_RATE		= DATA_RATE_REG;
	assign	LINK_UP			= LINK_UP_REG;

	always@ (posedge RX_CLK or negedge NRESET) begin
		if(!NRESET) begin
			DUPLEX_REG		<= 1'b0;
			DATA_RATE_REG	<= 2'b00;
			LINK_UP_REG		<= 1'b0;
		end else begin
			if(!RX_DV && !RX_ER) begin
				DUPLEX_REG		<= RX_DATA[3];
				DATA_RATE_REG	<= RX_DATA[2:1];
				LINK_UP_REG		<= RX_DATA[0];
			end
		end
	end
endmodule

module ecp5_rgmii_tx(
	input			CLK_125MHZ,
	input			NRESET,
	input	[1:0]	DATA_RATE, // 2'b10 = 1000 Mbps, 2'b01 = 100 Mbps, 2'b00 = 10 Mbps
	
	input			TX_DV,
	input			TX_ER,
	output			TX_READY,
	input	[7:0]	TX_DATA,
	
	input			OUTPUT_EN,
	output			RGMII_TX_CLK,
	output	[3:0]	RGMII_TX_DATA,
	output			RGMII_TX_CTL);

	reg 	[1:0]	CLK;
	reg 	[5:0]	CNTR;
	reg 	[7:0]	DATA;
	reg 	[1:0]	CTL;
	reg 			SDR_EN;
	reg 			X_HOLD;	// TX_EN^TX_ER of the nibble whose TXC falling edge is at count 0
	reg 			CLK_TICK;
	
	wire 			DDR;
	wire 			FAST_EHTERNET;

	wire 			CLK_BUFF;
	wire 	[3:0]	DATA_BUFF;
	wire 			CTL_BUFF;

	genvar	j;

	assign	DDR				= DATA_RATE[1];
	assign	FAST_EHTERNET	= DATA_RATE[0];
	assign	TX_READY		= DDR || (CLK_TICK && SDR_EN);
	
	for(j = 0; j < 4; j = j + 1) begin
		ODDRX1F ODDR_DATA(
			.D0		(DATA[j]),
			.D1		(DATA[j+4]),
			.SCLK	(CLK_125MHZ),
			.RST	(!NRESET),
			.Q		(DATA_BUFF[j]));

		OBZ IO_DATA_BUFF(
			.I		(DATA_BUFF[j]),
			.O		(RGMII_TX_DATA[j]),
			.T		(!OUTPUT_EN));
	end

	ODDRX1F ODDR_CLK(
		.D0		(CLK[0]),
		.D1		(CLK[1]),
		.SCLK	(CLK_125MHZ),
		.RST	(!NRESET),
		.Q		(CLK_BUFF));

	OBZ IO_CLK_BUFF(
		.I		(CLK_BUFF),
		.O		(RGMII_TX_CLK),
		.T		(!OUTPUT_EN));

	ODDRX1F ODDR_CTL(
		.D0		(CTL[0]),
		.D1		(CTL[1]),
		.SCLK	(CLK_125MHZ),
		.RST	(!NRESET),
		.Q		(CTL_BUFF));

	OBZ IO_EN_BUFF(
		.I		(CTL_BUFF),
		.O		(RGMII_TX_CTL),
		.T		(!OUTPUT_EN));

	always@ (posedge CLK_125MHZ) begin
		if(!NRESET) begin
			CLK			<= 2'b00;
			CTL			<= 2'b00;
			DATA		<= 8'h00;
			CNTR		<= 6'd0;
			SDR_EN		<= 1'b0;
			X_HOLD		<= 1'b0;
			CLK_TICK	<= 1'b0;
		end else begin
			if(DDR)	begin
				CLK		<= 2'b01;
				DATA	<= TX_DATA;
				CTL		<= {TX_DV ^ TX_ER, TX_DV};
			end else begin
				if(FAST_EHTERNET) begin
					CLK		<= CNTR == 6'd2 ? 2'b10 : (CNTR > 6'd2 ? 2'b11 : 2'b00);
					CTL		<= CNTR == 6'd0 ? {2{X_HOLD}} : (CNTR > 6'd3 ? {2{TX_DV ^ TX_ER}} : {2{TX_DV}});
				end else begin
					CLK		<= CNTR > 6'd24 ? 2'b11 : 2'b00;
					CTL		<= CNTR == 6'd0 ? {2{X_HOLD}} : (CNTR > 6'd38 ? {2{TX_DV ^ TX_ER}} : {2{TX_DV}});
				end
				DATA	<= SDR_EN ? {2{TX_DATA[7:4]}} : {2{TX_DATA[3:0]}};
			end
			
			X_HOLD 		<= TX_DV ^ TX_ER;

			CLK_TICK	<= CNTR == (FAST_EHTERNET ? 6'd3 : 6'd48);
			CNTR		<= CLK_TICK ? 6'd0 : CNTR + 6'd1;
	
			if(CLK_TICK) begin
				SDR_EN	<= ~SDR_EN;
			end
		end
	end
endmodule
