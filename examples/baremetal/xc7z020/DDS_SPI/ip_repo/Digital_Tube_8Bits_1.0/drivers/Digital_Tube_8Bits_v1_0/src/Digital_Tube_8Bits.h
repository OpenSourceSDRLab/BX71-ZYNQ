
#ifndef DIGITAL_TUBE_8BITS_H
#define DIGITAL_TUBE_8BITS_H


/****************** Include Files ********************/
#include "xil_types.h"
#include "xstatus.h"

#define DT8_REG0_OFFSET 0
#define DT8_REG1_OFFSET 4
#define DT8_REG2_OFFSET 8
#define DT8_REG3_OFFSET 12

#define DT8_BASEADDR	XPAR_DIGITAL_TUBE_8BITS_0_S00_AXI_BASEADDR

/**************************** Type Definitions *****************************/
/**
 *
 * Write a value to a DIGITAL_TUBE_8BITS register. A 32 bit write is performed.
 * If the component is implemented in a smaller width, only the least
 * significant data is written.
 *
 * @param   BaseAddress is the base address of the DIGITAL_TUBE_8BITSdevice.
 * @param   RegOffset is the register offset from the base to write to.
 * @param   Data is the data written to the register.
 *
 * @return  None.
 *
 * @note
 * C-style signature:
 * 	void DIGITAL_TUBE_8BITS_mWriteReg(u32 BaseAddress, unsigned RegOffset, u32 Data)
 *
 */
#define DT8_mWriteReg(BaseAddress, RegOffset, Data) \
  	Xil_Out32((BaseAddress) + (RegOffset), (u32)(Data))

/**
 *
 * Read a value from a DIGITAL_TUBE_8BITS register. A 32 bit read is performed.
 * If the component is implemented in a smaller width, only the least
 * significant data is read from the register. The most significant data
 * will be read as 0.
 *
 * @param   BaseAddress is the base address of the DIGITAL_TUBE_8BITS device.
 * @param   RegOffset is the register offset from the base to write to.
 *
 * @return  Data is the data from the register.
 *
 * @note
 * C-style signature:
 * 	u32 DIGITAL_TUBE_8BITS_mReadReg(u32 BaseAddress, unsigned RegOffset)
 *
 */
#define DT8_mReadReg(BaseAddress, RegOffset) \
    Xil_In32((BaseAddress) + (RegOffset))

void DT8_Display_Ctr(uint8_t Bits);
void Set_DT8_Display_Val(uint8_t Num, uint8_t Code);


#endif // DIGITAL_TUBE_8BITS_H
