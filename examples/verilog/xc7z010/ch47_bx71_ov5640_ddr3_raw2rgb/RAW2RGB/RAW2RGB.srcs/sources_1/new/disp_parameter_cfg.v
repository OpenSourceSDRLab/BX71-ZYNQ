/*============================================================================
*
*  LOGIC CORE:          Display driver hardware configuration header	
*  MODULE NAME:         disp_parameter_cfg()
*  Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
*  REVISION HISTORY:  
*
*    Revision 1.0  04/10/2019     Description: Initial Release.
*
*  FUNCTIONAL DESCRIPTION:
===========================================================================*/

/*
Choose the predefined parameters that match your application

MODE_RGB888 and MODE_RGB565: choose one to set 16-bit or 24-bit mode
Parameters of each supported display device are listed below
	4.3-inch screen: 16-bit RGB565 mode
	5-inch screen: 16-bit RGB565 mode
	GM7123 module uses 24-bit RGB888 mode,

Resolution_xxxx Predefined macros select the display resolution; common resolutions are listed below

4.3-inch TFT display: Resolution_480x272
5-inch TFT display: Resolution_800x480

VGA Common resolutions:
	Resolution_640x480
	Resolution_800x600
	Resolution_1024x768
	Resolution_1280x720
	Resolution_1920x1080
*/

`define HW_VGA 1

//Enable one of the two macros below for the mode in use and comment out the other
`define MODE_RGB888
//`define MODE_RGB565

//Of the 7 macros below enable the resolution in use and comment out the other 6

`ifdef HW_TFT43	//Use the 4.3-inch 480*272 display
	`define Resolution_480x272 1	//The clock is 9MHz
	
`elsif HW_TFT50	//Use the 5-inch 800*480 display
	`define Resolution_800x480 1	//The clock is 33MHz
	
`elsif HW_VGA		//For a VGA monitor the default is 640*480; other resolutions can be selected, but the camera capture/storage part is not adapted to them
	`define Resolution_640x480 1	//The clock is 25.175MHz
	//`define Resolution_800x480 1	//The clock is 33MHz
	//`define Resolution_800x600 1	//The clock is 40MHz
	//`define Resolution_1024x768 1	//The clock is 65MHz
	//`define Resolution_1280x720 1	//The clock is 74.25MHz
	//`define Resolution_1920x1080 1	//The clock is 148.5MHz
`endif

//Define the colour depths
`ifdef MODE_RGB888
	`define Red_Bits 8
	`define Green_Bits 8
	`define Blue_Bits 8
	
`elsif MODE_RGB565
	`define Red_Bits 5
	`define Green_Bits 6
	`define Blue_Bits 5
`endif

//Define the timing parameters of each resolution
`ifdef Resolution_480x272
	`define H_Total_Time  12'd525
	`define H_Right_Border  12'd0
	`define H_Front_Porch  12'd2
	`define H_Sync_Time  12'd41
	`define H_Back_Porch  12'd2
	`define H_Left_Border  12'd0

	`define V_Total_Time  12'd286
	`define V_Bottom_Border  12'd0
	`define V_Front_Porch  12'd2
	`define V_Sync_Time  12'd10
	`define V_Back_Porch  12'd2
	`define V_Top_Border  12'd0
	
`elsif Resolution_640x480
	`define H_Total_Time  12'd800
	`define H_Right_Border  12'd8
	`define H_Front_Porch  12'd8
	`define H_Sync_Time  12'd96
	`define H_Back_Porch  12'd40
	`define H_Left_Border  12'd8

	`define V_Total_Time  12'd525
	`define V_Bottom_Border  12'd8
	`define V_Front_Porch  12'd2
	`define V_Sync_Time  12'd2
	`define V_Back_Porch  12'd25
	`define V_Top_Border  12'd8

`elsif Resolution_800x480
	`define H_Total_Time 12'd1056
	`define H_Right_Border 12'd0
	`define H_Front_Porch 12'd40
	`define H_Sync_Time 12'd128
	`define H_Back_Porch 12'd88
	`define H_Left_Border 12'd0

	`define V_Total_Time 12'd525
	`define V_Bottom_Border 12'd8
	`define V_Front_Porch 12'd2
	`define V_Sync_Time 12'd2
	`define V_Back_Porch 12'd25
	`define V_Top_Border 12'd8

`elsif Resolution_800x600
	`define H_Total_Time 12'd1056
	`define H_Right_Border 12'd0
	`define H_Front_Porch 12'd40
	`define H_Sync_Time 12'd128
	`define H_Back_Porch 12'd88
	`define H_Left_Border 12'd0

	`define V_Total_Time 12'd628
	`define V_Bottom_Border 12'd0
	`define V_Front_Porch 12'd1
	`define V_Sync_Time 12'd4
	`define V_Back_Porch 12'd23
	`define V_Top_Border 12'd0

`elsif Resolution_1024x768
	`define H_Total_Time 12'd1344
	`define H_Right_Border 12'd0
	`define H_Front_Porch 12'd24
	`define H_Sync_Time 12'd136
	`define H_Back_Porch 12'd160
	`define H_Left_Border 12'd0

	`define V_Total_Time 12'd806
	`define V_Bottom_Border 12'd0
	`define V_Front_Porch 12'd3
	`define V_Sync_Time 12'd6
	`define V_Back_Porch 12'd29
	`define V_Top_Border 12'd0

`elsif Resolution_1280x720
	`define H_Total_Time 12'd1650
	`define H_Right_Border 12'd0
	`define H_Front_Porch 12'd110
	`define H_Sync_Time 12'd40
	`define H_Back_Porch 12'd220
	`define H_Left_Border 12'd0

	`define V_Total_Time 12'd750
	`define V_Bottom_Border 12'd0
	`define V_Front_Porch 12'd5
	`define V_Sync_Time 12'd5
	`define V_Back_Porch 12'd20
	`define V_Top_Border 12'd0
		
`elsif Resolution_1920x1080
	`define H_Total_Time 12'd2200
	`define H_Right_Border 12'd0
	`define H_Front_Porch 12'd88
	`define H_Sync_Time 12'd44
	`define H_Back_Porch 12'd148
	`define H_Left_Border 12'd0

	`define V_Total_Time 12'd1125
	`define V_Bottom_Border 12'd0
	`define V_Front_Porch 12'd4
	`define V_Sync_Time 12'd5
	`define V_Back_Porch 12'd36
	`define V_Top_Border 12'd0	
	
`endif

	

