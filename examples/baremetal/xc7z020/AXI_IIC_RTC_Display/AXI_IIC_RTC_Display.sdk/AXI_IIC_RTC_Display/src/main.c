/**
  *****************************************************************************
  * RTC using the PS IIC peripheral; time and date on the 7-segment display, DIP switch selects the mode
  *****************************************************************************
  *
  * @File   : main.c
  * @Version: V1.1
  * @Date   : 2022 / 06 / 09
  *
  *****************************************************************************
**/

#include "COMMON.h"

//Segment select codes of the 7-segment display, in order 0,1,2,3,4,5,6,7,8,9,-,.
uint8_t Seg_Code[12] = {0xC0,0xF9,0xA4,0xB0,0x99,0x92,0x82,0xF8,0x80,0x90,0xBF,0x7F};

//Array for the 7-segment display
uint8_t TubeBuffer[8][2] = {{0,0x01}, 	//7-segment digit 0
							{0,0x02}, 	//7-segment digit 1
							{0,0x04}, 	//7-segment digit 2
							{0,0x08}, 	//7-segment digit 3
							{0,0x10}, 	//7-segment digit 4
							{0,0x20}, 	//7-segment digit 5
							{0,0x40}, 	//7-segment digit 6
							{0,0x80}};	//7-segment digit 7

RTC_TypeDef Time;	//Time data

int main(void)
{
	uint8_t Sel_Num = 0;	//7-segment digit select
	uint8_t Mode;			//Display mode

	//Initialise the general interrupt controller
	ScuGic_Init();

	//Initialise IIC0
	AXI_IIC_Init(&AXI_IIC0,XPAR_IIC_0_DEVICE_ID);

	//Initialise SPI0
	AXI_SPI_Init(&AXI_SPI0, XPAR_SPI_0_DEVICE_ID, XSP_MASTER_OPTION);

	//Initialise the PS GPIO
	PS_GPIO_Init();

	//Initialise RTC
	RTC_Init();

	//Set the time to 23:59:55
	Set_Clock(23,59,55);

	//Set the date to Friday 31 December 2021
	Set_Date(2021,12,31,5);

	//Set GPIO54 as input
	PS_GPIO_SetMode(54, INPUT, 0);

	//Initialise the private timer interrupt, interval 1ms
	ScuTimer_Int_Init(1000);

	while(1)
	{
		//RTC The read/refresh interval is controlled by the private timer interrupt; the service routine is in ISR.c
		if(RTC_Refresh_Flag || (DISPLAY_MODE != Mode)) {
			//Clear the RTC refresh flag
			RTC_Refresh_Flag = 0;
			//Get the time
			RTC_Get_Time();
			//Mode detection
			Mode = DISPLAY_MODE;

			if (Mode) {
				//Show the current time on the display. Format XX-XX-XX
				Time_Seg_Code(&Time,TubeBuffer[0]);
			} else {
				//Show the current date on the display. Format 20XX.XX.XX.
				Date_Seg_Code(&Time,TubeBuffer[0]);
			}
		}

		//The refresh interval is controlled by the private timer interrupt; the service routine is in ISR.c
		if(Tube_Refresh_Flag) {
			//Clear the 7-segment refresh flag
			Tube_Refresh_Flag = 0;

			//SPI Transfer: make digit Sel_Num show the number
			AXI_SPI_Transfer(&AXI_SPI0, 0, NULL, TubeBuffer[Sel_Num], 2);

			//Digit select loop (0~7)
			if(Sel_Num >= 7)
				Sel_Num = 0;
			else
				Sel_Num++;
		}
	}

	return 0;
}
