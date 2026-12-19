//An implemention of CRC-32 used for Ethernet that takes in 8 bits of data per clock
//the ploynomial used is 0x04C11DB7
//Watched this video "www.youtube.com/watch?v=sNkERQlK8j8&t=1597s" to understand hardware implemention of CRC
//Used this wikipedia page to find the polynomial "en.wikipedia.org/wiki/Cyclic_redundancy_check"
//More detailed explanation https://www.zlib.net/crc_v3.txt
module crc32 (
	input 			SYS_CLK, 
	input 			NRESET,
	input 			WRITE_EN, 
	input	[7:0]	DATA_IN,
	input			LAST_BYTE,
	output	[31:0]	CRC_OUT);

	reg		[31:0]	CRC;

	wire	[7:0]	RECYCLE;
	wire 	[31:0]	CRC_XOR_REV;
	wire 	[7:0]	DATA_IN_REV;
	
	//The RECYCLE assignment must be split in two parts because the upper 2 bits 
	//of the calculation are fed back to the register because of the most significant 
	//term of the generator polynomial is less than 8 bits from the end
	assign RECYCLE	= {CRC[31:26] ^ DATA_IN_REV[7:2], CRC[25:24] ^ DATA_IN_REV[1:0] ^ RECYCLE[7:6]};
	assign CRC_OUT	= CRC_XOR_REV;

	generate 
		genvar i;
		for(i=0; i<32; i = i + 1) begin
			assign CRC_XOR_REV[i]	= !CRC[31-i];
		end
		for(i=0; i<8; i = i + 1) begin
			assign DATA_IN_REV[i]	= DATA_IN[7-i];
		end
	endgenerate

	always@(posedge SYS_CLK or negedge NRESET) begin
		if(!NRESET) begin
			CRC	<= 32'hFFFFFFFF;
		end else begin
			if(LAST_BYTE) begin
				CRC	<= 32'hFFFFFFFF;
			end else if(WRITE_EN) begin
				CRC[0]	<=																	RECYCLE[0];	
				CRC[1]	<=													RECYCLE[0] ^	RECYCLE[1];	
				CRC[2]	<=									RECYCLE[0] ^	RECYCLE[1] ^	RECYCLE[2];	
				CRC[3]	<=									RECYCLE[1] ^	RECYCLE[2] ^	RECYCLE[3];	
				CRC[4]	<=					RECYCLE[0] ^	RECYCLE[2] ^	RECYCLE[3] ^	RECYCLE[4];	
				CRC[5]	<=	RECYCLE[0] ^	RECYCLE[1] ^	RECYCLE[3] ^	RECYCLE[4] ^	RECYCLE[5];	
				CRC[6]	<=	RECYCLE[1] ^	RECYCLE[2] ^	RECYCLE[4] ^	RECYCLE[5] ^	RECYCLE[6];	
				CRC[7]	<=	RECYCLE[2] ^	RECYCLE[3] ^	RECYCLE[5] ^	RECYCLE[6] ^	RECYCLE[7] ^	RECYCLE[0];	

				CRC[8]	<=	RECYCLE[3] ^	RECYCLE[4] ^	RECYCLE[6] ^	RECYCLE[7] ^	RECYCLE[0] ^	RECYCLE[1] ^	CRC[0];
				CRC[9]	<=	RECYCLE[4] ^	RECYCLE[5] ^	RECYCLE[7] ^					RECYCLE[1] ^	RECYCLE[2] ^	CRC[1];
				CRC[10]	<=	RECYCLE[5] ^	RECYCLE[6] ^					RECYCLE[0] ^	RECYCLE[2] ^	RECYCLE[3] ^	CRC[2];
				CRC[11]	<=	RECYCLE[6] ^	RECYCLE[7] ^	RECYCLE[0] ^	RECYCLE[1] ^	RECYCLE[3] ^	RECYCLE[4] ^	CRC[3];
				CRC[12]	<=	RECYCLE[7] ^	RECYCLE[0] ^	RECYCLE[1] ^	RECYCLE[2] ^	RECYCLE[4] ^	RECYCLE[5] ^	CRC[4];
				CRC[13]	<=					RECYCLE[1] ^	RECYCLE[2] ^	RECYCLE[3] ^	RECYCLE[5] ^	RECYCLE[6] ^	CRC[5];
				CRC[14]	<=					RECYCLE[2] ^	RECYCLE[3] ^	RECYCLE[4] ^	RECYCLE[6] ^	RECYCLE[7] ^	CRC[6];
				CRC[15]	<=					RECYCLE[3] ^	RECYCLE[4] ^	RECYCLE[5] ^	RECYCLE[7] ^					CRC[7];

				CRC[16]	<=	RECYCLE[0] ^	RECYCLE[4] ^	RECYCLE[5] ^	RECYCLE[6] ^									CRC[8];
				CRC[17]	<=	RECYCLE[1] ^	RECYCLE[5] ^	RECYCLE[6] ^	RECYCLE[7] ^									CRC[9];
				CRC[18]	<=	RECYCLE[2] ^	RECYCLE[6] ^	RECYCLE[7] ^													CRC[10];
				CRC[19]	<=	RECYCLE[3] ^	RECYCLE[7] ^																	CRC[11];
				CRC[20]	<=	RECYCLE[4] ^																					CRC[12];
				CRC[21]	<=	RECYCLE[5] ^																					CRC[13];
				CRC[22]	<=	RECYCLE[6] ^					RECYCLE[0] ^													CRC[14];
				CRC[23]	<=	RECYCLE[7] ^	RECYCLE[0] ^	RECYCLE[1] ^													CRC[15];

				CRC[24]	<=					RECYCLE[1] ^	RECYCLE[2] ^													CRC[16];
				CRC[25]	<=					RECYCLE[2] ^	RECYCLE[3] ^													CRC[17];
				CRC[26]	<=	RECYCLE[0] ^	RECYCLE[3] ^	RECYCLE[4] ^													CRC[18];
				CRC[27]	<=	RECYCLE[1] ^	RECYCLE[4] ^	RECYCLE[5] ^													CRC[19];
				CRC[28]	<=	RECYCLE[2] ^	RECYCLE[5] ^	RECYCLE[6] ^													CRC[20];
				CRC[29]	<=	RECYCLE[3] ^	RECYCLE[6] ^	RECYCLE[7] ^													CRC[21];
				CRC[30]	<=	RECYCLE[4] ^	RECYCLE[7] ^																	CRC[22];
				CRC[31]	<=	RECYCLE[5] ^																					CRC[23];
			end
		end
	end
