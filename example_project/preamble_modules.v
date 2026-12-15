module preamble_stripped(
	input			NRESET,

	input			SYS_CLK,
	input			IN_NEXT_BYTE, 
	input			IN_LAST_BYTE,
	input	[7:0]	IN_DATA,

	output			OUT_NEXT_BYTE, 
	output			OUT_LAST_BYTE,
	output	[7:0]	OUT_DATA);

	reg 			PREAMBLE;
	reg 			FRAME_VALID;
	reg 	[7:0]	DATA_REG;
	reg 			NEXT_BYTE_REG;
	reg 			LAST_BYTE_REG;

	assign	OUT_DATA		= DATA_REG;
	assign	OUT_NEXT_BYTE	= NEXT_BYTE_REG && FRAME_VALID;
	assign	OUT_LAST_BYTE	= LAST_BYTE_REG && FRAME_VALID;

	always@(posedge SYS_CLK or negedge NRESET) begin
		if(!NRESET) begin 
			PREAMBLE		<= 1'b0;
			FRAME_VALID		<= 1'b0;
			DATA_REG		<= 8'h0;
			NEXT_BYTE_REG	<= 1'b0;
			LAST_BYTE_REG	<= 1'b0;
		end else begin
			NEXT_BYTE_REG	<= IN_NEXT_BYTE;
			LAST_BYTE_REG	<= IN_LAST_BYTE;
			DATA_REG		<= IN_DATA;

			if(NEXT_BYTE_REG) begin
				FRAME_VALID	<= FRAME_VALID ? !LAST_BYTE_REG : DATA_REG == 8'hD5 && PREAMBLE;
				PREAMBLE	<= DATA_REG == 8'h55;
			end
		end
	end
endmodule

module preamble_appender(
	input			SYS_CLK,
	input			NRESET,

	input			EN,
	input			NEXT_BYTE,
	input			LAST_BYTE,
	output 	[7:0]	PRE_DATA,
	output			PRE_APPEND);

	reg		[3:0]	CNTR		= 4'd0;

	wire 	SFD;

	assign	PRE_APPEND		= CNTR < 4'd8;
	assign	SFD				= CNTR == 4'd7;
	assign	PRE_DATA		= SFD ? 8'hD5 : 8'h55;

	always@(posedge SYS_CLK or negedge NRESET) begin
		if(!NRESET) begin
			CNTR	<= 4'd0;
		end else begin
			if(NEXT_BYTE && EN) begin 
				if(PRE_APPEND) begin
					CNTR	<= CNTR + 4'd1;
				end else if(LAST_BYTE) begin 
					CNTR	<= 4'd0;
				end
			end
		end
	end
endmodule