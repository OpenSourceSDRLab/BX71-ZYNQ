/**
  *****************************************************************************
  * 						PS Partial IIC library
  *****************************************************************************
  *
  * @File   : PS_IIC.c
  * @Version: V1.4
  * @Date   : 2022 / 06 / 09
  *
  *****************************************************************************
**/


#include "PS_IIC.h"
#include "COMMON.h"

XIicPs IIC0;/**IIC Instantiate the device**/


/************************************************************************************************************
**  @brief	Initialise the IIC device
**  @param	InstPtr IIC Instantiate the device object
**  @param	DeviceId	Device ID
**  @param	FsclHz		IIC Clock frequency
**	Sample:	PS_IIC_Init(&IIC0,XPAR_XIICPS_0_DEVICE_ID,100000);	//Initialise device IIC0, clock frequency 100kHz
************************************************************************************************************/
void PS_IIC_Init(XIicPs *InstPtr,uint16_t DeviceId,uint32_t FsclHz)
{
	XIicPs_Config *Config;

	//Initialise IIC
	Config = XIicPs_LookupConfig(DeviceId);
	XIicPs_CfgInitialize(InstPtr, Config, Config->BaseAddress);

	//Set the IIC serial clock rate.
	XIicPs_SetSClk(InstPtr, FsclHz);
}

/************************************************************************************************************
**  @brief	Write one byte to a register of an I2C device
**  @param	SlaveID	Slave address (7-bit address)
**  @param	RegBIT	Slave register width: REG8 (8 bit), REG16 (16 bit)
**  @param	reg		Slave register address
**  @param	Data	Data to write
**	Sample:	PS_IIC_Write_Reg(&IIC0,0x12,REG8, 0x34,6);	//Write data 6 to address 0x34 of IIC0, slave address 0x12
************************************************************************************************************/
void PS_IIC_Write_Reg(XIicPs *InstPtr,uint8_t SlaveID, uint8_t RegBIT, uint16_t reg, uint8_t dat)
{
	uint8_t WR_Buffer[3];
	if(RegBIT == REG8)
	{
		WR_Buffer[0] = reg;
		WR_Buffer[1] = dat;

		//Transfer data
		XIicPs_MasterSendPolled(InstPtr, WR_Buffer,2, SlaveID);
	}
	else if(RegBIT == REG16)
	{
		WR_Buffer[0] = reg>>8;		//Take the high byte
		WR_Buffer[1] = reg&0x00FF;	//Take the low byte
		WR_Buffer[2] = dat;

		//Transfer data
		XIicPs_MasterSendPolled(InstPtr, WR_Buffer,3, SlaveID);
	}

	//Wait for the data transfer to finish
	while (XIicPs_BusIsBusy(InstPtr));
}

/************************************************************************************************************
**  @brief	Read a register of an I2C device
**  @param	InstPtr	IIC Instantiate the object
**  @param	SlaveID	Slave address (7-bit address)
**  @param	RegBIT	Slave register width: REG8 (8 bit), REG16 (16 bit)
**  @param	reg		Slave register address
**  @return			Data to read
**  Sample:	uint8_t value = PS_IIC_Read_Reg(&IIC0, 0x12,REG8, 0x34);//Slave address 0x12, read slave register 0x34
************************************************************************************************************/
uint8_t PS_IIC_Read_Reg(XIicPs *InstPtr,uint8_t SlaveID, uint8_t RegBIT, uint16_t reg)
{
	uint8_t RD_Buffer[1],WR_Buffer[2];

	if(RegBIT == REG8)
	{
		WR_Buffer[0] = reg;

		//Send data
		XIicPs_MasterSendPolled(InstPtr, WR_Buffer,1, SlaveID);
	}
	else if(RegBIT == REG16)
	{
		WR_Buffer[0] = reg>>8;		//Take the high byte
		WR_Buffer[1] = reg&0x00FF;	//Take the low byte
		//Send data
		XIicPs_MasterSendPolled(InstPtr, WR_Buffer,2, SlaveID);
	}
	//Wait for the data transfer to finish
	while (XIicPs_BusIsBusy(InstPtr));

	XIicPs_MasterRecvPolled(InstPtr, RD_Buffer,1, SlaveID);

	//Wait until all data has been received
	while (XIicPs_BusIsBusy(InstPtr));

	return RD_Buffer[0];
}

