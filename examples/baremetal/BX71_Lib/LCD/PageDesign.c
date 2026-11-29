#include "PageDesign.h"
#include "COMMON.h"

//Draw a box
void Draw_Box(Box_XY Box, uint32_t Color,int16_t Offset)
{
	LCD_DrawRectangle(Box.X1 + Offset, Box.Y1 + Offset,
			Box.X1 + Box.Width - Offset, Box.Y1 + Box.Height - Offset, Color);
}

//Fill an area
void Fill_Box(Box_XY Box,uint32_t BackColor,int16_t Offset)
{
	LCD_Color_Fill(Box.X1+Offset,Box.Y1+Offset,
			Box.X1+Box.Width-Offset,Box.Y1+Box.Height-Offset,BackColor);
}

//Derive the other parameters from some of the Wave window parameters
void Get_Waveform_Window_Parameters(Wave_Page *Wave)
{
	Wave->Wave_Area.X1 = Wave->Window.X1 + 40;			//Compute X1 of the waveform area
	Wave->Wave_Area.Y1 = Wave->Window.Y1 + 10;			//Compute Y1 of the waveform area
	Wave->Wave_Area.Width = Wave->Window.Width - 65;	//Compute the width of the waveform area
	Wave->Wave_Area.Height = Wave->Window.Height - 35;	//Compute the height of the waveform area
	//Waveform range divided by height gives the pixels per voltage unit
	Wave->Precision = Wave->Wave_Area.Height / (float)((1 << Wave->ADC_Bits)*2);
}

//Draw the waveform window and axes
void Draw_Waveform_Windows(Wave_Page Wave, uint32_t Sample_Rate)
{
	Display_Time_Scale(Wave,Sample_Rate);	//Show the time scale of the X axis
	Draw_Grid_Background(Wave);				//Show the grid background
	Display_Voltage_Scale(Wave);			//Show the voltage scale of the Y axis
}

//Draw the waveform
void Draw_Waveform(Wave_Page Wave,int16_t *Pre_Wave_Data,int16_t *Wave_Data)
{
	uint16_t i,len;
	uint16_t XAxis_Y;

	len = Wave.Wave_Area.Width;
	XAxis_Y = Wave.Wave_Area.Y1 + Wave.Wave_Area.Height/2;

	//Erase the old waveform and draw the new one
	for(i=0;i<len-1;i++)
	{
		POINT_COLOR = PAGE_COLOR;
		LCD_DrawWaveLine(i + Wave.Wave_Area.X1, XAxis_Y - (int16_t)(Wave.Precision*Pre_Wave_Data[i]),
				i + 1 + Wave.Wave_Area.X1, XAxis_Y - (int16_t)(Wave.Precision*Pre_Wave_Data[i+1]));
		POINT_COLOR = LCD_YELLOW;
		LCD_DrawWaveLine(i + Wave.Wave_Area.X1, XAxis_Y - (int16_t)(Wave.Precision*Wave_Data[i]),
				i + 1 + Wave.Wave_Area.X1, XAxis_Y - (int16_t)(Wave.Precision*Wave_Data[i+1]));
	}

	LCD_Refresh();//Refresh the image
}

//Draw the grid background
void Draw_Grid_Background(Wave_Page Wave)
{
	uint8_t i,j;
	//Draw the grid background
	for(i=0;i<11;i++) {
		for(j=0;j<51;j++) {
			LCD_DrawPoint(Wave.Wave_Area.X1 + j*Wave.Wave_Area.Width/50,
					Wave.Wave_Area.Y1 + i*Wave.Wave_Area.Height/10,LCD_WHITE);//Draw horizontal grid lines
			LCD_DrawPoint(Wave.Wave_Area.X1 + i*Wave.Wave_Area.Width/10,
					Wave.Wave_Area.Y1 + j*Wave.Wave_Area.Height/50,LCD_WHITE);//Draw vertical grid lines
			if(i==5) {
				LCD_DrawLine(Wave.Wave_Area.X1 + j*Wave.Wave_Area.Width/50,//Draw the horizontal centre axis
						Wave.Wave_Area.Y1 + i*Wave.Wave_Area.Height/10 - 1,
						Wave.Wave_Area.X1 + j*Wave.Wave_Area.Width/50,
						Wave.Wave_Area.Y1 + i*Wave.Wave_Area.Height/10 + 1,LCD_WHITE);
				LCD_DrawLine(Wave.Wave_Area.X1 + i*Wave.Wave_Area.Width/10 - 1,//Draw the vertical centre axis
						Wave.Wave_Area.Y1 + j*Wave.Wave_Area.Height/50,
						Wave.Wave_Area.X1 + i*Wave.Wave_Area.Width/10 + 1,
						Wave.Wave_Area.Y1 + j*Wave.Wave_Area.Height/50,LCD_WHITE);
			}
		}
	}

	//LCD_Refresh();//Refresh the image
}

