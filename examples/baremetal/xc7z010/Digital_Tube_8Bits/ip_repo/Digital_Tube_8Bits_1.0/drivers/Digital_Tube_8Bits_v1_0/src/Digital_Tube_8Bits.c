/***************************** Include Files *******************************/
#include "Digital_Tube_8Bits.h"
#include "xil_io.h"
/************************** Function Definitions ***************************/

//Choose which digits are shown or blanked
void DT8_Display_Ctr(uint8_t Bits)
{
    DT8_mWriteReg(DT8_BASEADDR,DT8_REG0_OFFSET,Bits);
}

//Change the value of one digit
void Set_DT8_Display_Val(uint8_t Num, uint8_t Code)
{
    uint32_t Reg_Data;
    if(Num < 4) {
        Reg_Data = DT8_mReadReg(DT8_BASEADDR,DT8_REG1_OFFSET);
        Reg_Data &= (~(0xFF << (Num * 8)));
        Reg_Data |= (Code << (Num * 8));
        DT8_mWriteReg(DT8_BASEADDR,DT8_REG1_OFFSET,Reg_Data);

    } else {
        Reg_Data = DT8_mReadReg(DT8_BASEADDR,DT8_REG2_OFFSET);
        Reg_Data &= (~(0xFF << ((Num-4) * 8)));
        Reg_Data |= (Code << ((Num-4) * 8));
        DT8_mWriteReg(DT8_BASEADDR,DT8_REG2_OFFSET,Reg_Data);
    }
}
