//Serial Managment Interface for an Ethernet PHY
//Tick signal is double the MDC clock rate, so that the tick can generate MDC
module smi(
	input			CLK,
	input			TICK,
	input			NRESET,
	input	[4:0]	PHY_ADDR,
	input	[4:0]	REG_ADDR,
	input			READ_EN,
	input			WRITE_EN,
	input	[15:0]	WDATA,
	input	[15:0]	RMW_MASK,	//Read, modify, write mask when READ_EN and WRITE_EN are both high
	output	[15:0]	RDATA,
	output			DATA_VALID,
	output	reg		MDC,
	inout			MDIO);

	reg 		MDIO_OUT		= 1'b0;
	reg [31:0]	SMI_FRAME		= 32'd0;
	reg			WRITE_EN_BUFF	= 1'b0;
	reg [15:0]	WDATA_BUFF		= 16'd0;
	reg [15:0]	RDATA_BUFF		= 16'd0;
	reg			READ_EN_BUFF	= 1'b0;
	reg [15:0]	RMW_MASK_BUFF	= 16'd0;
	reg [4:0]	PHY_ADDR_BUFF	= 5'd0;
	reg [4:0]	REG_ADDR_BUFF	= 5'd0;
	reg [4:0]	CNTR			= 5'd0;
	reg  		OUT_EN			= 1'b0;

	reg 		MDIO_IN_REG;

	wire [15:0]	RMW_DATA;
	wire		MDIO_IN;
	
	genvar	i;

	BB IO_DATA_BUFF(
		.I		(MDIO_OUT),
		.O		(MDIO_IN),
		.B		(MDIO),
		.T		(!OUT_EN));
	
	for(i = 0; i < 16; i = i + 1) begin
		assign	RMW_DATA[i]	= RMW_MASK_BUFF[i] ? WDATA_BUFF[i] : RDATA_BUFF[i];
	end

	assign	DATA_VALID	= !(READ_EN_BUFF || WRITE_EN_BUFF);
	assign	RDATA		= RDATA_BUFF;

	always@(posedge CLK or negedge NRESET) begin
		if(!NRESET) begin
			MDC				<= 1'b0;
 			CNTR			<= 5'd0;
 			WRITE_EN_BUFF	<= 1'b0;
 			READ_EN_BUFF	<= 1'b0;
 			SMI_FRAME		<= 32'd0;
			RDATA_BUFF		<= 16'd0;
 			MDIO_OUT		<= 1'b0;
			OUT_EN			<= 1'b0;
			MDIO_IN_REG		<= 1'b0;
		end else begin
			MDIO_IN_REG		<=  MDIO_IN;
			if(DATA_VALID) begin
				READ_EN_BUFF	<= READ_EN;
				WRITE_EN_BUFF	<= WRITE_EN;
				if(READ_EN && WRITE_EN) begin
					RMW_MASK_BUFF	<= RMW_MASK;
					WDATA_BUFF		<= WDATA;
					PHY_ADDR_BUFF	<= PHY_ADDR;
					REG_ADDR_BUFF	<= REG_ADDR;
					SMI_FRAME		<= {4'b0110, PHY_ADDR, REG_ADDR, 18'd0};
				end else if(READ_EN) begin
					SMI_FRAME		<= {4'b0110, PHY_ADDR, REG_ADDR, 18'd0};
				end else if(WRITE_EN) begin
					SMI_FRAME		<= {4'b0101, PHY_ADDR, REG_ADDR, 2'b10, WDATA};
				end
			end

			if(TICK) begin
				MDC				<= !MDC;
				if(MDC) begin
					MDIO_OUT		<= SMI_FRAME[5'd31 - CNTR];
					if(READ_EN_BUFF) begin
						CNTR		<= CNTR + 5'd1;
						if(CNTR == 5'd31) begin
							READ_EN_BUFF	<= 1'b0;
							if(WRITE_EN_BUFF) begin
								SMI_FRAME		<= {4'b0101, PHY_ADDR_BUFF, REG_ADDR_BUFF, 2'b10, RMW_DATA};
							end
						end else if(CNTR >= 5'd15) begin
							OUT_EN						<= 1'b0;
							RDATA_BUFF[5'd31 - CNTR]	<= MDIO_IN;
						end else begin
							OUT_EN		<= 1'b1;
						end
					end else if(WRITE_EN_BUFF) begin
						OUT_EN		<= 1'b1;
						CNTR		<= CNTR + 5'd1;
						if(CNTR == 5'd31) begin
							WRITE_EN_BUFF	<= 1'b0;
						end
					end else begin
						OUT_EN		<= 1'b0;
					end
				end
			end
		end
	end
endmodule