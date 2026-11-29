/**
  *****************************************************************************
  * 					Read and write with the AXI IIC IP core EEEPROM
  *****************************************************************************
  *
  * @File    : main.c
  * @Version : V1.1
  * @Date    : 2022 / 06 / 13
  *
  *****************************************************************************
**/
#include "COMMON.h"

#define SEND_PACK_SIZE 32 //EEPROM At most one page can be written at a time (32byte)

int main(void)
{
	uint8_t Write_Data[SEND_PACK_SIZE];
	uint8_t Read_Data[SEND_PACK_SIZE];
	uint16_t i;
	uint16_t Error_Cnt=0;

	AXI_IIC_Init(&AXI_IIC0,XPAR_IIC_0_DEVICE_ID);	//Initialise device Iic, clock frequency 100kHz

	//Put values 0~31 into Write_Data
	for(i=0;i<SEND_PACK_SIZE;i++)
	{
		Write_Data[i]=i;
	}

	//Write 0~31 to addresses 0~31 of EEPROM page 1
	AXI_IIC_SeqWrite_Reg(&AXI_IIC0,0x50,REG16, 0x00,Write_Data,SEND_PACK_SIZE);

	usleep(100000);

	//Read addresses 0~31 of EEPROM page 1 into Read_Data
	AXI_IIC_SeqRead_Reg(&AXI_IIC0, 0x50,REG16, 0x00,Read_Data,SEND_PACK_SIZE);

	//Compare Write_Data with Read_Data
	for(i=0;i<SEND_PACK_SIZE;i++)
	{
		if(Write_Data[i] != Read_Data[i])
		{
			Error_Cnt++;//Count the wrong bytes
		}
	}

	printf("Error = %d !\n",Error_Cnt);//Print the number of errors; 0 means the test passed
	if(Error_Cnt == 0)
		printf("Write EEPROM successful !!!\n");
	else
		printf("Write EEPROM failed !!!\n");

	return 0;
}

