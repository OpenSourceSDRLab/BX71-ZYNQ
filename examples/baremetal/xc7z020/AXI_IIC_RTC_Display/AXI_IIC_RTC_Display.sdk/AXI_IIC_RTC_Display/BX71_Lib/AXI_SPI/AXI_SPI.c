/**
  *****************************************************************************
  * 						AXI_QUAD_SPI Related library
  *****************************************************************************
  *
  * @File   : AXI_SPI.c
  * @Version: V1.3
  * @Date   : 2021 / 11 / 04
  *
  *****************************************************************************
**/


#include "../../BX71_Lib/AXI_SPI/AXI_SPI.h"


XSpi AXI_SPI0;


/************************************************************************************************************
**  @brief	Initialise the PL_SPI device
**  @param	SpiInstPtr		SPI Object
**  @param	SpiDeviceId		SPI Device ID
**  @param	SPI_Mode		SPI Mode selection
** 	Available modes: XSP_MASTER_OPTION  set as master (default is slave)
** 					XSP_CLK_ACTIVE_LOW_OPTION		Set the clock polarity to active low (default is active high)
** 					XSP_CLK_PHASE_1_OPTION			Data valid on the second SCK edge after chip select (default is the first edge)
** 					XSP_LOOPBACK_OPTION				set loopback mode (default is standard mode)
** 					XSP_MANUAL_SSELECT_OPTION		set manual chip select (default is automatic)
**	Sample usage:	AXI_SPI_Init(&AXI_SPI0, SPI_DEVICE_ID, XSP_MASTER_OPTION);//Initialise the SPI device as master
************************************************************************************************************/
void AXI_SPI_Init(XSpi *SpiInstPtr, uint16_t SpiDeviceId,uint8_t SPI_Mode)
{
	XSpi_Config *ConfigPtr;

	//Initialise the SPI driver
	ConfigPtr = XSpi_LookupConfig(SpiDeviceId);
	XSpi_CfgInitialize(SpiInstPtr, ConfigPtr,ConfigPtr->BaseAddress);

	//Set the SPI mode
	XSpi_SetOptions(SpiInstPtr, SPI_Mode);

	//Start the SPI driver
	XSpi_Start(SpiInstPtr);

	//Disable the global interrupt to use polled mode
	XSpi_IntrGlobalDisable(SpiInstPtr);
}

/************************************************************************************************************
**	@brief	Transfer data between master and slave over SPI
**	@param	SpiInstPtr		SPI Object pointer
**	@param	Sel_Num			Slave number, 0~31 (ignored if configured as slave)
**	@param	ReadBuffer		Array holding the received data
**	@param	WriteBuffer		Array holding the data to send
**	@param	BUFFER_SIZE		Number of bytes to receive and send
**	Sample usage:			//Talk to slave 0 over SPI, exchanging 2 bytes
**							AXI_SPI_Transfer(&AXI_SPI0, 0, ReadBuffer, WriteBuffer, 2);
************************************************************************************************************/
void AXI_SPI_Transfer(XSpi *SpiInstPtr, uint32_t Sel_Num, uint8_t *ReadBuffer, uint8_t *WriteBuffer, uint32_t BUFFER_SIZE)
{
	//Select the chip-select device, 32 bits in total; the position of the 1 selects the device
	XSpi_SetSlaveSelect(SpiInstPtr, 1 << Sel_Num);

	//Exchange data with the slave: one byte is received for each byte sent; WriteBuffer is sent and the result is stored in ReadBuffer
	XSpi_Transfer(SpiInstPtr, WriteBuffer, ReadBuffer, BUFFER_SIZE);
}
