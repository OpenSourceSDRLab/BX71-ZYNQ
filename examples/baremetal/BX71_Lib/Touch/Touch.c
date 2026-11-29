/**
  *****************************************************************************
  * 						Touch screen library
  *****************************************************************************
  *
  * @File   : Touch.c
  * @Version: V1.1
  * @Date   : 2021 / 11 / 04
  *
  *****************************************************************************
**/


#include "Touch.h"
#include "COMMON.h"
/******** X axis and Y axis direction ********

 —— —— —— —— —— —— —— ——→	X axis (0~800)
|
|
|
|
↓
Y axis (0~480)

*********************************/
Touch_Data Touch_LCD;
uint16_t tp_x[5];        //Current coordinates
uint16_t tp_y[5];
uint16_t tp_sta;
const uint16_t GT911_TPX_TBL[5]= {GT_TP1_REG,GT_TP2_REG,GT_TP3_REG,GT_TP4_REG,GT_TP5_REG};

/***************GT911 Configuration parameter table***************/
const uint8_t GT911_CFG_TBL[]= {
		'B',0x20,0x3 ,0xe0,0x1 ,0xa ,0xd ,0x0 ,0x1 ,0xa ,
		0x28,0xf ,0x50,0x32,0x3 ,0x5 ,0x0 ,0x0 ,0x0 ,0x0 ,
		0x22,0x22,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x89,0x29,0xb ,
		0x26,0x24,0xea,0x4 ,0x0 ,0x0 ,0x0 ,0x2 ,0x3 ,0x1c,
		0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x3 ,0x64,0x32,0x0 ,0x0 ,
		0x0 ,0x14,0x37,0x94,0xc5,0x2 ,0x7 ,0x0 ,0x0 ,0x4 ,
		0xe8,0x13,0x0 ,0x97,0x1e,0x0 ,0x61,0x30,0x0 ,0x3e,
		0x4c,0x0 ,0x28,0x78,0x0 ,0x28,0x0 ,0x0 ,0x0 ,0x0 ,
		0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,
		0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,
		0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,
		0x0 ,0x0 ,0x16,0x14,0x12,0x10,0xe ,0xc ,0xa ,0x8 ,
		0x6 ,0x4 ,0x2 ,0xff,0xff,0xff,0xff,0xff,0xff,0xff,
		0xff,0xff,0xff,0xff,0xff,0xff,0xff,0xff,0xff,0xff,
		0xff,0xff,0x22,0x21,0x20,0x1f,0x1e,0x1d,0x1c,0x18,
		0x16,0x12,0x10,0xf ,0xa ,0x8 ,0x6 ,0x4 ,0x2 ,0x0 ,
		0xff,0xff,0xff,0xff,0xff,0xff,0xff,0xff,0xff,0xff,
		0xff,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,0x0 ,
		0x0 ,0x0 ,0x0 ,0x0 ,
};

/**
  *****************************************************************************
  * @Function: send the GT911 configuration
  *
  * @Parameters: mode: 0, do not save to flash; 1, save to flash
  *****************************************************************************
**/
uint8_t GT911_Send_Cfg(uint8_t mode)
{
    uint8_t buf[2];
    uint8_t i=0;
    buf[0]=0;
    buf[1]=mode;    //Whether to keep it across power-off
    for(i=0; i<sizeof(GT911_CFG_TBL); i++)
        buf[0]+=GT911_CFG_TBL[i]; //Compute the checksum
    buf[0]=(~buf[0])+1;
    GT911_WR_Reg(GT_CFGS_REG,(uint8_t*)GT911_CFG_TBL,sizeof(GT911_CFG_TBL));//Send the register configuration
    GT911_WR_Reg(GT_CHECK_REG,buf,2);//Write the checksum and the configuration update flag
    return 0;
}