//Show the time scale of the X axis
void Display_Time_Scale(Wave_Page Wave,uint32_t Sample_Rate)
{
	char str[30];
	uint8_t i;
	uint16_t Byte;
	uint16_t X_Offset;
	uint16_t Y_Offset = 10;
	Box_XY Box_TimeScale;	//Scale area
	Box_TimeScale.X1 = Wave.Window.X1 + 1;
	Box_TimeScale.Y1 = Wave.Wave_Area.Y1 + Wave.Wave_Area.Height + Y_Offset;
	Box_TimeScale.Width = Wave.Window.Width - 2;
	Box_TimeScale.Height = 12;
	POINT_COLOR = LCD_WHITE;//X Axis label colour
	BACK_COLOR = PAGE_COLOR;//Label background matches the page
	//Clear the old scale
	Fill_Box(Box_TimeScale,PAGE_COLOR, 0);
	//Show the time scale of the X axis
	for(i=0;i<11;i++){
		if(i <= 5)
			sprintf(str,"%gms",(float)(i-5)*Wave.Wave_Area.Width/(Sample_Rate*10));
		else
			sprintf(str,"+%gms",(float)(i-5)*Wave.Wave_Area.Width/(Sample_Rate*10));//Add a plus sign

		//Get the string length to centre the scale label on the vertical grid line
		Byte = strlen(str);
		X_Offset = Byte*3;//A character is 6 wide; centring needs half of it, i.e. 3
		LCD_ShowString(Wave.Wave_Area.X1 + i * Wave.Wave_Area.Width/10 - X_Offset,
				Wave.Wave_Area.Y1 + Wave.Wave_Area.Height + Y_Offset,
				150, 30, 12, 0, (uint8_t*)str);
	}

	LCD_Refresh();//Refresh the image
}
//Show the voltage scale of the Y axis
void Display_Voltage_Scale(Wave_Page Wave)
{
	uint8_t i;
	char str[30];

	//Show the voltage scale of the Y axis
	for (i=0;i<11;i++) {
		if (i < 5)
			sprintf(str,"+%.1fV",Wave.Range - i * Wave.Range/5);
		else if(i == 5)
			sprintf(str," %.1fV",Wave.Range - i * Wave.Range/5);
		else
			sprintf(str,"%.1fV",Wave.Range - i * Wave.Range/5);

		LCD_ShowString(Wave.Window.X1+5,
				Wave.Window.Y1+5 + i * Wave.Wave_Area.Height/10,
				150, 30, 12, 0, (uint8_t*)str);
	}

	LCD_Refresh();//Refresh the image
}

//Draw a normal button
void Draw_Normal_Button(Button Button)
{
	uint8_t Byte = 0;
	uint8_t Rows = 0;
	uint8_t i;
	uint16_t X_Offset,Y_Offset;
	uint8_t Border_LineWidth = 2;//Button border line width
	POINT_COLOR = Button.TextColor;
	BACK_COLOR = Button.BackColor;

	//Draw a white border
	for(i=0;i<Border_LineWidth;i++)
		Draw_Box(Button.Box, LCD_WHITE, i);

	//Draw the background colour border
	for(i=Border_LineWidth;i<Border_LineWidth*2;i++)
		Draw_Box(Button.Box,PAGE_COLOR, i);


	//Fill the button background
	Fill_Box(Button.Box,Button.BackColor,Border_LineWidth*2);

	//Compute the number of Text lines
	while (strlen(Button.Text[Rows]))
		Rows++;

	for(i=0;i<Rows;i++){
		Byte = strlen(Button.Text[i]);
		X_Offset = (Button.Box.Width - Byte*Button.TextSize/2)/2;
		Y_Offset = (Button.Box.Height - Button.TextSize*Rows)/(Rows+1) + Button.TextSize*i;
		LCD_ShowString(Button.Box.X1+X_Offset,Button.Box.Y1+Y_Offset,
				150,Button.TextSize+2,Button.TextSize,0,(uint8_t*)Button.Text[i]);
	}

	//LCD_Refresh();//Refresh the image
}

