# Spark_I45
Demonstration project files for the Spark I45 FPGA Networking board. 

## Getting development environment setup
Download [Lattice Diamond](https://www.latticesemi.com/en/Products/DesignSoftwareAndIP/FPGAandLDS/LatticeDiamond) and request a license.

## Download and configure example project
Once Lattice Diamond is downloaded, create a new project and add all the files from the example project folder. 

Then add the ECP5 primitive component file "ecp5u.v" located wherever Lattice was downloaded "\lscc\diamond\3.14\cae_library\synthesis\verilog" to the project. 

In the Select Device window select "ECP5U" under Family, "LFE5U-45F" under Device, "6" for Performance grade, and "CABGA256" under package type. Leave Operating conditions set as "Commercial."

Next select the preferred synthesis tool and finish your project creation.

Make sure spark_i45.lpf has been added to the "LPF Constraint Files" folder.

From the menu bar select "Project" then go to "Active Implementation" and click on "Set Top-Level Unit..." To the right of "Top-Level Unit" there is a white box that has a drop down menu if you click it. From that drop down select "top". In the same window next to the name "Verilog Directives" type in "SYNTHESIS" case-sensitive. This is a directive to the synthesizer to avoid code only used in simulation. Click "OK" 

In the "Process" sub-window check the boxes for "Map Trace," Place & Route Trace," and "PROM File." Right click on "Export Files" and select "Run": from the drop down menu. If everything is configured correctly there will be green check marks next to all the processes.

## Installing the bit file on to the board
Power on the Spark I45 by either plugging the provided 5V DC barrel jack, or alternatively a USB-C power cord, and observe the +2.5V Power Good LED illuminate. 

Plug the Lattice HW-USB-2A or other supported FTDI USB-JTAG programmer into your computer and plug the JTAG ribbon cable into the jack with reference designator J4.

Under the "Tool" menu in Lattice Diamond, select "Programmer." In the "Programmer: Getting Started" window, select "Create a new project from a JTAG scan" and click the "Detect Cable" button. Your programmer should automatically populate the drop down menus. Leave the rest of the settings and press "OK." If your ".bit" file did not auto populate under "File Name" in the "Programmer" window, find and open it.

In the Programmer window find the "Program" button which looks like this: <img width="27" height="25" alt="image" src="https://github.com/user-attachments/assets/f264a528-069d-41c6-b680-bfc0c2a15038" />, and click it to program the board.

The "Output" window will indicate "Operation: successful" if there were not errors.

## Developing your own projects
The example project handles the configuration of the Ethernet PHYs (VSC8541XMV-02) in "device_manager.v" and once a link partner has been established converts the received data from 1Gbps, 100Mpbs, or 10Mbps Ethernet to the system clock frequency. The received data is provided to "reflect_demo.v" in the form of NEXT_BYTE, LAST_BYTE, and DATA. "reflect_demo.v" then sends the data out of the same port it was received on. The data is converted back to the original link data rate. 

If your target project wants to support all three link speeds, copy the interface to "reflect_demo.v" and build your logic around its interface.
