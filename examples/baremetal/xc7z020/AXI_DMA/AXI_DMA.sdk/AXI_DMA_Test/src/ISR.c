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

//Interrupt handled flag
volatile int TxDone;
volatile int RxDone;
volatile int Error;

/*****************************************************************************
* @brief	DMA TX Interrupt handler.
*			Read the interrupt status from hardware and acknowledge it:
*			If any error occurs, reset the hardware.
*			If the transfer-complete interrupt fired, set TxDone to 1
*
* @param	Callback is a pointer to the TX channel of the DMA engine.
******************************************************************************/
void TxIntrHandler(void *Callback)
{
	uint32_t IrqStatus;
	int TimeOut;
	XAxiDma *AxiDmaInst = (XAxiDma *)Callback;

	//Read pending interrupts to get the bit mask of asserted ones
	IrqStatus = XAxiDma_IntrGetIrq(AxiDmaInst, XAXIDMA_DMA_TO_DEVICE);

	//Acknowledge the pending interrupt
	XAxiDma_IntrAckIrq(AxiDmaInst, IrqStatus, XAXIDMA_DMA_TO_DEVICE);

	//Return if no interrupt is asserted
	if (!(IrqStatus & XAXIDMA_IRQ_ALL_MASK))
	{
		return;
	}

	//On an interrupt error set the error flag, reset the hardware to recover, and return
	if ((IrqStatus & XAXIDMA_IRQ_ERROR_MASK))
	{
		Error = 1;//Set the error flag to 1

		//Reset the DMA channel
		XAxiDma_Reset(AxiDmaInst);

		//Load the timeout count of the reset loop counter
		TimeOut = RESET_TIMEOUT_COUNTER;

		//Wait for DMA reset to finish; the wait also ends on timeout (user-defined at the top)
		while (TimeOut)
		{
			if (XAxiDma_ResetIsDone(AxiDmaInst))//If reset has completed, break out of the while loop
			{
				break;
			}

			TimeOut --;//Decrement the timeout; the while loop also exits when it reaches 0
		}

		return;
	}

	//If the transfer-complete interrupt fired, set TxDone to 1
	if ((IrqStatus & XAXIDMA_IRQ_IOC_MASK))
	{
		TxDone = 1;//Set the transmit complete flag to 1
	}
}

/*****************************************************************************
* @brief	DMA RX Interrupt handler
* 			It reads the interrupt status from hardware and acknowledges it:
* 			If any error occurs, reset the hardware.
* 			Otherwise, if the transfer completed, set RxDone to 1.
*
* @param	Callback is a pointer to the RX channel of the DMA engine.
******************************************************************************/
void RxIntrHandler(void *Callback)
{
	uint32_t IrqStatus;
	int TimeOut;
	XAxiDma *AxiDmaInst = (XAxiDma *)Callback;

	//Read pending interrupts
	IrqStatus = XAxiDma_IntrGetIrq(AxiDmaInst, XAXIDMA_DEVICE_TO_DMA);

	//Acknowledge the pending interrupt
	XAxiDma_IntrAckIrq(AxiDmaInst, IrqStatus, XAXIDMA_DEVICE_TO_DMA);

	//Return if no interrupt is asserted
	if (!(IrqStatus & XAXIDMA_IRQ_ALL_MASK))
	{
		return;
	}

	/*
	 * On an interrupt error set the error flag to 1,
	 * reset the hardware to recover, and return
	 */
	if ((IrqStatus & XAXIDMA_IRQ_ERROR_MASK))
	{
		Error = 1;//Set the error flag to 1

		XAxiDma_Reset(AxiDmaInst);

		TimeOut = RESET_TIMEOUT_COUNTER;

		//Wait for DMA reset to finish; the wait also ends on timeout (user-defined at the top)
		while (TimeOut)
		{
			if(XAxiDma_ResetIsDone(AxiDmaInst))//If reset has completed, break out of the while loop
			{
				break;
			}

			TimeOut -= 1;//Decrement the timeout; the while loop also exits when it reaches 0
		}
		return;
	}

	//If the transfer completed, set RxDone to 1
	if ((IrqStatus & XAXIDMA_IRQ_IOC_MASK))
	{
		RxDone = 1;//Set the receive complete flag to 1
	}
}


/**
  *****************************************************
  * @brief	Private timer interrupt handler
  * @tag	This function handles the private timer interrupt; add user code inside
  *****************************************************
**/
void ScuTimer_IRQ_Handler(void *CallBackRef)
{
	/* ↓↓↓User processing↓↓↓ */


	/* ↑↑↑Finish processing↑↑↑ */
    XScuTimer_ClearInterruptStatus(&ScuTimer);
}
