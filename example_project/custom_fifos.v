//Generic single clock synchronous FIFO with parameterized width and depth with no access delay
module sync_fifo_no_delay #(parameter DEPTH=8, DATA_WIDTH=8, PTR_LEN=$clog2(DEPTH)) (
	input 						CLK, 
	input 						NRESET,

	input 						WRITE_EN, 
	input 						READ_EN,
	input	[DATA_WIDTH-1:0]	DATA_IN,
	output	[DATA_WIDTH-1:0]	DATA_OUT,
	output						FULL, 
	output						EMPTY,

	output	[PTR_LEN:0]			WRITE_PTR,
	output	[PTR_LEN:0]			READ_PTR);

	reg		[DATA_WIDTH-1:0]	FIFO [DEPTH-1:0];
	reg		[PTR_LEN:0]			WRITE_PTR_REG;
	reg		[PTR_LEN:0]			READ_PTR_REG;
	reg		[PTR_LEN:0]			WRITE_PTR_PLUS1;
	reg		[PTR_LEN:0]			READ_PTR_PLUS1;

	reg 						FULL_REG;
	reg 						EMPTY_REG;

	wire	[PTR_LEN:0]			READ_PTR_NEXT;
	wire	[PTR_LEN:0]			WRITE_PTR_NEXT;

	wire 					GOING_TO_BE_FULL;
	wire 					GOING_TO_BE_EMPTY;

	integer i;

	localparam [PTR_LEN:0] 	ZERO	= 0;
	localparam [PTR_LEN:0] 	ONE		= 1;
	
	assign FULL						= FULL_REG;
	assign EMPTY					= EMPTY_REG;
	assign DATA_OUT					= FIFO[READ_PTR[PTR_LEN-1:0]];
	assign WRITE_PTR				= WRITE_PTR_REG;
	assign READ_PTR					= READ_PTR_REG;

	assign	GOING_TO_BE_FULL		= (WRITE_PTR_PLUS1 == {~READ_PTR[PTR_LEN], READ_PTR[PTR_LEN-1:0]}) && !READ_EN && WRITE_EN;
	assign	GOING_TO_BE_EMPTY		= (WRITE_PTR == READ_PTR_PLUS1) && READ_EN && !WRITE_EN;
	
	assign	READ_PTR_NEXT			= READ_EN && !EMPTY ? READ_PTR_PLUS1 : READ_PTR;
	assign	WRITE_PTR_NEXT			= WRITE_EN && !FULL ? WRITE_PTR_PLUS1 : WRITE_PTR;

	always@(posedge CLK or negedge NRESET) begin
		if(!NRESET) begin
			READ_PTR_REG	<= ZERO;
			WRITE_PTR_REG	<= ZERO;
			WRITE_PTR_PLUS1	<= ONE;
			READ_PTR_PLUS1	<= ONE;
			FULL_REG		<= 1'b0;
            EMPTY_REG		<= 1'b1;
			`ifndef SYNTHESIS
				for(i=0; i < DEPTH; i = i + 1) begin
					FIFO[i]							<= {DATA_WIDTH{1'b0}};
				end
			`endif
		end else begin
			READ_PTR_REG	<= READ_PTR_NEXT;
			READ_PTR_PLUS1	<= READ_PTR_NEXT + ONE;
			WRITE_PTR_REG	<= WRITE_PTR_NEXT;
			WRITE_PTR_PLUS1	<= WRITE_PTR_NEXT + ONE;

			FULL_REG		<= FULL_REG ? !READ_EN : GOING_TO_BE_FULL;
  			EMPTY_REG		<= EMPTY_REG ? !WRITE_EN : GOING_TO_BE_EMPTY;

			if(WRITE_EN && !FULL) begin
				FIFO[WRITE_PTR[PTR_LEN-1:0]]	<= DATA_IN;
			end
		end
	end
endmodule

