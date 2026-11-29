/**
  *****************************************************************************
  * 					Use the PS SPI peripheral to show numbers on the 8-digit 7-segment display 0~7
  *****************************************************************************
  *
  * @File   : main.c
  * @Version: V1.0
  * @Date   : 2022 / 06 / 08
  *
  *****************************************************************************
**/

//7-segment codes
// 0	 1	  2	   3	4	 5	  6	   7	8	 9	  A	   b	C    d	  E    F    -
//0xC0,0xF9,0xA4,0xB0,0x99,0x92,0x82,0xF8,0x80,0x90,0x8C,0xBF,0xC6,0xA1,0x86,0xFF,0xbf

//7-segment digit select (high on the left)
//  7	 6	  5	   4	3	 2	  1	   0
//0x80,0x40,0x20,0x10,0x08,0x04,0x02,0x01

#include "COMMON.h"

uint8_t WriteBuffer[8][2] = {
							{0xC0,0x01}, //{'0',7-segment digit 0}
							{0xf9,0x02}, //{'1',7-segment digit 1}
							{0xA4,0x04}, //{'2',7-segment digit 2}
							{0xB0,0x08}, //{'3',7-segment digit 3}
							{0x99,0x10}, //{'4',7-segment digit 4}
							{0x92,0x20}, //{'5',7-segment digit 5}
							{0x82,0x40}, //{'6',7-segment digit 6}
							{0xF8,0x80}, //{'7',7-segment digit 7}
							};

int main(void)
{
	//7-segment digit select
	uint8_t Sel_Num = 0;

	//Initialise the general interrupt controller
	ScuGic_Init();

	//Initialise SPI0 as master, divide by 64
	//CPOL=1,CPHA=1
	PS_SPI_Init(&SPI0, XPAR_XSPIPS_0_DEVICE_ID,
						XSPIPS_CLK_PRESCALE_64, XSPIPS_MASTER_OPTION | XSPIPS_CLK_ACTIVE_LOW_OPTION| XSPIPS_CLK_PHASE_1_OPTION | XSPIPS_FORCE_SSELECT_OPTION);
	//Initialise the private timer interrupt, interval 1ms
	ScuTimer_Int_Init(1000);

	while(1) {
		//The refresh interval is controlled by the private timer interrupt; the service routine is in ISR.c
		if(Refresh_Flag) {

			//Clear the 7-segment refresh flag
			Refresh_Flag = 0;

			//SPI Transfer: make digit Sel_Num show the number
			PS_SPI_Transfer(&SPI0, 0, NULL, WriteBuffer[Sel_Num], 2);

			//Digit select loop (0~7)
			if(Sel_Num >= 7)
				Sel_Num = 0;
			else
				Sel_Num++;
		}
	}

	return 0;
}
