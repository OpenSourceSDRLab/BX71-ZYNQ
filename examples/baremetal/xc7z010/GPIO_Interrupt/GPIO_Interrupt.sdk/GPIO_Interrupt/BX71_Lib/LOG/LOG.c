/**
  *****************************************************************************
  * 				Store log messages and print them when the CPU is idle
  *****************************************************************************
  *
  * @File   : LOG.c
  * @Version: V1.0
  * @Date   : 2021 / 12 / 23
  * @Tag	: LOG Printing uses PS UART1 and the TTC0 counter 2
  *****************************************************************************
**/
#include "../../BX71_Lib/LOG/LOG.h"


char log_text[4096] = {};
char *p_log;
uint32_t log_cnt = 0;
XUartPs Debug_UART;

void Debug_LOG_IRQ_Handler(void *CallBackRef)
{
	/* ↓↓↓User processing↓↓↓ */

	LOGP();//LOG Print

	/* ↑↑↑Finish processing↑↑↑ */

	//Clear the interrupt flag (cleared automatically by reading)
	XTtcPs_GetInterruptStatus(&TTC0_2_Timer);
}

//PS UART interrupt service routine
void Debug_UART_IRQ_Handler(void *CallBackRef)
{
	uint32_t IsrStatus;

	IsrStatus = XUartPs_ReadReg(Debug_UART.Config.BaseAddress,XUARTPS_ISR_OFFSET);

	//TX FIFO When going from not empty to empty
	if(IsrStatus & XUARTPS_IXR_TXEMPTY) {
		if (Debug_UART.SendBuffer.RemainingBytes == 0) {
			//All sent; disable the TX FIFO interrupt
			XUartPs_WriteReg(Debug_UART.Config.BaseAddress,XUARTPS_IDR_OFFSET,XUARTPS_IXR_TXEMPTY);

		} else {
			Debug_UART_SendBuffer(&Debug_UART);
		}
	}

	/* Clear the interrupt status*/
	XUartPs_WriteReg(Debug_UART.Config.BaseAddress, XUARTPS_ISR_OFFSET,IsrStatus);
}




/**
  *****************************************************
  * @brief	Debug Initialise the UART and the log timer interrupt
  * @usage	Log_Debug_Init();	//Initialise the Debug configuration
  * @tag	Debug Printing uses PS UART1 and TTC0
  * 		Before use, enable PS UART1 and TTC0
  *****************************************************
**/
void Log_Debug_Init()
{
	if(LOG_DEBUG) {

		//Debug UART initialisation
		Debug_UART_Init();

		//Set TTC0_0 as tick timer; once started it checks the log every 10ms
		TTC_Tick_Init(&TTC0_2_Timer, XPAR_XTTCPS_2_DEVICE_ID,
				XPS_TTC0_2_INT_ID, 10000, Debug_LOG_IRQ_Handler);
		TTC_Tick_Start(&TTC0_2_Timer);//Start the timer
	}

}

void LOGP()
{
	if(log_cnt && LOG_DEBUG)
	{
		//Stop the FIFO interrupt to avoid interference
		XUartPs_WriteReg(Debug_UART.Config.BaseAddress, XUARTPS_IDR_OFFSET,
				XUARTPS_IXR_TXEMPTY);

		//Assign the transfer parameters
		Debug_UART.SendBuffer.RequestedBytes = log_cnt;
		Debug_UART.SendBuffer.RemainingBytes = log_cnt;
		Debug_UART.SendBuffer.NextBytePtr = (uint8_t*)log_text;

		Debug_UART_SendBuffer(&Debug_UART);

		log_cnt = 0;
	}
}

void Debug_UART_Init()
{
	XUartPs_Config *Config;
	//Look up the configuration table and initialise the UART
	Config = XUartPs_LookupConfig(DEBUG_UART_DEV_ID);
	XUartPs_CfgInitialize(&Debug_UART, Config, Config->BaseAddress);
	XUartPs_SetBaudRate(&Debug_UART, DEBUG_UART_BAUDRATE);
    //Connect to the interrupt controller
    Set_ScuGic_Link(DEBUG_UART_INT_ID, 0xA0, HIGH_Level_Sensitive,
    		Debug_UART_IRQ_Handler, (void *)&Debug_UART);

}

void Debug_UART_SendBuffer(XUartPs *InstPtr)
{
	uint32_t Send_Cnt = 0;

	while ((!XUartPs_IsTransmitFull(InstPtr->Config.BaseAddress)) &&
		   (InstPtr->SendBuffer.RemainingBytes > Send_Cnt)) {

		/* Put the data into FIFO */
		XUartPs_WriteReg(InstPtr->Config.BaseAddress,XUARTPS_FIFO_OFFSET,
				((uint32_t)InstPtr->SendBuffer.NextBytePtr[Send_Cnt]));

		Send_Cnt++;
	}

	InstPtr->SendBuffer.NextBytePtr += Send_Cnt;
	InstPtr->SendBuffer.RemainingBytes -= Send_Cnt;

	//Enable the TX FIFO empty interrupt
	XUartPs_WriteReg(InstPtr->Config.BaseAddress,
			XUARTPS_IER_OFFSET,(uint32_t)XUARTPS_IXR_TXEMPTY);
}
