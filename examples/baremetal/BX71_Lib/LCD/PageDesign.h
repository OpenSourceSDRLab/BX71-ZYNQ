#ifndef __PAGEDESIGN_H__
#define __PAGEDESIGN_H__

#include "lcd.h"

//Define the page background colour
#define PAGE_COLOR	LCD_BLACK

//Boundary
#define	BdX1(Box)	(Box.X1)
#define	BdY1(Box)	(Box.Y1)
#define	BdX2(Box)	(Box.X1+Box.Width)
#define	BdY2(Box)	(Box.Y1+Box.Height)

//Area coordinate struct definition
typedef struct {
	uint16_t X1;	//Top-left corner of the area x1
	uint16_t Y1;	//Top-left corner of the area y1
	uint16_t Width;	//Area width
	uint16_t Height;//Area height

} Box_XY;

//Button coordinate struct definition
typedef struct {
	Box_XY Box;
	uint32_t TextColor;
	uint32_t BackColor;
	uint8_t TextSize;
	char Text[10][30];
} Button;

//Text coordinate struct definition
typedef struct {
	Box_XY Box;
	uint32_t TextColor;
	uint32_t BackColor;
	uint8_t TextSize;	//Font size
} Text;

//Point coordinate struct definition
typedef struct {
	float X;	//Top-left corner of the image x
	float Y;	//Top-left corner of the image y

} Point_XY;

//Waveform view struct definition
typedef struct {
	Box_XY Window;		//Window coordinates of the waveform view
	float Range;		//Absolute value of the displayed waveform range (raw)
	uint8_t ADC_Bits;	//ADC Bit width
	Box_XY Wave_Area;	//Waveform area
	float Precision;	//Precision
} Wave_Page;



extern Wave_Page ADC_Wave;

void Draw_Box(Box_XY Box, uint32_t Color,int16_t Offset);
void Fill_Box(Box_XY Box,uint32_t BackColor,int16_t Offset);
void Get_Waveform_Window_Parameters(Wave_Page *Wave);
void Draw_Waveform_Windows(Wave_Page Wave, uint32_t Sample_Rate);
void Draw_Waveform(Wave_Page Wave,int16_t *Pre_Wave_Data,int16_t *Wave_Data);
void Draw_Grid_Background(Wave_Page Wave);
void Display_Time_Scale(Wave_Page Wave,uint32_t Sample_Rate);
void Display_Voltage_Scale(Wave_Page Wave);
void Draw_Normal_Button(Button Button);
void Draw_Normal_Text(Text Text, char *str);
void Draw_Button_Effect(Button Button);
void Draw_Mark_Line(uint8_t Direction,uint16_t Point, uint16_t Start,uint16_t End,uint32_t Color);

#endif
