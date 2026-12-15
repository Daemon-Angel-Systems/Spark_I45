//Take the data from the RGMII port and cross the clock domains, 
//also convert from single data rate data to double data rate data if required
module cdc_in_port(
	input			RX_NRESET,
	input			RX_CLK,
	input			RX_EN,
	input	[7:0]	RX_DATA,

	input			SYS_CLK,
	input			SYS_NRESET,

	input			DDR,
	
	output			EN,
	input			NEXT_BYTE,
	output			LAST_BYTE,
	output 	[7:0]	DATA);

	reg 			SDR_EN;
	reg 	[3:0]	SDR_DATA;
	reg		 		ALIGNED_EN;
	reg 	[7:0]	ALIGNED_DATA;

	reg				DDR_DEBUG;
	reg				RX_EN_DEBUG;
	reg		[7:0]	RX_DATA_DEBUG;

	reg	 			EN_REG;

	wire			X_BUF_EMPTY;
	
	assign		EN	= !X_BUF_EMPTY;

	async_fifo #(.DATA_WIDTH(9), .DEPTH(16)) x_domain_buf(
		.WRITE_NRESET			(RX_NRESET),
		.WRITE_CLK				(RX_CLK),
		.WRITE_EN				(ALIGNED_EN),
		.WRITE_DATA				({!RX_EN, ALIGNED_DATA}), //RX_EN will be low on last write because of the one clock delay
		.FULL					(),
		
		.READ_NRESET			(SYS_NRESET),
		.READ_CLK				(SYS_CLK),
		.READ_EN				(NEXT_BYTE),
		.READ_DATA				({LAST_BYTE, DATA}),
		.EMPTY					(X_BUF_EMPTY));

	always@(posedge RX_CLK or negedge RX_NRESET) begin
		if(!RX_NRESET) begin
			SDR_EN			<= 1'b0;
			SDR_DATA		<= 4'h0;
			ALIGNED_EN		<= 1'b0;
			RX_EN_DEBUG		<= 1'b0;  
			RX_DATA_DEBUG	<= 8'h00;
			DDR_DEBUG		<= 1'b0;
		end else begin
			RX_EN_DEBUG		<= RX_EN;  
			RX_DATA_DEBUG	<= RX_DATA;
			DDR_DEBUG		<= DDR;

			ALIGNED_EN		<= RX_EN && (DDR || SDR_EN);
			ALIGNED_DATA	<= {RX_DATA[7:4], DDR ? RX_DATA[3:0] : SDR_DATA};
			
			if(RX_EN && !SDR_EN) begin
				SDR_DATA	<= RX_DATA[3:0];
			end

			if(!RX_EN || DDR) begin
				SDR_EN	<= 1'b0;
			end else begin
				SDR_EN	<= !SDR_EN;
			end 
		end
	end

	always@(posedge SYS_CLK or negedge SYS_NRESET) begin
		if(!SYS_NRESET) begin
			EN_REG	<= 1'b0;
		end else begin
			EN_REG	<= !X_BUF_EMPTY;
		end
	end
endmodule