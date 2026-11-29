#ifndef BX71_LIB_COMMON_H_
#define BX71_LIB_COMMON_H_


//System headers
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <math.h>


//Xilinx Header files
#include "xil_types.h"
#include "sleep.h"
#include "xparameters.h"
#include "xil_exception.h"
#include "xscugic.h"
#include "xscutimer.h"

//BX71 Header files
#include "ISR.h"
#include "AXI_SPI.h"
#include "send.h"
#include "Digital_Tube_8Bits.h"
#include "../BX71_Lib/AXI_SPI/AXI_SPI.h"
#include "../BX71_Lib/PS_GPIO/PS_GPIO.h"
#include "../BX71_Lib/SCU/SCU_GIC.h"
#include "../BX71_Lib/SCU/SCU_TIMER.h"
#include "../BX71_Lib/TTC/TTC.h"


//User macros
#define	CPU_CLK_HZ	XPAR_PS7_CORTEXA9_0_CPU_CLK_FREQ_HZ	//CPU Clock frequency (unit Hz)

#define	OUTPUT	0
#define INPUT	1

#define CHA_CtrlWord (0xC << 12)//1100 <<12
#define CHB_CtrlWord (0x4 << 12)// 0100 << 12
#define CHAB_CtrlWord (0x5 << 12)//0101 <<12
#define CHABC_CtrlWord (0xC << 12)//1100  <<12

//EMIOn The GPIO number is 54+n: there are 54 MIO pins and EMIO numbering starts at 54
#define KEY_S0 (54 + 0) //KEY_S0 is EMIO0, GPIO number 54+0=54
#define KEY_S1 (54 + 1) //KEY_S1 is EMIO1, GPIO number 54+1=55
#define KEY_S2 (54 + 2) //KEY_S2 is EMIO2, GPIO number 54+2=56
#define KEY_S3 (54 + 3) //KEY_S3 is EMIO3, GPIO number 54+3=57
#define KEY_S4 (54 + 4) //KEY_S4 is EMIO4, GPIO number 54+4=58
#define SW0 (54 + 5) //SW0 is EMIO3, GPIO number 54+5=59
#define SW1 (54 + 6) //SW1 is EMIO4, GPIO number 54+6=60

extern uint8_t Channel,DAC_Wave,F_Word_cnt,P_Word_cnt;

extern uint8_t Dig_Data[8];

extern uint16_t DAC_CH_CtrlWord,P_Word;
extern uint32_t F_Word;
extern unsigned short *Wave_Point;

//User declarations

#endif /* BX71_LIB_COMMON_H_ */