module bin_to_gray #(parameter WIDTH=8) (
	input	[WIDTH-1:0]	BINARY,
	output	[WIDTH-1:0]	GRAY);	

	assign GRAY	= BINARY ^ (BINARY >> 1);
endmodule

module gray_to_bin #(parameter WIDTH=8) (
	input	[WIDTH-1:0]	GRAY,
	output	[WIDTH-1:0]	BINARY);	

	genvar i;

	for(i = 0; i < 8; i = i + 1) begin
		assign BINARY[i] = ^(GRAY >> i);
	end
endmodule

//Generic two clock FIFO with parameterized width and depth for cross domain clocking
//based on design found here: https://zipcpu.com/blog/2018/07/06/afifo.html
module async_fifo #(parameter DEPTH=8, DATA_WIDTH=8, PTR_LEN=$clog2(DEPTH)) (
	input 						WRITE_NRESET,
	input 						WRITE_CLK, 
	input 						WRITE_EN, 
	input	[DATA_WIDTH-1:0]	WRITE_DATA,

	input 						READ_NRESET,
	input 						READ_CLK, 
	input 						READ_EN,
	output	[DATA_WIDTH-1:0]	READ_DATA,
	
	output						FULL, 
	output						EMPTY);

	localparam [PTR_LEN:0] 	ZERO					= 0;
	localparam [PTR_LEN:0] 	ONE						= 1;

	reg [DATA_WIDTH-1:0]	FIFO 					[DEPTH-1:0];
	reg [PTR_LEN:0]			READ_PTR_BIN			= ZERO;
	reg	[PTR_LEN:0]			WRITE_PTR_BIN			= ZERO;
	reg [PTR_LEN:0]			READ_PTR_PLUS1_BIN		= ONE;
	reg	[PTR_LEN:0]			WRITE_PTR_PLUS1_BIN		= ONE;
	reg [PTR_LEN:0]			READ_PTR_GRAY_WR_SYNC	[2:0];
	reg	[PTR_LEN:0]			WRITE_PTR_GRAY_RD_SYNC	[2:0]; 
	reg 					FULL_REG				= ZERO;
	reg 					EMPTY_REG				= ONE;

	integer i;

	wire	[PTR_LEN:0]		READ_PTR_GRAY;
	wire	[PTR_LEN:0]		WRITE_PTR_GRAY;
	wire	[PTR_LEN:0]		READ_PTR_PLUS1_GRAY;
	wire	[PTR_LEN:0]		WRITE_PTR_PLUS1_GRAY;

	wire 					GOING_TO_BE_FULL;
	wire 					GOING_TO_BE_EMPTY;
	wire 					CURRENTLY_EMPTY;
	wire 					CURRENTLY_FULL;

	assign FULL					= FULL_REG;
	assign EMPTY				= EMPTY_REG;
	assign READ_DATA			= FIFO[READ_PTR_BIN[PTR_LEN-1:0]];

	assign	GOING_TO_BE_FULL		= WRITE_PTR_PLUS1_GRAY[PTR_LEN-2:0] == READ_PTR_GRAY_WR_SYNC[2][PTR_LEN-2:0] && WRITE_PTR_PLUS1_GRAY[PTR_LEN:PTR_LEN-1] == ~READ_PTR_GRAY_WR_SYNC[2][PTR_LEN:PTR_LEN-1] && WRITE_EN;
	assign	GOING_TO_BE_EMPTY		= (WRITE_PTR_GRAY_RD_SYNC[2] == READ_PTR_PLUS1_GRAY) && READ_EN;
	assign	CURRENTLY_EMPTY			= WRITE_PTR_GRAY_RD_SYNC[2] == READ_PTR_GRAY;
	assign	CURRENTLY_FULL			= WRITE_PTR_GRAY[PTR_LEN-2:0] == READ_PTR_GRAY_WR_SYNC[2][PTR_LEN-2:0] && WRITE_PTR_GRAY[PTR_LEN:PTR_LEN-1] == ~READ_PTR_GRAY_WR_SYNC[2][PTR_LEN:PTR_LEN-1];

	bin_to_gray #(.WIDTH(PTR_LEN+1)) write_converter(
		.BINARY(WRITE_PTR_BIN),
		.GRAY(WRITE_PTR_GRAY));

	bin_to_gray #(.WIDTH(PTR_LEN+1)) read_converter(
		.BINARY(READ_PTR_BIN),
		.GRAY(READ_PTR_GRAY));

	bin_to_gray #(.WIDTH(PTR_LEN+1)) write_plus1_converter(
		.BINARY(WRITE_PTR_PLUS1_BIN),
		.GRAY(WRITE_PTR_PLUS1_GRAY));

	bin_to_gray #(.WIDTH(PTR_LEN+1)) read_plus1_converter(
		.BINARY(READ_PTR_PLUS1_BIN),
		.GRAY(READ_PTR_PLUS1_GRAY));

	always@(posedge READ_CLK or negedge READ_NRESET) begin
		if(!READ_NRESET) begin
			READ_PTR_BIN				<= ZERO;
			READ_PTR_PLUS1_BIN			<= ONE;
			READ_PTR_GRAY_WR_SYNC[0]	<= ZERO;
			WRITE_PTR_GRAY_RD_SYNC[1]	<= ZERO;
			WRITE_PTR_GRAY_RD_SYNC[2]	<= ZERO;
			EMPTY_REG					<= 1'b1;
		end else begin
			READ_PTR_GRAY_WR_SYNC[0]	<= READ_PTR_GRAY;
			WRITE_PTR_GRAY_RD_SYNC[1]	<= WRITE_PTR_GRAY_RD_SYNC[0];
			WRITE_PTR_GRAY_RD_SYNC[2]	<= WRITE_PTR_GRAY_RD_SYNC[1];
			EMPTY_REG					<= EMPTY_REG ? CURRENTLY_EMPTY : GOING_TO_BE_EMPTY;
			if(READ_EN & !EMPTY) begin
				READ_PTR_BIN		<= READ_PTR_PLUS1_BIN;
				READ_PTR_PLUS1_BIN	<= READ_PTR_PLUS1_BIN + ONE;
			end
		end
	end

	always@(posedge WRITE_CLK or negedge WRITE_NRESET) begin
		if(!WRITE_NRESET) begin
			`ifndef SYNTHESIS   
				for(i=0; i < DEPTH; i = i + 1) begin
					FIFO[i]							<= ZERO;
				end
			`endif

			WRITE_PTR_BIN							<= ZERO;
			WRITE_PTR_PLUS1_BIN						<= ONE;
			WRITE_PTR_GRAY_RD_SYNC[0]				<= ZERO;
			READ_PTR_GRAY_WR_SYNC[1]				<= ZERO;
			READ_PTR_GRAY_WR_SYNC[2]				<= ZERO;
			FULL_REG								<= 1'b0;
		end else begin
			WRITE_PTR_GRAY_RD_SYNC[0]				<= WRITE_PTR_GRAY;
			READ_PTR_GRAY_WR_SYNC[1]				<= READ_PTR_GRAY_WR_SYNC[0];
			READ_PTR_GRAY_WR_SYNC[2]				<= READ_PTR_GRAY_WR_SYNC[1];
			FULL_REG								<= FULL_REG ? CURRENTLY_FULL : GOING_TO_BE_FULL;
			if(WRITE_EN && !FULL) begin
				FIFO[WRITE_PTR_BIN[PTR_LEN-1:0]]	<= WRITE_DATA;
				WRITE_PTR_BIN						<= WRITE_PTR_PLUS1_BIN;
				WRITE_PTR_PLUS1_BIN					<= WRITE_PTR_PLUS1_BIN + ONE;
			end
		end
	end
endmodule