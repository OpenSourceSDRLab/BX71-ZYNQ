/**
  *****************************************************************************
  * 						PS Partial SPI library
  *****************************************************************************
  *
  * @File   : PS_SPI.c
  * @Version: V1.2
  * @Date   : 2021 / 11 / 04
  *
  *****************************************************************************
**/


#include "../../BX71_Lib/PS_SPI/PS_SPI.h"


XSpiPs SPI0,SPI1;


/************************************************************************************************************
**  @brief	Initialise the PS_SPI device
**  @param	SpiInstancePtr	SPI Object
**  @param	SpiDeviceId		SPI Device ID
**  @param	SPI_Mode		SPI Mode selection
**  @param	Prescaler		Division factor xx				XSPIPS_CLK_PRESCALE_xx
** 	Available modes: XSPIPS_MASTER_OPTION  set as master (default is slave)
** 					XSPIPS_CLK_ACTIVE_LOW_OPTION	Set the clock polarity to active low (default is active high)
** 					XSPIPS_CLK_PHASE_1_OPTION		Data valid on the second SCK edge after chip select (default is the first edge)
** 					XSPIPS_DECODE_SSELECT_OPTION	set 8-bit slave mode, selecting slaves with a 3-bit binary number (default is 3-bit slave mode)
** 					XSPIPS_FORCE_SSELECT_OPTION		Manual chip select mode
** 					XSPIPS_MANUAL_START_OPTION		Set manual start mode
**	Sample:	//Initialise the SPI device as master, divide by 64
**			PS_SPI_Init(&SPI0, XPAR_XSPIPS_0_DEVICE_ID,
**				XSPIPS_CLK_PRESCALE_64, XSPIPS_MASTER_OPTION);
************************************************************************************************************/
void PS_SPI_Init(XSpiPs *SpiInstPtr,uint16_t DeviceId, uint8_t Prescaler, uint8_t SPI_Mode)
{
	XSpiPs_Config *SpiConfig;

	//Look up the configuration table by device ID and initialise
	SpiConfig = XSpiPs_LookupConfig(DeviceId);
	XSpiPs_CfgInitialize(SpiInstPtr, SpiConfig, SpiConfig->BaseAddress);

	//Set the SPI mode
	XSpiPs_SetOptions(SpiInstPtr, SPI_Mode);

	//Set the SPI divider and enable
	XSpiPs_SetClkPrescaler(SpiInstPtr, Prescaler);
	XSpiPs_Enable(SpiInstPtr);
}

/************************************************************************************************************
**	@brief	Transfer data between master and slave over SPI
**	@param	SpiInstancePtr	SPI Object
**	@param	Sel_Num			Select the slave number; normal mode supports only 3 devices (0~2)
**	@param	ReadBuffer		Array holding the received data
**	@param	WriteBuffer		Array holding the data to send
**	@param	BUFFER_SIZE		Number of bytes to receive and send
**	Sample:	PS_SPI_Transfer(&SPI0, 0, ReadBuffer, WriteBuffer, 2);//Talk to slave 0 over SPI, exchanging 2 bytes
************************************************************************************************************/
void PS_SPI_Transfer(XSpiPs *SpiInstPtr, uint32_t Sel_Num, uint8_t *ReadBuffer, uint8_t *WriteBuffer, uint32_t BUFFER_SIZE)
{
	//Select the chip-select device, 3 bits
	XSpiPs_SetSlaveSelect(SpiInstPtr, Sel_Num);

	//Exchange data with the slave: one byte is received for each byte sent; WriteBuffer is sent and the result is stored in ReadBuffer
	XSpiPs_PolledTransfer(SpiInstPtr, WriteBuffer, ReadBuffer, BUFFER_SIZE);
}
