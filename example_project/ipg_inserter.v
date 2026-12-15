//Module that inserts the interpacket gap
module ipg_inserter(
	input			SYS_CLK,
	input			NRESET,

	input			NEXT_BYTE,
	input			LAST_BYTE,

	output			IPG);

	reg 	[3:0]	IPG_CNTR;
	reg 			IPG_REG;

	assign	IPG		= IPG_REG;

	always@(posedge SYS_CLK or negedge NRESET) begin
		if(!NRESET) begin
			IPG_CNTR	<= 4'd0;
			IPG_REG		<= 1'b0;
		end else begin
			if(NEXT_BYTE) begin
				IPG_REG		<= IPG_REG ? !(IPG_CNTR >= 4'd11) : LAST_BYTE;
				if(IPG_REG) begin
					IPG_CNTR	<= IPG_CNTR + 4'd1;
				end else if(!IPG) begin
					IPG_CNTR	<= 4'd0;
				end
			end
		end
	end
endmodule