/**
  *****************************************************************************
  * @Function: initialise the GT911 touch screen
  *
  * @Returns: 0, initialised; 1, initialisation failed
  *****************************************************************************
**/
void GT911_Init(void)
{
    uint8_t id[4];
    uint8_t buff[1];

    IIC_Init(400000);	//Initialise I2C, frequency 100K
    PS_GPIO_Init();		//Initialise the PS GPIO

    PS_GPIO_SetMode(TP_RST_PIN, OUTPUT, 1);		//INT Set the pin as output 1
    PS_GPIO_SetMode(TP_INT_PIN, OUTPUT, 0);		//RST Output 0, reset
    usleep(10000);		//Delay 10ms
    PS_GPIO_SetPort(TP_INT_PIN, 1);		//RST Output 1, release reset
    usleep(10000);		//Delay 10ms
    PS_GPIO_SetPort(TP_RST_PIN, 0);		//INT Output is 0
    usleep(100000);		//Delay 100ms

    GT911_RD_Reg(GT_PID_REG,id,4);		//Read ID
    printf("ID:%s\n",id);		//Print ID
    buff[0]=0X02;
	GT911_WR_Reg(GT_CTRL_REG,buff,1);	//Soft reset GT911
	GT911_RD_Reg(GT_CFGS_REG,buff,1);	//Read the GT_CFGS_REG register
	printf("Previous version: %c\n",buff[0]);		//Show the previously stored configuration version (A~Z)
	if(buff[0] < GT911_CFG_TBL[0])		//If the stored version is older than the preset version
		GT911_Send_Cfg(1);		//Update the configuration and save it
	GT911_RD_Reg(GT_CFGS_REG,buff,1);		//Read the GT_CFGS_REG register
	printf("Current version: %c\n",buff[0]);		//Show the current configuration version (A~Z)
	usleep(10000);		//Delay 10ms
	buff[0]=0X00;
	GT911_WR_Reg(GT_CTRL_REG,buff,1);//End of reset
}

/**
  *****************************************************************************
  * @Function: scan the touch screen (polling)
  * @Input: Touch_Data struct variable
  *****************************************************************************
**/
void GT911_Scan(Touch_Data *Touch_LCD)
{
	uint8_t i;
	uint8_t State = 0;
	uint8_t Data_XY[4]={0};

	Touch_LCD->Touched_Last = Touch_LCD->Touched;//Save the last touch state
	GT911_RD_Reg(GT_GSTID_REG,&State,1);	//Read the touch status register
	//MSB = 1 means the data is valid
	if(State & 0X80) {
		GT911_WR_Reg(GT_GSTID_REG, Data_XY, 1);	//Write 0 to clear the register and start the next detection
		Touch_LCD->Touch_Num = State & 0X0F;		//Get the number of touch points; 0 means no touch

		//Map touch points to bits: 1 touched, 0 not touched
		Touch_LCD->Touched = 0x1F >> (5 - Touch_LCD->Touch_Num);
//		if(Touch_LCD->Touch_Num == 0)
//			Touch_LCD->Touched = 0;		//No touch
//		else
//			Touch_LCD->Touched = 1;		//Touched

		//Read each touch point coordinate
		for(i=0;i<5;i++) {//for(i=0;i<Touch_LCD->Touch_Num;i++) {
			GT911_RD_Reg(GT911_TPX_TBL[i],Data_XY,4);	//Read the XY coordinates
			if(((((uint16_t)Data_XY[1]<<8)+Data_XY[0]) <= 800) &&
					((((uint16_t)Data_XY[3]<<8)+Data_XY[2]) <= 480))
			Touch_LCD->Tp_X[i] = ((uint16_t)Data_XY[1]<<8)+Data_XY[0];
			Touch_LCD->Tp_Y[i] = ((uint16_t)Data_XY[3]<<8)+Data_XY[2];
		}
	}
}

uint8_t Judge_TpXY(Touch_Data Touch_LCD, Box_XY Box)
{
	if((Touch_LCD.Tp_X[0] >= Box.X1)&&(Touch_LCD.Tp_X[0] <= Box.X1 + Box.Width)
			&&(Touch_LCD.Tp_Y[0] >= Box.Y1)&&(Touch_LCD.Tp_Y[0] <= Box.Y1 + Box.Height))
		return 1;
	else
		return 0;
}

uint8_t Judge_Two_TpXY(Touch_Data Touch_LCD, Box_XY Box)
{
	if(Touch_LCD.Touch_Num == 2) {
		if((Touch_LCD.Tp_X[0] >= Box.X1)&&(Touch_LCD.Tp_X[0] <= Box.X1 + Box.Width)
				&&(Touch_LCD.Tp_Y[0] >= Box.Y1)&&(Touch_LCD.Tp_Y[0] <= Box.Y1 + Box.Height)) {
			if((Touch_LCD.Tp_X[1] >= Box.X1)&&(Touch_LCD.Tp_X[1] <= Box.X1 + Box.Width)
						&&(Touch_LCD.Tp_Y[1] >= Box.Y1)&&(Touch_LCD.Tp_Y[1] <= Box.Y1 + Box.Height)) {
				return 1;
			} else
				return 0;
		} else
			return 0;
	}
	else
		return 0;
}