endmodule

//CRC32 checker
module crc_checker(
	input			CLK,
	input			NRESET,
	input	[7:0]	IN_DATA,
	input			IN_NEXT_BYTE,
	input			IN_LAST_BYTE,

	output	[7:0]	OUT_DATA,     
	output          OUT_NEXT_BYTE,
	output		    OUT_LAST_BYTE,

	output			CRC_GOOD,
	output			CRC_BAD);

	reg		[7:0]	LAST_4_BYTES	[3:0];
	reg 			LAST_BYTE_REG;
	reg 	[2:0]	CNTR;
	reg 	[31:0]	CRC_REG;

	wire	[31:0]	CRC;
	wire 			CRC_EQ_LAST4;
	wire 			EN;

	integer i;

	assign	EN				= CNTR == 3'd4;
	assign	CRC_EQ_LAST4	= {LAST_4_BYTES[0], LAST_4_BYTES[1], LAST_4_BYTES[2], LAST_4_BYTES[3]} == CRC;
	assign	CRC_GOOD		= CRC_EQ_LAST4 && LAST_BYTE_REG;
	assign	CRC_BAD			= !CRC_EQ_LAST4 && LAST_BYTE_REG;

	assign	OUT_DATA		= LAST_4_BYTES[3];
	assign	OUT_NEXT_BYTE	= IN_NEXT_BYTE && EN;
	assign	OUT_LAST_BYTE	= IN_LAST_BYTE && OUT_NEXT_BYTE;

	crc32 crc_calc(
		.SYS_CLK			(CLK),
		.NRESET				(NRESET),
		.WRITE_EN			(OUT_NEXT_BYTE),
		.DATA_IN			(OUT_DATA),
		.LAST_BYTE			(LAST_BYTE_REG),
		.CRC_OUT			(CRC));

	always@(posedge CLK or negedge NRESET) begin
		if(!NRESET) begin
			CNTR	<= 3'd0;
			for(i = 0; i < 4; i = i + 1) begin
				LAST_4_BYTES[i]	<= 8'd0;
			end
			LAST_BYTE_REG	<= 1'b0;
		end else begin 
			LAST_BYTE_REG	<= OUT_LAST_BYTE;
			CRC_REG			<= CRC;
			if(LAST_BYTE_REG) begin
				CNTR	<= 3'd0;
			end else if(IN_NEXT_BYTE) begin
				if(!EN) begin
					CNTR	<= CNTR	+ 3'd1;
				end
				LAST_4_BYTES[0]	<= IN_DATA;
				for(i = 1; i < 4; i = i + 1) begin
					LAST_4_BYTES[i]	<= LAST_4_BYTES[i-1];
				end
			end
		end
	end
