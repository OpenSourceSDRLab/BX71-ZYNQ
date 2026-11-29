/**
  *****************************************************************************
  * 						AXI IIC Application library
  *****************************************************************************
  *
  * @File   : AXI_IIC.c
  * @Version: V1.4
  * @Date   : 2022 / 06 / 09
  *
  *****************************************************************************
**/


#include "../../BX71_Lib/AXI_IIC/AXI_IIC.h"

XIic AXI_IIC0;//Instantiate the IIC device

/*********************************************************************
**  @brief	Initialise the AXI IIC device
**  @param	InstPtr IIC Instantiate the device object
**  Sample usage:	AXI_IIC_Init(&AXI_IIC0,XPAR_IIC_0_DEVICE_ID);//Initialise AXI_IIC0
**  Note: the IIC frequency is configured in the AXI IIC IP core in the block design; the default is 100K
***********************************************************************/
void AXI_IIC_Init(XIic *InstPtr, uint16_t DeviceId)
{
	XIic_Config *ConfigPtr;	//Pointer to the configuration data
	//Initialise the IIC driver
	ConfigPtr = XIic_LookupConfig(DeviceId);
	XIic_CfgInitialize(InstPtr, ConfigPtr,ConfigPtr->BaseAddress);
}

/************************************************************************************************************
**  @brief	Write one byte to a register of an I2C device
**  @param	InstPtr IIC Instantiate the device object
**  @param	SlaveID	Slave address (7-bit address)
**  @param	RegBIT	Slave register width: REG8 (8 bit), REG16 (16 bit)
**  @param	reg		Slave register address (8 or 16 bit)
**  @param	Data	Data to write
**	Sample usage:	AXI_IIC_Write_Reg(&AXI_IIC0,0x12,REG8,0x34, 6);//Write data 6 to address 0x34, slave address 0x12
************************************************************************************************************/
void AXI_IIC_Write_Reg(XIic *InstPtr,uint8_t SlaveID,uint8_t RegBIT, uint16_t reg, uint8_t dat)
{
	uint8_t Byte = 0;
	uint8_t WR_Buffer[3];
	if(RegBIT== REG16)
	{
		WR_Buffer[0] = reg>>8;
		WR_Buffer[1] = reg&0x00FF;
		WR_Buffer[2] = dat;
	}
	else if(RegBIT== REG8)
	{
		WR_Buffer[0] = reg;
		WR_Buffer[1] = dat;
	}


	//Send data
	if(RegBIT== REG16)
	{
		do
		{
			Byte = XIic_Send(InstPtr->BaseAddress,SlaveID,WR_Buffer, 3,XIIC_STOP);
		}while(Byte < 3);
	}
	else if(RegBIT== REG8)
	{
		do
		{
			Byte = XIic_Send(InstPtr->BaseAddress,SlaveID,WR_Buffer, 2,XIIC_STOP);
		}while(Byte < 2);
	}
}
/************************************************************************************************************
**  @brief	Read a register of an I2C device
**  @param	InstPtr IIC Instantiate the device object
**  @param	SlaveID	Slave address (7-bit address)
**  @param	RegBIT	Slave register width: REG8 (8 bit), REG16 (16 bit)
**  @param	reg		Slave register address
**  @return			Data to read
**  Sample usage:	uint8_t value = AXI_IIC_Read_Reg(&AXI_IIC0,0x12,REG8,0x34);//Slave address 0x12, read slave register 0x34
************************************************************************************************************/
uint8_t AXI_IIC_Read_Reg(XIic *InstPtr,uint8_t SlaveID,uint8_t RegBIT,uint16_t reg)
{
	uint8_t Byte = 0;
	uint8_t RD_Buffer[1],WR_Buffer[2];

	if(RegBIT== REG16)
	{
		WR_Buffer[0] = reg>>8;
		WR_Buffer[1] = reg&0x00FF;
	}
	else if(RegBIT== REG8)
	{
		WR_Buffer[0] = reg;
	}

	//Send data
	if(RegBIT== REG16)
	{
		do
		{
			Byte = XIic_Send(InstPtr->BaseAddress,SlaveID,WR_Buffer, 2,XIIC_STOP);
		}while(Byte<2);
	}
	else if(RegBIT== REG8)
	{
		do
		{
			Byte = XIic_Send(InstPtr->BaseAddress,SlaveID,WR_Buffer, 1,XIIC_STOP);
		}while(Byte<1);
	}

	//Receive data
	do
	{
		Byte = XIic_Recv(InstPtr->BaseAddress, SlaveID,RD_Buffer, 1,XIIC_STOP);
	}while(Byte<1);

	return RD_Buffer[0];//Return the value read
}

