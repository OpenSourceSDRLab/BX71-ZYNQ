#ifndef BX71_LIB_COMMON_H_
#define BX71_LIB_COMMON_H_


//System headers
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <math.h>
#include <stdarg.h>
#include <stdint.h>

//Xilinx Header files
#include "xil_types.h"
#include "xil_cache.h"
#include "sleep.h"
#include "xparameters.h"
#include "xil_exception.h"
#include "xscugic.h"
#include "xscutimer.h"


//BX71 Header files
#include "ISR.h"
#include "PS_GPIO.h"

#include "../BX71_Lib/PS_GPIO/PS_GPIO.h"
#include "../BX71_Lib/SCU/SCU_GIC.h"
#include "../BX71_Lib/SCU/SCU_TIMER.h"


//User headers



//User macros
#define	CPU_CLK_HZ	XPAR_PS7_CORTEXA9_0_CPU_CLK_FREQ_HZ	//CPU Clock frequency (unit Hz)
#define INPUT		1
#define OUTPUT		0
#define	REG8		8
#define	REG16		16

//MIOn GPIO number n
#define PS_LED      0       //MIO_LED is MIO0, GPIO number 0
#define PS_KEY      47      //MIO_KEY is MIO47, GPIO number 47
//EMIOn The GPIO number is 54+n: there are 54 MIO pins and EMIO numbering starts at 54
#define PL_LED  (54 + 0)    //EMIO_LED is EMIO0, GPIO number 54+0=54
#define PL_KEY  (54 + 1)    //EMIO_KEY is EMIO1, GPIO number 54+1=55
//User declarations

#endif /* BX71_LIB_COMMON_H_ */
