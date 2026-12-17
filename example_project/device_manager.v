module device_manager(
	input 			CLK_125MHZ,
	input			GLOBAL_NRESET,

	output			SMI_MDC,
	inout			SMI_MDIO,
	input			SMI_MDINT,
	output			PHY_NRESET,

	inout	[7:0]	RGMII_RX_CLK,
	inout	[31:0]	RGMII_RX_DATA,
	inout	[7:0]	RGMII_RX_CTL,

	output	[7:0]	RGMII_TX_CLK,
	output	[31:0]	RGMII_TX_DATA,
	output	[7:0]	RGMII_TX_CTL,

	output	[16:0]	RAM_ADDR,
	inout	[7:0]	RAM_DATA,
	output			RAM_NWE);

	reg				TICK_5MHZ;
	reg 	[5:0]	TICK_5MHZ_CNTR;
	reg				TICK_1MHZ;
	reg 	[2:0]	TICK_1MHZ_CNTR;

	reg 	[31:0]	TIMER;

	reg		[38:0]	SMI_INSTR				[31:0]; 
	reg 	[38:0]	SMI_INSTR_REG			[3:0];
	reg		[8:0]	SMI_INSTR_CNTR;
	reg 	[2:0]	SMI_ADDR_CNTR;
	reg 	[2:0]	SMI_ADDR_CNTR_PLUS1;

	reg				ACTIVATE_PHY_NRESET_EN;
	reg				HOLD_PHY_NRESET_EN;
	reg				RELEASE_PHY_NRESET_EN;
	reg				PHY_STARTUP_EN;
	reg 			NORM_OP_EN;
	reg 			SMI_CONFIG_STATE;

	reg 	[7:0]	LINK_ACTIVE		[1:0];
	reg 	[1:0]	LINK_RATE		[1:0]		[7:0];

	reg 			SMI_DATA_VALID_REG;
	reg 			SMI_END_PHY;
	reg 			SMI_INSTR_CNTR_EQ14;
	reg 			SMI_INSTR_CNTR_EQ15;

	wire 			SMI_INIT_DONE;
	wire 			SMI_INIT_END_ADDR;

	wire	[7:0]	RX_CLK;
	wire	[7:0]	RX_DATA		[7:0];
	wire 	[7:0]	RX_EN;
	wire 	[7:0]	TX_NEXT_BYTE;
	wire	[7:0]	TX_DATA		[7:0];
	wire 	[7:0]	TX_EN;

	wire	[4:0]	SMI_PHY_ADDR;
	wire	[4:0]	SMI_REG_ADDR;
	wire	[15:0]	SMI_WDATA;
	wire 	[15:0]	SMI_RMW_MASK;
	wire			SMI_READ_EN;
	wire	[15:0]	SMI_READ_DATA;
	wire			SMI_WRITE_EN;
	wire			SMI_DATA_VALID;
	wire			SMI_DATA_VALID_EDGE;
	
	wire			RGMII_RX_SETUP;

	wire 	[7:0]	DDR;
	
	wire 	[7:0]	BUF_EMPTY;

	wire	[3:0]	PORT_NUM			[7:0];

	wire 	[7:0]	IN_NEXT_BYTE;
	wire 	[7:0]	IN_LAST_BYTE;
	wire 	[7:0]	IN_ACCEPT;
	wire 	[7:0]	IN_FLUSH;
	wire 	[63:0]	IN_DATA;

	wire	[7:0]	OUT_NEXT_BYTE;
	wire	[7:0]	OUT_LAST_BYTE;
	wire	[7:0]	OUT_EN;
	wire	[63:0]	OUT_DATA;

	wire 			SYS_NRESET;
	wire 	[7:0]	RGMII_NRESET;

	wire 	[7:0]	ASYNC_LINK_ACTIVE;
	wire	[1:0]	ASYNC_LINK_RATE				[7:0];

	genvar	i;
	integer	j;

