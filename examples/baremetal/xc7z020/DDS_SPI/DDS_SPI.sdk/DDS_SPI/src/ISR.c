/**
  *****************************************************************************
  * 					Holds the user interrupt handlers so they are managed in one place
  *****************************************************************************
  *
  * @File   : ISR.c
  * @Version: V0.5
  * @Date   : 2022 / 06 / 01
  *
  *****************************************************************************
**/

#include "ISR.h"

uint8_t Channel,DAC_Wave,F_Word_cnt=1,P_Word_cnt=0;
uint32_t F_Word=0;
uint16_t P_Word=0;
volatile uint32_t Key_Int_Num = 0;//Key interrupt ID
/**
  *****************************************************
  * @brief	Private timer interrupt handler
  * @tag	This function handles the private timer interrupt; add user code inside
  *****************************************************
**/
void ScuTimer_IRQ_Handler(void *CallBackRef)
{
	static uint32_t m=0;
	static uint16_t addr=0;
	static uint8_t n=0;	//Timing flag
	/* ↓↓↓User processing↓↓↓ */
	if(Channel == 2){
	    //4096 data items
		m = m+F_Word ;
		addr = m>>20;
		if(!n){
			n = 1;
			//B channel data written to the buffer
			AXI_SPI_Sendshort(&AXI_SPI0, (*(Wave_Point+addr) | CHAB_CtrlWord));
		}
		else{
			n = 0;
			addr += P_Word;//Address + phase tuning word
			if(addr > 4095)//Check for address overflow
				addr -= 4096;//On overflow read from 0 again
			else{
				addr = addr;
			}
			//Write the phase-shifted data to channel A and update from the buffer B
			AXI_SPI_Sendshort(&AXI_SPI0, (*(Wave_Point+addr) | CHABC_CtrlWord));
		}
 }
	 //Direct single-channel write
	 else {
	    	m = m+F_Word;
	    	addr = m >> 20;
	    	AXI_SPI_Sendshort(&AXI_SPI0,(*(Wave_Point+addr) | DAC_CH_CtrlWord));
	 }

	/* ↑↑↑Finish processing↑↑↑ */
    XScuTimer_ClearInterruptStatus(&ScuTimer);
}

//Key interrupt handler: sets a flag value when the GPIO interrupt fires
void PS_GPIO_IRQ_Handler(void *CallBackRef, uint32_t Bank, uint32_t Status)
{
	uint32_t Int_State,Int_State1;

	Int_State = XGpioPs_IntrGetStatusPin(&GpioPs, KEY_S0);
	if(Int_State) {
		TTC_Tick_Start(&TTC0_1_Timer);//Start the timer, delay 10ms
		Key_Int_Num |= 1;
	}

	Int_State = XGpioPs_IntrGetStatusPin(&GpioPs, KEY_S1);
	if(Int_State) {
		TTC_Tick_Start(&TTC0_1_Timer);//Start the timer, delay 10ms
		Key_Int_Num |= 2;
	}

	Int_State = XGpioPs_IntrGetStatusPin(&GpioPs, KEY_S2);
	if(Int_State) {
		TTC_Tick_Start(&TTC0_1_Timer);//Start the timer, delay 10ms
		Key_Int_Num |= 4;
	}

	Int_State = XGpioPs_IntrGetStatusPin(&GpioPs, SW0);
	Int_State1 = XGpioPs_IntrGetStatusPin(&GpioPs, SW1);
	if(Int_State | Int_State1) {
		TTC_Tick_Start(&TTC0_1_Timer);//Start the timer, delay 10ms
		Key_Int_Num |= 8;
	}

	Int_State = XGpioPs_IntrGetStatusPin(&GpioPs, KEY_S3);
	if(Int_State) {
		TTC_Tick_Start(&TTC0_1_Timer);//Start the timer, delay 10ms
		Key_Int_Num |= 16;
	}

	Int_State = XGpioPs_IntrGetStatusPin(&GpioPs, KEY_S4);
	if(Int_State) {
		TTC_Tick_Start(&TTC0_1_Timer);//Start the timer, delay 10ms
		Key_Int_Num |= 32;
	}
}

