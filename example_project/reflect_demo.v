//A demonstration module that reflects the data sent in on every port back out the same port it was recieved on.
module reflect_demo(
	input			CLK_125MHZ,
	input			NRESET,

	input	[7:0]	RX_NEXT_BYTE,
	input	[7:0]	RX_LAST_BYTE,
	input	[63:0]	RX_DATA,
	input	[7:0]	RX_ACCEPT,
	input	[7:0]	RX_FLUSH,
	
	output	[7:0]	TX_EN,
	output	[63:0]	TX_DATA,
	input	[7:0]	TX_NEXT_BYTE,
	output	[7:0]	TX_LAST_BYTE);

	wire	[7:0]	IN_DATA		[7:0];
	wire 	[7:0]	BUF_EMPTY;
	wire	[7:0]	OUT_DATA	[7:0];

	genvar i;

	for(i = 0; i < 8; i = i + 1) begin
		assign	IN_DATA[i]				= RX_DATA[(8*i)+7:8*i];
		assign	TX_DATA[(8*i)+7:8*i]	= OUT_DATA[i];
		assign	TX_EN[i]				= !BUF_EMPTY[i];

		sync_fifo_no_delay #(.DEPTH(16), .DATA_WIDTH(9)) buffer (
			.CLK 				(CLK_125MHZ), 
			.NRESET				(NRESET),

			.WRITE_EN			(RX_NEXT_BYTE[i]),
			.DATA_IN			({RX_LAST_BYTE[i], IN_DATA[i]}),
			.FULL				(),

			.READ_EN			(TX_NEXT_BYTE[i]),
			.DATA_OUT			({TX_LAST_BYTE[i], OUT_DATA[i]}),
			.EMPTY				(BUF_EMPTY),

			.WRITE_PTR			(),
			.READ_PTR			());
	end
endmodule