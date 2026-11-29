/**
  *****************************************************************************
  * 	Keys S0 and S1 switch the 8 channels of the ADC128S; the measured voltage is shown on the 7-segment display
  *****************************************************************************
  *
  * @File   : main.c
  * @Version: V1.1
  * @Date   : 2021 / 11 / 04
  * @Tag	: One ADC128S sample needs 16 bytes exchanged and SPI sends 8 at a time, so each sample takes two transfers
  *****************************************************************************
**/

#include "stdio.h"
#include "sleep.h"

#include "../BX71_Lib/PS_GPIO/PS_GPIO.h"
#include "../BX71_Lib/PS_SPI/PS_SPI.h"

//Segment codes of the 7-segment display, in order 0,1,2,3,4,5,6,7,8,9,-,.
uint8_t Seg_Code[12] = {0xC0,0xF9,0xA4,0xB0,0x99,0x92,0x82,0xF8,0x80,0x90,0xBF,0x7F};

uint8_t Dig_Data[8][2] = {{0xC6,0x80},{0x89,0x40},{0xBF,0x20},{0xFF,0x10},
		{0x40,0x08},{0xC0,0x04},{0xC0,0x02},{0xC0,0x01}};//Initial value, 7-segment codes CH0 0.000
uint8_t ADC_Channel = 0;		//Set the ADC channel to INT0

int main()
{
	uint16_t i;
	uint8_t Set_Channel[2] = {0x00,0x00};	//Channel data to send 8*2=16bit
	uint8_t ADC_Raw_Data[2];				//Raw ADC data read 8*2=16bit
	uint32_t ADC_Acc_Val;					//ADC accumulator
	float ADC_Val;							//ADC Voltage

	ScuGic_Init();	//Initialise the general interrupt controller
	//Initialise SPI0 as master, active low, data valid on the second SCK edge after chip select
	PS_SPI_Init(&SPI0, XPAR_XSPIPS_0_DEVICE_ID, XSPIPS_CLK_PRESCALE_16, XSPIPS_MASTER_OPTION
				| XSPIPS_CLK_PHASE_1_OPTION
				| XSPIPS_CLK_ACTIVE_LOW_OPTION
				);
	//Initialise SPI1 as master
	PS_SPI_Init(&SPI1, XPAR_XSPIPS_1_DEVICE_ID, XSPIPS_CLK_PRESCALE_8, XSPIPS_MASTER_OPTION | XSPIPS_FORCE_SSELECT_OPTION);
	PS_GPIO_Init();	//Initialise the PS GPIO peripheral
	PS_GPIO_SetMode(54, INPUT, 0);	//Initialise GPIO54 as input
	PS_GPIO_SetMode(55, INPUT, 0);	//Initialise GPIO55 as input

	ScuTimer_Int_Init(2000);	//Initialise the timer with a 2000us period

	while (1) {
		ADC_Acc_Val = 0;	//ADC Clear the accumulator
		Set_Channel[0] = ADC_Channel << 3;	//Compute the setting from the channel

		//ADC Accumulate 1024 raw samples
		for (i = 0;i < 1024;i++) {
			PS_SPI_Transfer(&SPI0, 0, ADC_Raw_Data, Set_Channel, 2);	//Talk to the ADC128S over SPI, exchanging 2 bytes
			ADC_Acc_Val += ((ADC_Raw_Data[0] & 0x0F) << 8) + ADC_Raw_Data[1];	//ADC Accumulate
		}

		ADC_Val = ADC_Acc_Val / 1024 * 3.3 / 4095 ;	//Divide the sum by 1024 for the average, then convert to voltage with the formula

		Dig_Data[2][0] = Seg_Code[ADC_Channel];					//Channel value
		Dig_Data[4][0] = Seg_Code[(int)ADC_Val] & 0x7F;			//Voltage integer digit
		Dig_Data[5][0] = Seg_Code[(int)(ADC_Val * 10) % 10];		//Voltage tenths
		Dig_Data[6][0] = Seg_Code[(int)(ADC_Val * 100) % 10];	//Voltage hundredths
		Dig_Data[7][0] = Seg_Code[(int)(ADC_Val * 1000) % 10];	//Voltage thousandths

		usleep(500000);	//Update every 500ms
	}
}
