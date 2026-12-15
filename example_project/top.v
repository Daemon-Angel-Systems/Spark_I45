module top(
	input 			CLK_125MHZ,
	input			GSRN,
	output			SMI_MDC,
	inout			SMI_MDIO,
	input			SMI_MDINT,
	output			PHY_NRESET,
	inout	[7:0]	RGMII_RX_CLK,
	inout	[31:0]	RGMII_RX_DATA,
	inout	[7:0]	RGMII_RX_CTL,
	output	[7:0]	RGMII_TX_CLK,
	output	[31:0]	RGMII_TX_DATA,
	output	[7:0]	RGMII_TX_CTL,
	output	[16:0]	RAM_ADDR,
	inout	[7:0]	RAM_DATA,
	output			RAM_NWE
);
 
	device_manager device(
		.CLK_125MHZ		(CLK_125MHZ),
		.GLOBAL_NRESET	(GSRN),
		.SMI_MDC		(SMI_MDC),
		.SMI_MDIO		(SMI_MDIO),
		.SMI_MDINT		(SMI_MDINT),
		.PHY_NRESET		(PHY_NRESET),
		.RGMII_RX_CLK	(RGMII_RX_CLK),
		.RGMII_RX_DATA	(RGMII_RX_DATA),
		.RGMII_RX_CTL	(RGMII_RX_CTL),
		.RGMII_TX_CLK	(RGMII_TX_CLK),
		.RGMII_TX_DATA	(RGMII_TX_DATA),
		.RGMII_TX_CTL	(RGMII_TX_CTL),
		.RAM_ADDR		(RAM_ADDR),
		.RAM_DATA		(RAM_DATA),
		.RAM_NWE		(RAM_NWE));
endmodule
