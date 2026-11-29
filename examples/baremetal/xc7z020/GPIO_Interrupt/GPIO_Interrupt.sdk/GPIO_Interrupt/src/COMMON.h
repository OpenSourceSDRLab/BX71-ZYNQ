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
#include "AXI_GPIO.h"

#include "../BX71_Lib/AXI_GPIO/AXI_GPIO.h"
#include "../BX71_Lib/LOG/LOG.h"
#include "../BX71_Lib/PS_GPIO/PS_GPIO.h"
#include "../BX71_Lib/SCU/SCU_GIC.h"
#include "../BX71_Lib/SCU/SCU_TIMER.h"
#include "../BX71_Lib/TTC/TTC.h"

//User headers



//User macros
#define	CPU_CLK_HZ	XPAR_PS7_CORTEXA9_0_CPU_CLK_FREQ_HZ	//CPU Clock frequency (unit Hz)
#define INPUT		1
#define OUTPUT		0
#define	REG8		8
#define	REG16		16

#define KEY_S1  0       //AXI GPIO Port number
#define PS_KEY 47       //PS_KEY is MIO47, GPIO number 47

//User declarations

#endif /* BX71_LIB_COMMON_H_ */
