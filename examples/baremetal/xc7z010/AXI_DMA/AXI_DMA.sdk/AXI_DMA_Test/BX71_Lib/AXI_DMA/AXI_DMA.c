#include "../../BX71_Lib/AXI_DMA/AXI_DMA.h"

XAxiDma AxiDma0;


/*****************************************************************************
* @brief	Initialise AXI DMA
* @param	AxiDmaPtr	Pointer to the DMA instance
* @param	DeviceId	AXI DMA device ID
* @Usage	AXI_DMA_Init(&AxiDma0, XPAR_AXIDMA_0_DEVICE_ID);
******************************************************************************/
void AXI_DMA_Init(XAxiDma *AxiDma, uint32_t DeviceId)
{
	XAxiDma_Config *Config;
	Config = XAxiDma_LookupConfig(DeviceId);
	XAxiDma_CfgInitialize(AxiDma, Config);

	//Disable all interrupts
	XAxiDma_IntrDisable(AxiDma, XAXIDMA_IRQ_ALL_MASK, XAXIDMA_DMA_TO_DEVICE);
	XAxiDma_IntrDisable(AxiDma, XAXIDMA_IRQ_ALL_MASK, XAXIDMA_DEVICE_TO_DMA);
}

/*****************************************************************************
* @brief	Initialise the DMA Tx interrupt
* @param	AxiDmaPtr	Pointer to the DMA instance
* @param	TxIntrId	TX Channel interrupt ID
* @param	Handler		Tx Channel interrupt handler
* @Usage	AXI_DMA_TxInt_Init(&AxiDma, TX_INTR_ID, TxIntrHandler);
******************************************************************************/
void AXI_DMA_TxInt_Init(XAxiDma *AxiDma, uint16_t TxIntrId, Xil_InterruptHandler Handler)
{
	//Connect the interrupt service routine
	Set_ScuGic_Link(TxIntrId, 0xA0, Rising_Edge_Sensitive, Handler, (void *)AxiDma);

	//Enable the DMA Tx interrupt
	XAxiDma_IntrEnable(AxiDma, XAXIDMA_IRQ_ALL_MASK, XAXIDMA_DMA_TO_DEVICE);
}

/*****************************************************************************
* @brief	Initialise the DMA Rx interrupt
* @param	AxiDmaPtr	Pointer to the DMA instance
* @param	RxIntrId	Rx Channel interrupt ID
* @param	Handler		Rx Channel interrupt handler
* @Usage	AXI_DMA_RxInt_Init(&AxiDma, RX_INTR_ID, RxIntrHandler);
******************************************************************************/
void AXI_DMA_RxInt_Init(XAxiDma *AxiDma, uint16_t RxIntrId, Xil_InterruptHandler Handler)
{
	//Connect the interrupt service routine
	Set_ScuGic_Link(RxIntrId, 0xA0, Rising_Edge_Sensitive, Handler, (void *)AxiDma);

	//Enable the DMA Rx interrupt
	XAxiDma_IntrEnable(AxiDma, XAXIDMA_IRQ_ALL_MASK,XAXIDMA_DEVICE_TO_DMA);
}