//Draw normal text
void Draw_Normal_Text(Text Text, char *str)

{
	uint16_t Byte;
	uint16_t X_Offset,Y_Offset;
	Box_XY Box = Text.Box;

	Byte = strlen(str);
	X_Offset = (Text.Box.Width - Byte*Text.TextSize/2)/2;
	Y_Offset = (Text.Box.Height - Text.TextSize)/2;

	POINT_COLOR = Text.TextColor;
	BACK_COLOR = Text.BackColor;
	Box.Width = X_Offset;
	Fill_Box(Box,Text.BackColor,0);//Erase first
	Box.X1 = Text.Box.X1 + Text.Box.Width - X_Offset;
	Fill_Box(Box,Text.BackColor,0);//Erase first
	LCD_ShowString(Text.Box.X1 + X_Offset,Text.Box.Y1 + Y_Offset,
			Text.Box.Width,Text.TextSize+2,Text.TextSize,0,(uint8_t*)str);

	//LCD_Refresh();//Refresh the image
}

//Draw the button effect
void Draw_Button_Effect(Button Button)
{
	uint8_t Byte = 0;
	uint8_t Rows = 0;
	uint8_t i;
	uint16_t X_Offset,Y_Offset;
	uint8_t Border_LineWidth = 2;	//Button border line width; larger is thicker
	uint8_t Effect_Width = 3;	//Button effect; larger is more pronounced
	POINT_COLOR = Button.TextColor;
	BACK_COLOR = Button.BackColor;

	//Clear the outer frame
	for(i=0;i<Border_LineWidth*4;i++)
		Draw_Box(Button.Box, PAGE_COLOR, i);

	//Draw a white border
	for(i=0;i<Border_LineWidth;i++)
		Draw_Box(Button.Box, LCD_WHITE, i+Effect_Width);

	//Fill the button background
	Fill_Box(Button.Box,Button.BackColor,Border_LineWidth*2+Effect_Width);

	//Compute the number of Text lines
	while (strlen(Button.Text[Rows]))
		Rows++;

	for(i=0;i<Rows;i++){
		Byte = strlen(Button.Text[i]);
		X_Offset = (Button.Box.Width - Byte*Button.TextSize/2)/2;
		Y_Offset = (Button.Box.Height - Button.TextSize*Rows)/(Rows+1) + Button.TextSize*i;
		LCD_ShowString(Button.Box.X1+X_Offset,Button.Box.Y1+Y_Offset,
				150,Button.TextSize+2,Button.TextSize,0,(uint8_t*)Button.Text[i]);
	}

	LCD_Refresh();//Refresh the image
}

//Draw a marker line; Direction 0 horizontal, 1 vertical
void Draw_Mark_Line(uint8_t Direction,uint16_t Point, uint16_t Start,uint16_t End,uint32_t Color)
{
	uint8_t i;
	uint8_t Size = 8;


	if(Direction) {
		LCD_DrawLine(Point,Start,Point,End,Color);//Draw a vertical line
		//Draw a triangle marker
		for(i=0;i<Size;i++) {
			LCD_DrawLine(Point-i,Start-i,Point+i,Start-i,Color);//Draw a horizontal stroke
			LCD_DrawLine(Point-i,Start-i,Point,Start,Color);//Draw a backslash
			LCD_DrawLine(Point,Start,Point+i,Start-i,Color);//Draw a slash
		}
	}
	else {
		LCD_DrawLine(Start,Point,End,Point,Color);//Draw a horizontal line
		//Draw a triangle marker
		for(i=0;i<Size;i++) {
			LCD_DrawLine(End+i,Point-i,End+i,Point+i,Color);//Draw a vertical stroke
			LCD_DrawLine(End+i,Point-i,End,Point,Color);//Draw a slash
			LCD_DrawLine(End,Point,End+i,Point+i,Color);//Draw a backslash
		}
	}
}
