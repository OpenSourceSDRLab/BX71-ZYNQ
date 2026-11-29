/**
  *****************************************************************************
  * 						AXI UARTLite library
  *****************************************************************************
  *
  * @File   : AXI_UARTLite.c
  * @Version: V1.4
  * @Date   : 2022 / 06 / 07
  *
  *****************************************************************************
**/


#include "../../BX71_Lib/AXI_UARTLite/AXI_UARTLite.h"

//AXI UARTLite Instance
XUartLite AXI_UART0;


/***********************************************************************************************************
 * @brief:	Initialise the AXI UARTLite device
 * @param:	UartInstPtr		UART Object
 * @param:	DeviceId		UART Device ID
 * Sample:	AXI_UartLite_Init(&AXI_UART0, XPAR_AXI_UARTLITE_0_DEVICE_ID);
***********************************************************************************************************/
void AXI_UartLite_Init(XUartLite *UartInstPtr, uint16_t DeviceId)
{
	XUartLite_Initialize(UartInstPtr, DeviceId );
}

/***********************************************************************************************************
 * @brief:	Initialise the AXI UARTLite interrupt (initialise AXI UARTLite first)
 * @param:	UartInstPtr		UART Object
 * @param:	UartIntrId		UART Interrupt ID
 * @param:	SendHandler		UART Transmit complete interrupt handler
 * @param:	RecvHandler		UART Receive complete interrupt handler
 * @return:	None
 * Sample:	//Initialise the AXI_UART interrupt and set its handlers
			AXI_UARTLite_Intr_Init(&AXI_UART0, XPAR_FABRIC_AXI_UARTLITE_0_INTERRUPT_INTR,
					AXI_UART0_Send_IRQ_Handler,AXI_UART0_Recv_IRQ_Handler);
***********************************************************************************************************/
void AXI_UARTLite_Intr_Init(XUartLite *UartInstPtr,uint16_t UartIntrId,
		XUartLite_Handler SendHandler,XUartLite_Handler RecvHandler)
{
	Set_ScuGic_Link(UartIntrId, 0xA8, Rising_Edge_Sensitive,
			(Xil_InterruptHandler)XUartLite_InterruptHandler, (void *)UartInstPtr);

	XUartLite_SetSendHandler(UartInstPtr, (XUartLite_Handler)SendHandler, UartInstPtr);
	XUartLite_SetRecvHandler(UartInstPtr, (XUartLite_Handler)RecvHandler, UartInstPtr);

	XUartLite_EnableInterrupt(UartInstPtr);
}

/***********************************************************************************************************
 * @brief:	Send data with AXI UARTLite, values 0~65535
 * @param:	UartInstPtr		UART Object
 * @param:	data			Data
 * @return:	None
 * Sample:	AXI_UARTLite_SendData(&UartPs,12345); //Send data 12345
***********************************************************************************************************/
void AXI_UARTLite_SendData(XUartLite *UartInstPtr,uint32_t data)
{
	uint8_t SendData[2];
	int data_H,data_L;
	data_H = data>>8;
	data_L = data&0x00ff;
	if(data_H == 0)//If the high bits are 0
	{
		SendData[0] = data;
		XUartLite_Send(UartInstPtr, SendData, 1);
	}
	else
	{
		SendData[0] = data_H;
		SendData[1] = data_L;
		XUartLite_Send(UartInstPtr, SendData, 2);
	}
}

/***********************************************************************************************************
 * @brief:	Send a string with AXI UARTLite
 * @param:	UartInstPtr		UART Object
 * @param:	str				String address
 * @return:	None
 * Sample:	AXI_UARTLite_SendString(&UartPs,"1234567"); //7 bytes sent
***********************************************************************************************************/
void AXI_UARTLite_SendString(XUartLite *UartInstPtr, char *str)
{
	XUartLite_Send(UartInstPtr, (uint8_t *)str, strlen(str));
}

/***********************************************************************************************************
 * @brief:	Receive data with AXI UARTLite
 * @param:	UartInstPtr		UART Object
 * @param:	Buffer			Receive buffer
 * @param:	Len				Receive length
 * @return:	None
 * Sample:	AXI_UARTLite_RecvData(&UartPs, RecvBuffer,2);Receive two bytes into RecvBuffer
***********************************************************************************************************/
void AXI_UARTLite_RecvData(XUartLite *UartInstPtr, uint8_t *Buffer,uint32_t Len)
{
	XUartLite_Recv(UartInstPtr, Buffer, Len);
}
