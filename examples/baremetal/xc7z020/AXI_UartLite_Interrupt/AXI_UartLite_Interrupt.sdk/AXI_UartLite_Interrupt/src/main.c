/**
  *****************************************************************************
  * 				Send and receive data using the PL AXI_UARTLite and its interrupt
  * 				Header 'S', trailer 'E', 8 payload bytes, 10 bytes in total
  *****************************************************************************
  *
  * @File   : main.c
  * @Version: V1.0
  * @Date   : 2022 / 06 / 07
  *
  *****************************************************************************
**/
#include "COMMON.h"

uint8_t Receive_Buffer[10];

int main(void)
{
	uint8_t Data[10];
	uint32_t Timeout;
	uint8_t i;

	//Enable the general interrupt controller
	ScuGic_Init();

	//Initialise AXI_UART
	AXI_UartLite_Init(&AXI_UART0, XPAR_AXI_UARTLITE_0_DEVICE_ID);

	//Initialise the AXI_UART interrupt
	AXI_UARTLite_Intr_Init(&AXI_UART0, XPAR_FABRIC_AXI_UARTLITE_0_INTERRUPT_INTR,
			AXI_UART0_Send_IRQ_Handler,AXI_UART0_Recv_IRQ_Handler);

	//UART Send
	AXI_UARTLite_SendString(&AXI_UART0,"00 01 02 03 04 05 06 07 08 09 10 "
			"11 12 13 14 15 16 17 18 19 20 21 22 23 24 25\n");

	//Wait for the previous transmission to finish
	while(!All_Send_Flag);
	All_Send_Flag = 0;

	AXI_UARTLite_SendString(&AXI_UART0,"UART send done!!!\n");

	//Wait for the previous transmission to finish
	while(!All_Send_Flag);
	All_Send_Flag = 0;

	while(1) {
		//UART Receive 10 characters
		AXI_UARTLite_RecvData(&AXI_UART0, Receive_Buffer, 10);

		//Wait for 10 bytes or a receive timeout
		Timeout = 10000;
		while((!All_Recv_Flag) && (Timeout)) {
			usleep(10);
			Timeout--;
		}

		if(All_Recv_Flag) {
			//Clear the receive complete flag
			All_Recv_Flag = 0;

			//Process the received data: header 'S', trailer 'E', 8 payload bytes
			if((Receive_Buffer[0] == 'S') && (Receive_Buffer[9] == 'E')) {
				for(i=0;i<8;i++) {
					Data[i] = Receive_Buffer[i+1];
				}

				//Echo the 8 payload bytes
				XUartLite_Send(&AXI_UART0,Data,8);

				//Newline
				AXI_UARTLite_SendString(&AXI_UART0,"\n");
			}
		}
	}

	return 0;
}
