/*****************************************************************************
*	Procedure:
*	1. Initialise AXI DMA
*	2. Set up the Tx and Rx interrupts
*	3. Submit the transfers
*	4. Wait for the transfers to finish
*	5. Check the transfer status and verify the data
*	6. Print the test result
******************************************************************************/

#include "COMMON.h"

#define TRANS_LENGTH    255	//Transmit length, maximum here 2^16-1=65535
#define RX_INTR_ID		XPAR_FABRIC_AXIDMA_0_S2MM_INTROUT_VEC_ID	//RX interrupt number
#define TX_INTR_ID		XPAR_FABRIC_AXIDMA_0_MM2S_INTROUT_VEC_ID	//TX interrupt number
#define TX_BUFFER_BASE	0x1200000				//TX Buffer base address
#define RX_BUFFER_BASE	0x1400000				//RX Buffer base address

int main(void)
{
	int Index;					//Count variable
	uint16_t Error_Cnt = 0;		//Error count
	uint16_t *TxBufferPtr;		//Transmit data pointer
	uint16_t *RxBufferPtr;		//Receive data pointer

	//Point TxBufferPtr to TX_BUFFER_BASE
	TxBufferPtr = (uint16_t *)TX_BUFFER_BASE;
	//Point RxBufferPtr to RX_BUFFER_BASE
	RxBufferPtr = (uint16_t *)RX_BUFFER_BASE;

	//Initialise the general interrupt controller
	ScuGic_Init();

	//Initialise AXI DMA
	AXI_DMA_Init(&AxiDma0, XPAR_AXIDMA_0_DEVICE_ID);

	//Set up the interrupt service routine
	AXI_DMA_TxInt_Init(&AxiDma0, TX_INTR_ID, TxIntrHandler);
	AXI_DMA_RxInt_Init(&AxiDma0, RX_INTR_ID, RxIntrHandler);

	//Clear the interrupt flags before starting the transfer test
	TxDone = 0;
	RxDone = 0;
	Error = 0;

	//Initialise TxBufferPtr with 0~255
	for(Index = 0; Index < TRANS_LENGTH; Index ++) {
		TxBufferPtr[Index] = Index;
	}

	//Flush before the DMA transfer Buffer
	Xil_DCacheFlushRange((UINTPTR)TxBufferPtr, TRANS_LENGTH*2);


	//Start the data transfer
	XAxiDma_SimpleTransfer(&AxiDma0,(UINTPTR) TxBufferPtr,
			TRANS_LENGTH*2, XAXIDMA_DMA_TO_DEVICE);

	XAxiDma_SimpleTransfer(&AxiDma0,(UINTPTR) RxBufferPtr,
			TRANS_LENGTH*2, XAXIDMA_DEVICE_TO_DMA);

	//Wait until TX done, RX done or a transfer error; otherwise keep waiting
	while (!TxDone && !RxDone && !Error) {
		/* Wait */
	}

	//Print a failure message if an error occurred
	if (Error) {
		printf("DMA Transfer Failed!\n");
	} else {
		//Test finished, check the data
		for(Index = 0; Index < TRANS_LENGTH; Index++)
		{
			if(RxBufferPtr[Index] != (Index)) {
				Error_Cnt++;
			}
		}
		if(Error_Cnt > 0)
			printf("Test Failed!\n");
		else
			printf("Test Successfully!\n");
	}

	return 0;
}