/************************************************************************************************************
**  @brief	Write several bytes to consecutive registers of an I2C device
**  @param	InstPtr	IIC Instantiate the object
**  @param	SlaveID	Slave address (7-bit address)
**  @param	RegBIT	Slave register width: REG8 (8 bit), REG16 (16 bit)
**  @param	reg		Slave register address
**  @param	send_dat	Data to write
**  @param	send_len	Length of the data to write
**	Sample:	PS_IIC_SeqWrite_Reg(&IIC0,0x12,REG8, 0x34,senddata,8);
			//Write senddata[0]~senddata[7] to address 0x34 of IIC0, slave address 0x12
************************************************************************************************************/
void PS_IIC_SeqWrite_Reg(XIicPs *InstPtr,uint8_t SlaveID, uint8_t RegBIT,
		uint16_t reg, uint8_t *send_dat, uint32_t send_len)
{
	uint8_t WR_Buffer[send_len+2];

	if(RegBIT == REG8)
	{
		WR_Buffer[0] = reg;
		memcpy(WR_Buffer+1,send_dat,send_len);

		//Transfer data
		XIicPs_MasterSendPolled(InstPtr, WR_Buffer,send_len+1, SlaveID);
	}
	else if(RegBIT == REG16)
	{
		WR_Buffer[0] = reg>>8;		//Take the high byte
		WR_Buffer[1] = reg&0x00FF;	//Take the low byte
		memcpy(WR_Buffer+2,send_dat,send_len);

		//Transfer data
		XIicPs_MasterSendPolled(InstPtr, WR_Buffer,send_len+2, SlaveID);
	}

	//Wait for the data transfer to finish
	while (XIicPs_BusIsBusy(InstPtr));
}

/************************************************************************************************************
**  @brief	Read several consecutive registers of an I2C device
**  @param	InstPtr	IIC Instantiate the object
**  @param	SlaveID	Slave address (7-bit address)
**  @param	RegBIT	Slave register width: REG8 (8 bit), REG16 (16 bit)
**  @param	reg		Slave register address
**  @param	recv_data	Store the data read in the array recv_data
**  @param	recv_len	Length of the data to read
**  Sample:	PS_IIC_SeqRead_Reg(&IIC0, 0x12,REG8, 0x34,recv_data,8);
**  		//Slave address 0x12, read 8 bytes from slave register 0x34 into recv_data[0]~recv_data[7]
************************************************************************************************************/
void PS_IIC_SeqRead_Reg(XIicPs *InstPtr,uint8_t SlaveID, uint8_t RegBIT,
		uint16_t reg,uint8_t *recv_data, uint32_t recv_len)
{
	uint8_t WR_Buffer[2];

	if(RegBIT == REG8)
	{
		WR_Buffer[0] = reg;

		//Send data
		XIicPs_MasterSendPolled(InstPtr, WR_Buffer,1, SlaveID);
	}
	else if(RegBIT == REG16)
	{
		WR_Buffer[0] = reg>>8;		//Take the high byte
		WR_Buffer[1] = reg&0x00FF;	//Take the low byte
		//Send data
		XIicPs_MasterSendPolled(InstPtr, WR_Buffer,2, SlaveID);
	}
	//Wait for the data transfer to finish
	while (XIicPs_BusIsBusy(InstPtr));

	XIicPs_MasterRecvPolled(InstPtr, recv_data,recv_len, SlaveID);

	//Wait until all data has been received
	while (XIicPs_BusIsBusy(InstPtr));

}