endmodule

module crc_appender(
	input			CLK,
	input			NRESET,

	output			IN_NEXT_BYTE,
	input			IN_EN,
	input			IN_LAST_BYTE,
	input	[7:0]	IN_DATA,
	
	input			OUT_NEXT_BYTE,
	output			OUT_EN,
	output			OUT_LAST_BYTE,
	output	[7:0]	OUT_DATA);

	reg		[7:0]	DATA		[1:0];
	reg		[1:0]	EN;
	reg		[1:0]	LAST_BYTE;
	reg		[7:0]	CRC_REG		[3:0];
	reg		[1:0]	CRC_CNTR;
	reg				SEND_CRC;
	reg 			CAPTURE;

	wire 			LOAD;
	wire			NEXT_BYTE;
	wire	[31:0]	CRC;

	integer i;

	assign	LOAD			= IN_EN && !CAPTURE;
	assign	NEXT_BYTE		= !SEND_CRC && (!EN[1] || OUT_NEXT_BYTE);
	assign	IN_NEXT_BYTE	= NEXT_BYTE && LOAD;
	assign	OUT_DATA		= SEND_CRC ? CRC_REG[CRC_CNTR] : DATA[1];
	assign	OUT_EN			= EN[1] || SEND_CRC;
	assign	OUT_LAST_BYTE	= SEND_CRC && CRC_CNTR == 2'd3;
	
	crc32 crc_calc(
		.SYS_CLK			(CLK),
		.NRESET				(NRESET),
		.WRITE_EN			(IN_NEXT_BYTE),
		.DATA_IN			(IN_DATA),
		.LAST_BYTE			(CAPTURE),
		.CRC_OUT			(CRC));

	always@(posedge CLK or negedge NRESET) begin
		if(!NRESET) begin
			DATA[0]			<= 8'h00;
			DATA[1]			<= 8'h00;
			EN				<= 2'h0;
			LAST_BYTE		<= 2'h0;
			for(i = 0; i < 4; i = i + 1) begin
				CRC_REG[i]	<= 8'd0;
			end
			CRC_CNTR		<= 2'd0;
			SEND_CRC		<= 1'b0;
			CAPTURE			<= 1'b0;
		end else begin 
			if(NEXT_BYTE) begin
				EN			<= {EN[0], LOAD};
				DATA[0]		<= IN_DATA;
				DATA[1]		<= DATA[0];
				LAST_BYTE	<= {LAST_BYTE[0], IN_LAST_BYTE && LOAD};
			end
			
			CAPTURE		<= IN_NEXT_BYTE && IN_LAST_BYTE;

			if(CAPTURE) begin
				CRC_REG[3]	<= CRC[31:24]; 
				CRC_REG[2]	<= CRC[23:16]; 
				CRC_REG[1]	<= CRC[15:8];
				CRC_REG[0]	<= CRC[7:0];
			end

			if(OUT_NEXT_BYTE) begin
				if(SEND_CRC) begin
					CRC_CNTR	<= CRC_CNTR + 2'd1;
				end

				SEND_CRC	<= SEND_CRC ? CRC_CNTR != 2'd3 : EN[1] && LAST_BYTE[1];
			end
		end
	end
endmodule