//TTC0 Interrupt handler of timer 1
void TTC0_1_IRQ_Handler(void *CallBackRef)
{
    uint32_t StatusEvent;
    /* ↓↓↓User processing↓↓↓ */
    uint32_t Key_State,SW0_State,SW1_State;

    //Disable TTC0_1
    TTC_Tick_Stop(&TTC0_1_Timer);

    //Control channel switching
    if(Key_Int_Num & 1){
    	Key_State = XGpioPs_ReadPin(&GpioPs, KEY_S0);
		if((!Key_State)&& (Channel <= 1))
			Channel++;
		else if((!Key_State)&& (Channel > 1))
			Channel = 0;
		else
			Channel = Channel;
    }

    //S1 pressed again: frequency counter+1
    if(Key_Int_Num & 2){
		Key_State = XGpioPs_ReadPin(&GpioPs, KEY_S1);
		if((!Key_State)&&(F_Word_cnt <= 5)){
			F_Word_cnt++;
		}
		else{
			F_Word_cnt = F_Word_cnt;
		}
    }

    //S2 pressed again: frequency counter-1
    if(Key_Int_Num & 4){
    	Key_State = XGpioPs_ReadPin(&GpioPs, KEY_S2);
		if((!Key_State)&& (F_Word_cnt > 1)){
			F_Word_cnt--;
		}
		else{
			F_Word_cnt = F_Word_cnt;
		}
    }

    //Frequency tuning word
    if(F_Word_cnt == 1)
    	F_Word = 0x100000;//100Hz
    else if(F_Word_cnt == 2)
        F_Word = 0x200000;//200Hz
    else if(F_Word_cnt == 3)
        F_Word = 0x500000;//500Hz
    else if(F_Word_cnt == 4)
    	F_Word = 0xA00000;//1KHz
    else if(F_Word_cnt == 5)
        F_Word = 0xF00000;//1.5KHz
    else if(F_Word_cnt == 6)
        F_Word = 0x1400000;//2KHz

    //Select the waveform from the DIP switches SW1 and SW0
    if(Key_Int_Num & 8){
    	SW0_State = XGpioPs_ReadPin(&GpioPs, SW0);
		SW1_State = XGpioPs_ReadPin(&GpioPs, SW1);
		if((!SW1_State)&(!SW0_State)) //00
			DAC_Wave = 0;
		else if((!SW1_State)&(SW0_State))//01
			DAC_Wave = 1;
		else if((SW1_State)&(!SW0_State))//10
			DAC_Wave = 2;
		else
			DAC_Wave = DAC_Wave;
    }

    //S3 pressed again: phase counter+1
    if(Key_Int_Num & 16){
		Key_State = XGpioPs_ReadPin(&GpioPs, KEY_S3);
		if((!Key_State)&&(P_Word_cnt <= 7)){
			P_Word_cnt++;
		}
		else{
			P_Word_cnt = P_Word_cnt;
		}
    }

    //Pressed again: phase counter-1
    if(Key_Int_Num & 32){
    	Key_State = XGpioPs_ReadPin(&GpioPs, KEY_S4);
		if((!Key_State)&& (P_Word_cnt > 0)){
			P_Word_cnt--;
		}
		else{
			P_Word_cnt = P_Word_cnt;
		}
    }

    //Phase offset
    if(P_Word_cnt == 0)
    	P_Word = 0;
    else if(P_Word_cnt == 1)
    	P_Word = 341;// (30/360)*4096=341, 30°
    else if(P_Word_cnt == 2)
    	P_Word = 512;//45°
    else if(P_Word_cnt == 3)
    	P_Word = 1024;//90°
    else if(P_Word_cnt == 4)
    	P_Word = 1536;//135°
    else if(P_Word_cnt == 5)
    	P_Word = 2048;//180°
    else if(P_Word_cnt == 6)
    	P_Word = 2560;//225°
    else if(P_Word_cnt == 7)
    	P_Word = 3072;//270°
    else if(P_Word_cnt == 8)
    	P_Word = 3584;//315°

    /* ↑↑↑Finish processing↑↑↑ */
    StatusEvent = XTtcPs_GetInterruptStatus(&TTC0_1_Timer);
    XTtcPs_ClearInterruptStatus(&TTC0_1_Timer, StatusEvent);
}

