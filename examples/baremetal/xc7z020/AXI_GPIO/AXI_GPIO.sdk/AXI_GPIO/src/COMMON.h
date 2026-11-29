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
#include "AXI_GPIO.h"

#include "../BX71_Lib/AXI_GPIO/AXI_GPIO.h"
#include "../BX71_Lib/SCU/SCU_GIC.h"
#include "../BX71_Lib/SCU/SCU_TIMER.h"

//User headers



//User macros
#define	CPU_CLK_HZ	XPAR_PS7_CORTEXA9_0_CPU_CLK_FREQ_HZ	//CPU Clock frequency (unit Hz)
#define INPUT		1
#define OUTPUT		0
#define	REG8		8
#define	REG16		16

#define GPIO_0_ID XPAR_AXI_GPIO_0_DEVICE_ID
//User declarations

#endif /* BX71_LIB_COMMON_H_ */
