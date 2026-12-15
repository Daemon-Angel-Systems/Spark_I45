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
	assign	OUT_LAST_BYTE	= IN_LAST_BYTE;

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
			LAST_BYTE_REG	<= IN_LAST_BYTE;
			CRC_REG			<= CRC;
			if(LAST_BYTE_REG) begin
				CNTR	<= 3'd0;
				for(i = 0; i < 4; i = i + 1) begin
					LAST_4_BYTES[i]	<= 8'd0;
				end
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

//Appends the Ethernet FCS to a frame.
//
//Interface (unchanged):
//  IN_*  : upstream is first-word-fall-through. IN_EN says the head byte is valid,
//          IN_LAST_BYTE marks the last byte of a frame (only meaningful with IN_EN),
//          IN_NEXT_BYTE pops the head byte. A pop while IN_EN is low must be ignored.
//  OUT_* : OUT_EN says OUT_DATA is valid, OUT_NEXT_BYTE takes it (only counted with OUT_EN).
//
//Structure: a two-entry elastic buffer (E0 is the output entry, E1 the skid entry).
//IN_NEXT_BYTE only depends on registers, so there is no combinational path from
//OUT_NEXT_BYTE to IN_NEXT_BYTE, and a full byte per clock still flows.
//After the last byte of a frame is popped nothing more is popped until the FCS has been sent.

//Written by Anthropic's Claude Code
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

	reg 	[7:0]	E0_DATA, E1_DATA;
	reg 			E0_LAST, E1_LAST;
	reg 			E0_VLD,  E1_VLD;		//E1_VLD implies E0_VLD

	reg 			HOLD;					//last byte popped: stop popping until the FCS has been sent
	reg 			LAST_POP_D;				//the last byte was popped in the previous cycle
	reg 			SEND_CRC;
	reg 	[1:0]	CRC_CNTR;
	reg 	[7:0]	CRC_REG		[3:0];

	wire	[31:0]	CRC;

	integer i;

	assign	IN_NEXT_BYTE	= !E1_VLD && !HOLD;
	wire			POP				= IN_NEXT_BYTE && IN_EN;

	assign	OUT_EN			= E0_VLD || SEND_CRC;
	assign	OUT_DATA		= SEND_CRC ? CRC_REG[CRC_CNTR] : E0_DATA;
	assign	OUT_LAST_BYTE	= SEND_CRC && CRC_CNTR == 2'd3;

	wire			TAKE			= OUT_NEXT_BYTE && OUT_EN;
	wire			TAKE_DATA		= TAKE && !SEND_CRC;

	//crc32 ignores a write that coincides with LAST_BYTE and resets on it, so LAST_BYTE is given
	//one cycle after the last write, which is also the one cycle in which CRC is final
	crc32 crc_calc(
		.SYS_CLK			(CLK),
		.NRESET				(NRESET),
		.WRITE_EN			(POP),
		.DATA_IN			(IN_DATA),
		.LAST_BYTE			(LAST_POP_D),
		.CRC_OUT			(CRC));

	always@(posedge CLK or negedge NRESET) begin
		if(!NRESET) begin
			E0_DATA			<= 8'd0;
			E1_DATA			<= 8'd0;
			E0_LAST			<= 1'b0;
			E1_LAST			<= 1'b0;
			E0_VLD			<= 1'b0;
			E1_VLD			<= 1'b0;
			HOLD			<= 1'b0;
			LAST_POP_D		<= 1'b0;
			SEND_CRC		<= 1'b0;
			CRC_CNTR		<= 2'd0;
			for(i = 0; i < 4; i = i + 1) begin
				CRC_REG[i]	<= 8'd0;
			end
		end else begin
			LAST_POP_D		<= POP && IN_LAST_BYTE;
			if(POP && IN_LAST_BYTE) begin
				HOLD		<= 1'b1;
			end

			//two-entry buffer
			if(E1_VLD) begin								//full: nothing is popped
				if(TAKE_DATA) begin
					E0_DATA	<= E1_DATA;
					E0_LAST	<= E1_LAST;
					E1_VLD	<= 1'b0;
				end
			end else if(E0_VLD) begin
				if(TAKE_DATA) begin
					if(POP) begin
						E0_DATA	<= IN_DATA;
						E0_LAST	<= IN_LAST_BYTE;
					end else begin
						E0_VLD	<= 1'b0;
					end
				end else if(POP) begin
					E1_DATA	<= IN_DATA;
					E1_LAST	<= IN_LAST_BYTE;
					E1_VLD	<= 1'b1;
				end
			end else if(POP) begin
				E0_DATA		<= IN_DATA;
				E0_LAST		<= IN_LAST_BYTE;
				E0_VLD		<= 1'b1;
			end

			//CRC is final in the cycle after the last write, and only then
			if(LAST_POP_D) begin
				CRC_REG[3]	<= CRC[31:24]; 
				CRC_REG[2]	<= CRC[23:16]; 
				CRC_REG[1]	<= CRC[15:8];
				CRC_REG[0]	<= CRC[7:0];
			end

			//the last data byte has been taken: send the FCS, least significant byte first
			if(TAKE_DATA && E0_LAST) begin
				SEND_CRC	<= 1'b1;
				CRC_CNTR	<= 2'd0;
			end else if(TAKE && SEND_CRC) begin
				CRC_CNTR	<= CRC_CNTR + 2'd1;
				if(OUT_LAST_BYTE) begin
					SEND_CRC	<= 1'b0;
					HOLD		<= 1'b0;
				end
			end
		end
	end
endmodule