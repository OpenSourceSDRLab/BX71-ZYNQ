#ifndef TOUCH_TOUCH_H_
#define TOUCH_TOUCH_H_

#include "PageDesign.h"
#include "PS_GPIO.h"
#include "PS_IIC.h"

#define TP_RST_PIN	0
#define TP_INT_PIN	54
#define SLAVE_DEV_ADDR 0x14

#define IIC_Init(freq)  					PS_IIC_Init(&IIC0,XPAR_XIICPS_0_DEVICE_ID,freq)
#define GT911_WR_Reg(REG_ADDR, Data, len)  PS_IIC_SeqWrite_Reg(&IIC0,SLAVE_DEV_ADDR, REG16, REG_ADDR, Data,len)
#define GT911_RD_Reg(REG_ADDR, Data, len)  PS_IIC_SeqRead_Reg(&IIC0,SLAVE_DEV_ADDR, REG16, REG_ADDR, Data,len)

//GT911 Common registers
#define GT_CTRL_REG     0X8040      //GT911 Control register
#define GT_CFGS_REG     0X8047      //GT911 Configuration start address register
#define GT_CHECK_REG    0X80FF      //GT911 Checksum register
#define GT_PID_REG      0X8140      //GT911 Product ID register

#define GT_GSTID_REG    0X814E      //GT911 Current touch status
#define GT_TP1_REG      0X8150      //Data address of touch point 1
#define GT_TP2_REG      0X8158      //Data address of touch point 2
#define GT_TP3_REG      0X8160      //Data address of touch point 3
#define GT_TP4_REG      0X8168      //Data address of touch point 4
#define GT_TP5_REG      0X8170      //Data address of touch point 5

//Create the touch data struct
typedef struct {
	uint8_t Touched;		//Touched this time
	uint8_t Touched_Last;	//Touched last time
	uint8_t Touch_Num;		//Number of touch points
	uint16_t Tp_X[5];		//X coordinate of the touch point
	uint16_t Tp_Y[5];		//Y coordinate of the touch point
} Touch_Data;

extern Touch_Data Touch_LCD;

uint8_t GT911_Send_Cfg(uint8_t mode);//Send the GT911 configuration
void GT911_Init(void);		//Initialise the GT911 touch screen
void GT911_Scan(Touch_Data *Touch_LCD);	//Scan the touch screen
uint8_t Judge_TpXY(Touch_Data Touch_LCD, Box_XY Box);//Check the touch area
uint8_t Judge_Two_TpXY(Touch_Data Touch_LCD, Box_XY Box);

#endif /* TOUCH_TOUCH_H_ */
