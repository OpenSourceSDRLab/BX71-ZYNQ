/**
  *****************************************************************************
  * 	Expansion board key S0 switches channel, S1 and S2 change frequency, switches SW0 and SW1 select the waveform; frequency, phase and channel are shown on the 7-segment display
  *****************************************************************************
  * @File   : main.c
  * @Version: V1.1
  * @Date   : 2021 / 11 / 04
  * @Tag	:
  *****************************************************************************
**/

#include "SinWavePoint_12bit.h"
#include "COMMON.h"

//Segment codes of the 7-segment display, in order 0,1,2,3,4,5,6,7,8,9,-,.
uint8_t Seg_Display[12] = {0xC0,0xF9,0xA4,0xB0,0x99,0x92,0x82,0xF8,0x80,0x90,0xBF,0x7F};

uint8_t Dig_Data[8] = {0xC0,0xBF,0xC0,0xBF,0xC0,0xBF,0xC0,0xC6};//Initial value, 7-segment code C0-0-0-0 (digits run right to left)

uint16_t DAC_CH_CtrlWord;

unsigned short SqurWavePoint[4096],TraWavePoint[4096],*Wave_Point;

int main()
{
	uint32_t ControlReg;
	uint16_t i;
	//Initialise the general interrupt controller
	ScuGic_Init();
	//Initialise AXI SPI0 as master, active low, data valid on the first SCK edge after chip select
	AXI_SPI_Init(&AXI_SPI0, XPAR_SPI_0_DEVICE_ID, XSP_CLK_ACTIVE_LOW_OPTION |XSP_MASTER_OPTION);

	//Select the AXI_SPI0 chip-select device, 32 bits; the position of the 1 selects the device
	XSpi_SetSlaveSelect(&AXI_SPI0, 1);
	XSpi_SetSlaveSelectReg(&AXI_SPI0,AXI_SPI0.SlaveSelectReg);

	/* Clear the AXI_SPI0 inhibit and start the transfer */
	ControlReg = XSpi_GetControlReg(&AXI_SPI0);
	ControlReg &= ~XSP_CR_TRANS_INHIBIT_MASK;
	XSpi_SetControlReg(&AXI_SPI0, ControlReg);



	PS_GPIO_Init();	//Initialise the PS GPIO peripheral
	PS_GPIO_SetMode(KEY_S0, INPUT, 0);	//Initialise GPIO54 as input, channel select key
	PS_GPIO_SetMode(KEY_S1, INPUT, 0);	//Initialise GPIO55 as input, frequency + key
	PS_GPIO_SetMode(KEY_S2, INPUT, 0);	//Initialise GPIO56 as input, frequency - key
	PS_GPIO_SetMode(KEY_S3, INPUT, 0);	//Initialise GPIO57 as input, phase + key
	PS_GPIO_SetMode(KEY_S4, INPUT, 0);	//Initialise GPIO58 as input, phase - key
	PS_GPIO_SetMode(SW0, INPUT, 0);	//Initialise GPIO57 as input, waveform DIP switch
	PS_GPIO_SetMode(SW1, INPUT, 0);	//Initialise GPIO58 as input, waveform DIP switch

	PS_GPIO_Int_Init();//Initialise the PS GPIO interrupt

	//Set the pin interrupt mode
	PS_GPIO_SetInt(KEY_S0, XGPIOPS_IRQ_TYPE_EDGE_FALLING);
	PS_GPIO_SetInt(KEY_S1, XGPIOPS_IRQ_TYPE_EDGE_FALLING);
	PS_GPIO_SetInt(KEY_S2, XGPIOPS_IRQ_TYPE_EDGE_FALLING);
	PS_GPIO_SetInt(KEY_S3, XGPIOPS_IRQ_TYPE_EDGE_FALLING);
	PS_GPIO_SetInt(KEY_S4, XGPIOPS_IRQ_TYPE_EDGE_FALLING);
	PS_GPIO_SetInt(SW0, XGPIOPS_IRQ_TYPE_EDGE_BOTH);
	PS_GPIO_SetInt(SW1, XGPIOPS_IRQ_TYPE_EDGE_BOTH);

	//Initialise TTC_1 with a 10ms interrupt for debounce delay
	TTC_Tick_Init(&TTC0_1_Timer, XPAR_XTTCPS_1_DEVICE_ID, XPS_TTC0_1_INT_ID, 10000, TTC0_1_IRQ_Handler);

	//Waveform data
	for(i=0;i<2048;i++)
		SqurWavePoint[i] = 0;
	for (i=2047;i<4096;i++)
		SqurWavePoint[i] = 4095;

	for (i=0;i<4096;i++)
		TraWavePoint[i] = i;

	ScuTimer_Int_Init(2.441);	//Initialise the timer, set to 2.441us
	DT8_Display_Ctr((0xFF));//7-segment display on/off

	while (1) {
		if(!DAC_Wave)
			Wave_Point = SinWavePoint;
		else if(DAC_Wave ==1)
			Wave_Point = SqurWavePoint;
		else if(DAC_Wave ==2)
			Wave_Point = TraWavePoint;

		if (!Channel)
			DAC_CH_CtrlWord = CHB_CtrlWord;
		else if (Channel == 1){
			DAC_CH_CtrlWord = CHA_CtrlWord;}

		//Values shown per digit, right to left
		Dig_Data[6] = Seg_Display[Channel];//Digit 6 shows the channel
		Dig_Data[4] = Seg_Display[DAC_Wave];//Digit 4 shows the waveform
		Dig_Data[2] = Seg_Display[P_Word_cnt];//Digit 2 shows the phase
		Dig_Data[0] = Seg_Display[F_Word_cnt];//Digit 0 shows the frequency

		//7-segment display
		for(i=0;i<8;i++)
			Set_DT8_Display_Val(i, Dig_Data[i]);
	}
}