`ifndef SYNTHESIS //To allow simulation to skip long waits			
	localparam	
		ACTIVATE_PHY_NRESET	= 32'd22,
		HOLD_PHY_NRESET		= ACTIVATE_PHY_NRESET + 32'd1,
		RELEASE_PHY_NRESET	= HOLD_PHY_NRESET + 32'd1,
		PHY_STARTUP			= RELEASE_PHY_NRESET + 32'd10;
`else
	localparam
		ACTIVATE_PHY_NRESET	= 32'd2200, 						//Wait approx 2.2 ms (min 2ms) after PHY_CLK has stabilized to activate PHY_NRESET
		HOLD_PHY_NRESET		= ACTIVATE_PHY_NRESET + 32'd1,		//Hold PHY_NRESET active approx 1 us (min 100 ns) 
		RELEASE_PHY_NRESET	= HOLD_PHY_NRESET + 32'd1,			//Wait 1 us (min a few ns) after PHY_NRESET is released before releasing the RGMII_RX pins to be driven by the PHY
		PHY_STARTUP			= RELEASE_PHY_NRESET + 32'd15200;	//Wait 15.2 ms (min 15ms) after PHY_NRESET is released before PHY startup and SMI is used
`endif

	assign	PHY_NRESET				= !ACTIVATE_PHY_NRESET_EN || RELEASE_PHY_NRESET_EN;
	assign	RGMII_RX_SETUP			= ACTIVATE_PHY_NRESET_EN && !RELEASE_PHY_NRESET_EN;
	assign	SMI_INIT_END_ADDR		= SMI_INSTR_CNTR_EQ14;
	assign	SMI_INIT_DONE			= SMI_INIT_END_ADDR && SMI_END_PHY;

	reset_synchronizer sys_clk_sync_reset(
		.CLK			(CLK_125MHZ),
		.NRESET			(GLOBAL_NRESET),
		.SYNC_NRESET	(SYS_NRESET));

	for(i = 0; i < 8; i = i + 1) begin
		assign	PORT_NUM[i]			= i;
		assign	DDR[i]				= LINK_RATE[1][i][1];

		reset_synchronizer sys_clk_sync_reset(
			.CLK					(RX_CLK[i]),
			.NRESET					(GLOBAL_NRESET),
			.SYNC_NRESET			(RGMII_NRESET[i]));

		ecp5_rgmii_rx rx_port(
			.NRESET					(RGMII_NRESET[i]),

			.RGMII_RX_CLK			(RGMII_RX_CLK[i]),
			.RGMII_RX_DATA			(RGMII_RX_DATA[3+(4*i):4*i]),
			.RGMII_RX_CTL			(RGMII_RX_CTL[i]),

			.DRIVER_EN				(RGMII_RX_SETUP),
			.RGMII_RX_CLK_DRIVER	(1'b0),
			.RGMII_RX_DATA_DRIVER	(PORT_NUM[i]),
			.RGMII_RX_CTL_DRIVER	(1'b0),

			.RX_CLK					(RX_CLK[i]),
			.RX_DV					(RX_EN[i]),
			.RX_ER					(),
			.RX_DATA				(RX_DATA[i]),
			
			.DUPLEX					(),
			.DATA_RATE				(ASYNC_LINK_RATE[i]),
			.LINK_UP				(ASYNC_LINK_ACTIVE[i]));

		mac_decoder mac_decoder_inst(
			.RGMII_NRESET			(RGMII_NRESET[i]),
			.RGMII_CLK				(RX_CLK[i]),
			.RGMII_EN				(RX_EN[i]),
			.RGMII_DATA				(RX_DATA[i]),

			.SYS_CLK				(CLK_125MHZ),
			.SYS_NRESET				(SYS_NRESET),
			.DDR					(DDR[i]),

			.NEXT_BYTE				(IN_NEXT_BYTE[i]),
			.LAST_BYTE				(IN_LAST_BYTE[i]),
			.DATA					(IN_DATA[7+(8*i):8*i]),

			.ACCEPT					(IN_ACCEPT[i]),
			.FLUSH					(IN_FLUSH[i]));

		mac_encoder mac_encoder_inst(
			.SYS_CLK				(CLK_125MHZ),
			.SYS_NRESET				(SYS_NRESET),

			.EN						(OUT_EN[i]),
			.NEXT_BYTE				(OUT_NEXT_BYTE[i]),
			.LAST_BYTE				(OUT_LAST_BYTE[i]),
			.DATA					(OUT_DATA[7+(8*i):8*i]),
			
			.TX_EN					(TX_EN[i]),
			.TX_NEXT_BYTE			(TX_NEXT_BYTE[i]),
			.TX_DATA				(TX_DATA[i]));

		ecp5_rgmii_tx tx_port(
			.CLK_125MHZ				(CLK_125MHZ),
			.NRESET					(SYS_NRESET),
			.DATA_RATE				(LINK_RATE[1][i]),

			.TX_DV					(TX_EN[i]),
			.TX_ER					(1'b0),
			.TX_READY				(TX_NEXT_BYTE[i]),
			.TX_DATA				(TX_DATA[i]),

			.OUTPUT_EN				(NORM_OP_EN),
			.RGMII_TX_CLK			(RGMII_TX_CLK[i]),
			.RGMII_TX_DATA			(RGMII_TX_DATA[3+(4*i):4*i]),
			.RGMII_TX_CTL			(RGMII_TX_CTL[i]));
	end

	reflect_demo reflect_demo_inst(
		.CLK_125MHZ		(CLK_125MHZ),
		.NRESET			(SYS_NRESET),

		.RX_NEXT_BYTE	(IN_NEXT_BYTE),
		.RX_LAST_BYTE	(IN_LAST_BYTE),
		.RX_DATA		(IN_DATA),
		.RX_ACCEPT		(IN_ACCEPT),
		.RX_FLUSH		(IN_FLUSH),

		.TX_EN			(OUT_EN),
		.TX_DATA		(OUT_DATA),
		.TX_NEXT_BYTE	(OUT_NEXT_BYTE),
		.TX_LAST_BYTE	(OUT_LAST_BYTE));

	smi smi_interface(
		.CLK		(CLK_125MHZ),
		.TICK		(TICK_5MHZ),
		.NRESET		(SYS_NRESET),

		.PHY_ADDR	(SMI_PHY_ADDR),
		.REG_ADDR	(SMI_REG_ADDR),
		.READ_EN	(SMI_CONFIG_STATE ? SMI_READ_EN : 1'b0),
		.WRITE_EN	(SMI_CONFIG_STATE ? SMI_WRITE_EN : 1'b0),
		.WDATA		(SMI_WDATA),
		.RMW_MASK	(SMI_RMW_MASK),
		.RDATA		(SMI_READ_DATA),
		.DATA_VALID	(SMI_DATA_VALID),

		.MDC		(SMI_MDC),
		.MDIO		(SMI_MDIO));

	assign	SMI_PHY_ADDR		= SMI_ADDR_CNTR;
	assign	SMI_REG_ADDR		= SMI_INSTR_REG[1][38:34];
	assign	SMI_WRITE_EN		= SMI_INSTR_REG[1][32];
	assign	SMI_READ_EN			= SMI_INSTR_REG[1][33];
	assign	SMI_WDATA			= SMI_INSTR_REG[1][15:0];
	assign	SMI_RMW_MASK		= SMI_INSTR_REG[1][31:16];

	assign	SMI_DATA_VALID_EDGE	= SMI_DATA_VALID_REG && !SMI_DATA_VALID;

	initial begin
		//SMI_INSTRUCTION Format: {REG_ADDR[38:34], READ_EN[33], WRITE_EN[32], RMW_MASK[31:16], WRITE_DATA[15:0]}
		SMI_INSTR[00]	<= {5'h1F, 2'b01, 16'h0000, 16'h0002};	//REG 0x1F		W:	Enable access to REG16-30 extended register space 2
		SMI_INSTR[01]	<= {5'h14, 2'b11, 16'h87FF, 16'h0044};	//REG 0x14 Ext2	RMW:2.0 ns delay to RX_CLK, 2.0 ns delay to TX_CLK 
		SMI_INSTR[02]	<= {5'h14, 2'b10, 16'h0000, 16'h0000};	//REG 0x14 Ext2	R:	Read REG 0x14 to ensure delay setting
		SMI_INSTR[03]	<= {5'h1F, 2'b01, 16'h0000, 16'h52B5};	//REG 0x1F		W:	-- Select Token Ring page -- Enable access to Token Ring page
		SMI_INSTR[04]	<= {5'h10, 2'b01, 16'h0000, 16'hA7F8};	//REG 0x10 Hid	W:	-- LinkDetectCtrl update -- Update LinkDetectCtrl or read-setup key on the Token Ring page
		SMI_INSTR[05]	<= {5'h11, 2'b11, 16'h0018, 16'h0018};	//REG 0x11 Hid	RMW:
		SMI_INSTR[06]	<= {5'h10, 2'b01, 16'h0000, 16'h87F8};	//REG 0x10 Hid	W:	Commit key
		SMI_INSTR[07]	<= {5'h10, 2'b01, 16'h0000, 16'hAFA4};	//REG 0x10 Hid	W:	-- VgaThresh100 update -- WRITE reg16 = 0xAFA4 (read-setup key)
		SMI_INSTR[08]	<= {5'h12, 2'b11, 16'h007F, 16'h0018};	//REG 0x12 Hid	RMW:reg18_mod = (reg18_val & ~16'h007F) | 16'h0018 (bits[6:0] = 24)
		SMI_INSTR[09]	<= {5'h10, 2'b01, 16'h0000, 16'h8FA4};	//REG 0x10 Hid	W:	Commit key
		SMI_INSTR[10]	<= {5'h10, 2'b01, 16'h0000, 16'hAF92};	//REG 0x10 Hid	W:	-- VgaGain10 update -- WRITE reg16 = 0xAF92 (read-setup key)
		SMI_INSTR[11]	<= {5'h12, 2'b11, 16'h0001, 16'h0000};	//REG 0x12 Hid	RMW:reg18_mod2 = (reg18_val2 & ~16'h0001) | 16'h0000 (bit[0] = 0)
		SMI_INSTR[12]	<= {5'h11, 2'b11, 16'hF000, 16'h1000};	//REG 0x11 Hid	RMW:reg17_mod2 = (reg17_val2 & ~16'hF000) | 16'h1000 (bits[15:12] = 1)
		SMI_INSTR[13]	<= {5'h10, 2'b01, 16'h0000, 16'h8F92};	//REG 0x10 Hid	W:	Commit key
		SMI_INSTR[14]	<= {5'h1F, 2'b01, 16'h0000, 16'h0000};	//REG 0x1F		W:	-- Return to standard register page --
		SMI_INSTR[15]	<= 39'h0000000000;						//Terminating instruction
	end

	always@(posedge CLK_125MHZ or negedge SYS_NRESET) begin
		if(!SYS_NRESET) begin
			TICK_5MHZ				<= 1'b0;
			TICK_5MHZ_CNTR			<= 6'd0;
			TICK_1MHZ				<= 1'b0;
			TICK_1MHZ_CNTR			<= 3'd0;
			TIMER					<= 32'd0;
			
			ACTIVATE_PHY_NRESET_EN	<= 1'b0;
			HOLD_PHY_NRESET_EN		<= 1'b0;
			RELEASE_PHY_NRESET_EN	<= 1'b0;
			PHY_STARTUP_EN			<= 1'b0;
			NORM_OP_EN				<= 1'b0;
			
			SMI_DATA_VALID_REG		<= 1'b0;

			SMI_INSTR_CNTR_EQ14		<= 1'b0;
			SMI_INSTR_CNTR_EQ15		<= 1'b0;

			SMI_CONFIG_STATE		<= 1'b0;
			SMI_END_PHY				<= 1'b0;
			LINK_ACTIVE[0] 			<= 8'h00;

			`ifndef SYNTHESIS //Skip over the initialization commands to expedite simulation
				SMI_INSTR_CNTR		<= 9'd10;
				SMI_ADDR_CNTR		<= 3'd6;
				SMI_ADDR_CNTR_PLUS1	<= 3'd7;
				
			`else 
				SMI_INSTR_CNTR		<= 9'd0; 
				SMI_ADDR_CNTR 		<= 3'd0; 
				SMI_ADDR_CNTR_PLUS1	<= 3'd1;
			`endif
			LINK_ACTIVE[1] 			<= 8'h00;	

			for(j = 0; j < 8; j = j + 1) begin
				LINK_RATE[0][j]		<= 2'b00;
				LINK_RATE[1][j]		<= 2'b00;
			end

			for(j = 0; j < 4; j = j + 1) begin
				SMI_INSTR_REG[j]	<= 39'h0000000000;
			end
		end else begin
			for(j = 0; j < 8; j = j + 1) begin
				LINK_ACTIVE[0][j]	<= ASYNC_LINK_ACTIVE[j];
				LINK_ACTIVE[1][j]	<= LINK_ACTIVE[0][j];
				LINK_RATE[0][j]		<= ASYNC_LINK_RATE[j];
				LINK_RATE[1][j]		<= LINK_RATE[0][j];
			end

			SMI_INSTR_REG[0]		<= SMI_INSTR[SMI_INSTR_CNTR];
			SMI_INSTR_REG[1]		<= SMI_INSTR_REG[0];
			SMI_INSTR_REG[2]		<= SMI_INSTR_REG[1];
			SMI_INSTR_REG[3]		<= SMI_INSTR_REG[2];
			SMI_DATA_VALID_REG		<= SMI_DATA_VALID;
			TICK_5MHZ_CNTR			<= TICK_5MHZ ? 6'd0 : TICK_5MHZ_CNTR + 6'd1;
			if(TICK_5MHZ) begin
				TICK_1MHZ_CNTR	<= TICK_1MHZ_CNTR >= 3'd4 ? 3'd0 : TICK_1MHZ_CNTR + 3'd1;
			end

			if(TICK_1MHZ) begin
				TIMER			<= TIMER + 32'd1;
			end

			TICK_5MHZ			<= TICK_5MHZ ? 1'b0 : TICK_5MHZ_CNTR >= 6'd23;
			TICK_1MHZ			<= TICK_5MHZ && TICK_1MHZ_CNTR >= 3'd4;

			ACTIVATE_PHY_NRESET_EN	<= TIMER >= ACTIVATE_PHY_NRESET;
			HOLD_PHY_NRESET_EN		<= TIMER >= HOLD_PHY_NRESET;
			RELEASE_PHY_NRESET_EN	<= TIMER >= RELEASE_PHY_NRESET;
			PHY_STARTUP_EN			<= TIMER >= PHY_STARTUP;

			NORM_OP_EN				<= NORM_OP_EN ? 1'b1 : SMI_INSTR_CNTR_EQ15;

			SMI_INSTR_CNTR_EQ14		<= SMI_INSTR_CNTR == 9'd14;
			SMI_INSTR_CNTR_EQ15		<= SMI_INSTR_CNTR == 9'd15;

			if(SMI_CONFIG_STATE) begin
				if(SMI_DATA_VALID_EDGE) begin
					if(SMI_INIT_END_ADDR && !SMI_END_PHY) begin
						SMI_INSTR_CNTR		<= 9'd0;
						SMI_ADDR_CNTR		<= SMI_ADDR_CNTR_PLUS1;
						SMI_ADDR_CNTR_PLUS1	<= SMI_ADDR_CNTR_PLUS1 + 3'd1;
					end else begin
						SMI_INSTR_CNTR		<= SMI_INSTR_CNTR + 9'd1;
					end	
				end
			end 

			SMI_CONFIG_STATE		<= PHY_STARTUP_EN && !NORM_OP_EN;
			SMI_END_PHY				<= SMI_ADDR_CNTR == 3'd7;
		end
	end
endmodule
