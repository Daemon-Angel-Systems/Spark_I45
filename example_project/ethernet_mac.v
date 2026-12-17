module mac_decoder (
	input			RGMII_NRESET,
	input			RGMII_CLK,
	input			RGMII_EN,
	input	[7:0]	RGMII_DATA,

	input			SYS_CLK,
	input			SYS_NRESET,
	input			DDR,

	output			NEXT_BYTE,
	output			LAST_BYTE,
	output	[7:0]	DATA,

	output			ACCEPT,
	output			FLUSH);

	reg				RGMII_EN_DEBUG;
	reg		[7:0]	RGMII_DATA_DEBUG;
	reg 	[7:0]	FLUSH_CNTR;

	reg				NEXT_BYTE_DEBUG;
	reg				LAST_BYTE_DEBUG;
	reg		[7:0]	DATA_DEBUG;

	wire 	[7:0]	CDC_DATA;
	wire			CDC_NEXT_BYTE;
	wire 			CDC_LAST_BYTE;

	wire 	[7:0]	STRIPPED_DATA;
	wire			STRIPPED_NEXT_BYTE;
	wire 			STRIPPED_LAST_BYTE;

	integer	i;

	cdc_in_port cdc_in_port_inst(
		.RX_NRESET				(RGMII_NRESET),
		.RX_CLK					(RGMII_CLK),
		.RX_EN					(RGMII_EN),
		.RX_DATA				(RGMII_DATA),

		.SYS_CLK				(SYS_CLK),
		.SYS_NRESET				(SYS_NRESET),

		.DDR					(DDR),
		
		.EN						(CDC_NEXT_BYTE),
		.NEXT_BYTE				(CDC_NEXT_BYTE),
		.LAST_BYTE				(CDC_LAST_BYTE),
		.DATA					(CDC_DATA));
	
	preamble_stripped preamble_strip_inst(
		.NRESET					(SYS_NRESET),

		.SYS_CLK				(SYS_CLK),
		.IN_NEXT_BYTE			(CDC_NEXT_BYTE), 
		.IN_LAST_BYTE			(CDC_LAST_BYTE),
		.IN_DATA				(CDC_DATA),

		.OUT_NEXT_BYTE			(STRIPPED_NEXT_BYTE), 	
		.OUT_LAST_BYTE			(STRIPPED_LAST_BYTE),	
		.OUT_DATA				(STRIPPED_DATA));		


	crc_checker crc_check_inst(
		.CLK					(SYS_CLK),
		.NRESET					(SYS_NRESET),

		.IN_NEXT_BYTE			(STRIPPED_NEXT_BYTE),
		.IN_LAST_BYTE			(STRIPPED_LAST_BYTE),
		.IN_DATA				(STRIPPED_DATA),

		.OUT_NEXT_BYTE			(NEXT_BYTE),
		.OUT_LAST_BYTE			(LAST_BYTE),
		.OUT_DATA				(DATA),

		.CRC_GOOD				(ACCEPT),
		.CRC_BAD				(FLUSH));
	

	always@(posedge SYS_CLK or negedge SYS_NRESET) begin
		if(!SYS_NRESET) begin
			RGMII_EN_DEBUG		<= 1'b0;
			RGMII_DATA_DEBUG	<= 8'h00;
			FLUSH_CNTR			<= 8'd0;

			NEXT_BYTE_DEBUG		<= 1'b0;
			LAST_BYTE_DEBUG		<= 1'b0;
			DATA_DEBUG			<= 8'h00;
		end else begin
			RGMII_EN_DEBUG		<= RGMII_EN;
			RGMII_DATA_DEBUG	<= RGMII_DATA;

			NEXT_BYTE_DEBUG		<= NEXT_BYTE;
			LAST_BYTE_DEBUG		<= LAST_BYTE;
			DATA_DEBUG			<= DATA;

			if(FLUSH) begin
				FLUSH_CNTR		<= FLUSH_CNTR + 8'd1;
			end
		end
	end
endmodule

module mac_encoder (
	input			SYS_CLK,
	input			SYS_NRESET,

	output			NEXT_BYTE,
	input			LAST_BYTE,
	input			EN,
	input	[7:0]	DATA,
	
	output			TX_EN,
	input			TX_NEXT_BYTE,
	output	[7:0]	TX_DATA);

	reg 			IN_BUF_EN;
	reg 			IN_BUF_NEXT_BYTE;
	reg 			IN_BUF_LAST_BYTE;
	reg 	[7:0]	IN_BUF_DATA;

	wire 			CRC_EN;
	wire 			CRC_LAST_BYTE;
	wire 	[7:0]	CRC_DATA;

	wire 			PRE_APPEND;
	wire 			IPG;
	wire 	[7:0]	PREAMBLE;
	
	crc_appender crc_append_inst(
		.CLK					(SYS_CLK),
		.NRESET					(SYS_NRESET),

		.IN_NEXT_BYTE			(NEXT_BYTE),
		.IN_EN					(EN),
		.IN_LAST_BYTE			(LAST_BYTE),
		.IN_DATA				(DATA),

		.OUT_NEXT_BYTE			(TX_NEXT_BYTE && !PRE_APPEND && !IPG),
		.OUT_EN					(CRC_EN),
		.OUT_LAST_BYTE			(CRC_LAST_BYTE),
		.OUT_DATA				(CRC_DATA));

	preamble_appender pre_append_inst(
		.SYS_CLK				(SYS_CLK),
		.NRESET					(SYS_NRESET),

		.EN						(CRC_EN && !IPG),
		.NEXT_BYTE				(TX_NEXT_BYTE),
		.LAST_BYTE				(CRC_LAST_BYTE),
		
		.PRE_DATA				(PREAMBLE),
		.PRE_APPEND				(PRE_APPEND));

	ipg_inserter	ipg_inserter_inst(
		.SYS_CLK				(SYS_CLK),
		.NRESET					(SYS_NRESET),

		.NEXT_BYTE				(TX_NEXT_BYTE),
		.LAST_BYTE				(CRC_LAST_BYTE),

		.IPG					(IPG));

	assign	TX_EN	= CRC_EN && !IPG;
	assign	TX_DATA	= PRE_APPEND ? PREAMBLE : CRC_DATA;
		
	always@(posedge SYS_CLK or negedge SYS_NRESET) begin
		if(!SYS_NRESET) begin
			IN_BUF_EN			<= 1'b0;
			IN_BUF_NEXT_BYTE	<= 1'b0;
			IN_BUF_LAST_BYTE	<= 1'b0;
			IN_BUF_DATA			<= 8'd0;
		end else begin
			IN_BUF_EN			<= EN;
			IN_BUF_NEXT_BYTE	<= NEXT_BYTE;
			if(NEXT_BYTE) begin
				IN_BUF_LAST_BYTE	<= LAST_BYTE;
				IN_BUF_DATA			<= DATA;
			end
		end
	end
endmodule
