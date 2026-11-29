/**
  *****************************************************************************
  * 					Send and receive data using the PS UART interrupt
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
	uint8_t i;

	//Enable the general interrupt controller
	ScuGic_Init();

	//UART Initialise
	PS_UART_Init(&UartPs1,XPAR_PS7_UART_1_DEVICE_ID, XUARTPS_OPER_MODE_NORMAL, 115200);

	//UART Interrupt initialisation with timeout enabled
	PS_UART_Intr_Init(&UartPs1, PS_UART1_IRQ_ID, 8, (void *)PS_UART1_IRQ_Handler);

	//UART Send
	PS_Uart_SendString(&UartPs1,"00 01 02 03 04 05 06 07 08 09 10 "
			"11 12 13 14 15 16 17 18 19 20 21 22 23 24 25\n");

	//Wait for the previous transmission to finish
	while(!Send_All_Flag);
	Send_All_Flag = 0;

	PS_Uart_SendString(&UartPs1,"UART send done!!!\n");


	while(1) {
		//UART Receive 10 characters
		PS_Uart_RecvData(&UartPs1, Receive_Buffer, 10);

		//Wait for 10 bytes or a receive timeout
		while(!(Recv_All_Flag || TimeOut_Flag));


		//Process the data when reception completes
		if(Recv_All_Flag) {
			//Clear the receive complete flag
			Recv_All_Flag = 0;

			//Process the received data: header 'S', trailer 'E', 8 payload bytes
			if((Receive_Buffer[0] == 'S') && (Receive_Buffer[9] == 'E')) {
				for(i=0;i<8;i++) {
					Data[i] = Receive_Buffer[i+1];
				}

				//Echo the 8 payload bytes
				XUartPs_Send(&UartPs1,Data,8);

				//Newline
				PS_Uart_SendString(&UartPs1,"\n");
			}
		}

		//Restart reception on timeout
		if(TimeOut_Flag) {
			//Clear the receive timeout flag
			TimeOut_Flag = 0;
		}
	}

	return 0;
}