/************************************************************************************************************
**  @brief	Write several bytes to consecutive registers of an I2C device
**  @param	InstPtr IIC Instantiate the device object
**  @param	SlaveID	Slave address (7-bit address)
**  @param	RegBIT	Slave register width: REG8 (8 bit), REG16 (16 bit)
**  @param	reg		Slave register address (8 or 16 bit)
**  @param	send_dat	Data to write
**  @param	send_len	Length of the data to write
**	Sample usage:	AXI_IIC_SeqWrite_Reg(&AXI_IIC0,0x12,REG8,0x34,send_dat,6);//Write the 6 bytes of send_dat to registers 0x34 to 0x39 of device 0x12
************************************************************************************************************/
void AXI_IIC_SeqWrite_Reg(XIic *InstPtr,uint8_t SlaveID,uint8_t RegBIT, uint16_t reg, uint8_t *send_dat, uint32_t send_len)
{
	uint32_t Byte = 0;
	uint8_t WR_Buffer[send_len+2];
	if(RegBIT == REG16)
	{
		WR_Buffer[0] = reg>>8;		//Take the high byte
		WR_Buffer[1] = reg&0x00FF;	//Take the low byte

		memcpy(WR_Buffer+2,send_dat,send_len);
	}
	else if(RegBIT == REG8)
	{
		WR_Buffer[0] = reg;

		memcpy(WR_Buffer+1,send_dat,send_len);
	}
	
	//Send data
	if(RegBIT== REG16)
	{
		do
		{
			Byte = XIic_Send(InstPtr->BaseAddress,SlaveID,WR_Buffer, send_len + 2,XIIC_STOP);
		}while(Byte < (send_len + 2));
	}
	else if(RegBIT== REG8)
	{
		do
		{
			Byte = XIic_Send(InstPtr->BaseAddress,SlaveID,WR_Buffer, send_len + 1,XIIC_STOP);
		}while(Byte < (send_len + 1));
	}
}
/************************************************************************************************************
**  @brief	Read several consecutive register bytes of an I2C device
**  @param	InstPtr IIC Instantiate the device object
**  @param	SlaveID	Slave address (7-bit address)
**  @param	RegBIT	Slave register width: REG8 (8 bit), REG16 (16 bit)
**  @param	reg		Slave register address (8 or 16 bit)
**  @param	recv_data	Store the data read in the array recv_data
**  @param	recv_len	Length of the data to read
**	Sample usage:	AXI_IIC_SeqRead_Reg(&AXI_IIC0,0x12,REG8,0x34,recv_data,6);//Read registers 0x34 to 0x39 of device 0x12 into send_dat, length 6
************************************************************************************************************/
void AXI_IIC_SeqRead_Reg(XIic *InstPtr,uint8_t SlaveID, uint8_t RegBIT, uint16_t reg,uint8_t *recv_data, uint32_t recv_len)
{
	uint32_t Byte = 0;
	uint8_t WR_Buffer[2];

	if(RegBIT== REG16)
	{
		WR_Buffer[0] = reg>>8;
		WR_Buffer[1] = reg&0x00FF;
	}
	else if(RegBIT== REG8)
	{
		WR_Buffer[0] = reg;
	}

	//Send data
	if(RegBIT== REG16)
	{
		do
		{
			Byte = XIic_Send(InstPtr->BaseAddress,SlaveID,WR_Buffer, 2,XIIC_STOP);
		}while(Byte<2);
	}
	else if(RegBIT== REG8)
	{
		do
		{
			Byte = XIic_Send(InstPtr->BaseAddress,SlaveID,WR_Buffer, 1,XIIC_STOP);
		}while(Byte<1);
	}

	//Receive data
	do
	{
		Byte = XIic_Recv(InstPtr->BaseAddress, SlaveID,recv_data, recv_len,XIIC_STOP);
	}while(Byte<recv_len);
}
