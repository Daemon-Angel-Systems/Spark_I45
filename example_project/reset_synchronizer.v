module reset_synchronizer (
	input	CLK,
	input	NRESET,
	output	SYNC_NRESET);

	reg	[1:0]	NRESET_REG;

	assign SYNC_NRESET = NRESET_REG[1];

	always @(posedge CLK or negedge NRESET) begin
		if(!NRESET) begin
			NRESET_REG	<= 2'b00;
		end else begin
			NRESET_REG	<= {NRESET_REG[0] & NRESET, NRESET};
		end
	end
endmodule