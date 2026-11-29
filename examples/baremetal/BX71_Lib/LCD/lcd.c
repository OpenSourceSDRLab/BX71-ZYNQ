/**
  *****************************************************************************
  * 						lcd Display library
  *****************************************************************************
  *
  * @File   : lcd.c
  * @Version: V1.0
  * @Date   : 2021 / 11 / 04
  *
  *****************************************************************************
**/

#include "lcd.h"
#include "font.h"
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

XAxiVdma     Vdma;
DisplayCtrl  DispCtrl;

uint8_t *frame = (uint8_t*)FrameBuffer_Addr;

/***************Text colour and background colour***************/
uint32_t POINT_COLOR=LCD_RED;	//Text colour, default red
uint32_t BACK_COLOR =LCD_WHITE; 	//Text background colour, default white


/**
  *****************************************************************************
  * @Function: initialise the RGBLCD
  *****************************************************************************
**/
void LCD_Init()
{
	//Configure VDMA
	run_vdma_frame_buffer(&Vdma, VDMA_ID, RGB_LCD.width, RGB_LCD.height,
							FrameBuffer_Addr,0, 0,ONLY_READ);

    //Initialise Display controller
	DisplayInitialize(&DispCtrl, DISP_VTC_ID, DYNCLK_BASEADDR);

    //Set VideoMode
	DisplaySetMode(&DispCtrl, &RGB_LCD);
	DisplayStart(&DispCtrl);

	memset(frame,0xFF,800*480*BYTES_PIXEL);
	LCD_Refresh();
}

/**
  *****************************************************************************
  * @Function: refresh the RGBLCD; changed image data is only shown after a refresh
  * @Note: refreshing takes time, so draw everything first and then refresh the whole screen once with this function
  * 		Do not refresh frequently, or drawing becomes very slow
  *****************************************************************************
**/
void LCD_Refresh()
{
	//Flush the data cache to update the image
	Xil_DCacheFlushRange((UINTPTR) FrameBuffer_Addr, 800*480*BYTES_PIXEL);
}

/**
  *****************************************************************************
  * @Function: draw a point
  *
  * @Parameters: x,y: point coordinates
  * 		 POINT_COLOR:colour of the point
  *****************************************************************************
**/
void LCD_DrawPoint(uint16_t x,uint16_t y,uint32_t color)
{
	//x Clipping
	if(x>800)
		x=800;
	//y Clipping
	if(y>480)
		y=480;
	frame[BYTES_PIXEL*x + 800*BYTES_PIXEL*y] = color&0x0000ff;
	frame[BYTES_PIXEL*x + 800*BYTES_PIXEL*y + 1] = (color>>8)&0x0000ff;

	//LCD_Refresh();//Flush the data cache to update the image
}


/**
  *****************************************************************************
  * @Function: fill a rectangle with a colour
  *
  * @Parameters: (x1,y1),(x2,y2): opposite corners of the rectangle; area size is:(x2-x1+1)*(y2-y1+1)
  * 		  color:fill colour
  *****************************************************************************
**/
void LCD_Color_Fill(uint16_t x1,uint16_t y1,uint16_t x2,uint16_t y2,uint32_t color)
{
	uint16_t x,y,temp;

	if(y1>y2)
	{
		temp=y1;
		y1=y2;
		y2=temp;
	}

	if(x1>x2)
	{
		temp=x1;
		x1=x2;
		x2=temp;
	}

	for(y=y1;y<=y2;y++)
	{
		for(x=x1;x<=x2;x++)
		{
			frame[BYTES_PIXEL*x + 800*BYTES_PIXEL*y] = color&0x0000ff;
			frame[BYTES_PIXEL*x + 800*BYTES_PIXEL*y + 1] = (color>>8)&0x0000ff;
		}
	}

	//LCD_Refresh();//Flush the data cache to update the image
}

/**
  *****************************************************************************
  * @Function: clear the screen
  *
  * @Parameters: color: fill colour
  *****************************************************************************
**/
void LCD_Clear(uint32_t color)
{
	uint16_t x,y;
	for(y=0;y<480;y++)
	{
		for(x=0;x<800;x++)
		{
			frame[BYTES_PIXEL*x + 800*BYTES_PIXEL*y] = color&0x0000ff;
			frame[BYTES_PIXEL*x + 800*BYTES_PIXEL*y + 1] = (color>>8)&0x0000ff;
		}
	}

	//LCD_Refresh();//Flush the data cache to update the image
}
/*******************************************************
 *@Function: draw a line in POINT_COLOR
 *@Parameters: uint16_t x1 : x of the first point
 *			uint16_t y1   : y of the first point
 *			uint16_t x2   : x of the second point
 *			uint16_t y2   : y of the second point
 *			uint16_t color: line colour
 *Note: both points only need to be inside the LCD area; their relative position does not matter
 *@Returns: 0: OK, 1: line drawing failed
 *******************************************************/
uint8_t LCD_DrawWaveLine(uint16_t x1, uint16_t y1, uint16_t x2, uint16_t y2)
{
	uint16_t t;
	int xerr = 0, yerr = 0, delta_x, delta_y, distance;
	int incx, incy, uRow, uCol;

	if(y1 >= 480 - 40 - 1)
		y1 = 480 - 40 - 1;

	if(y1 <= 40)
		y1 = 40;

	if(y2 >= 480 - 40 - 1)
		y2 = 480 - 40 - 1;

	if(y2 <= 40)
		y2 = 40;

	delta_x = x2 - x1; //Compute the coordinate increments
	delta_y = y2 - y1;
	uRow = x1;
	uCol = y1;
	if (delta_x > 0)
		incx = 1; //x Step is-1
	else if (delta_x == 0)
		incx = 0; //Vertical line
	else {
		incx = -1; //x Step is 1
	}

	if (delta_y > 0)
		incy = 1;
	else if (delta_y == 0)
		incy = 0; //Horizontal line
	else {
		incy = -1;
		delta_y = -delta_y;
	}

	if (delta_x > delta_y)
		distance = delta_x; //Select the major increment axis
	else
		distance = delta_y;

	for (t = 0; t <= distance + 1; t++) //Line output
	{
		//LCD_Fast_DrawPoint(uRow, uCol, POINT_COLOR); //Draw a point

		//x Clipping
		if(uRow>800)
			uRow=800;
		//y Clipping
		if(uCol>480)
			uCol=480;
		frame[BYTES_PIXEL*uRow + 800*BYTES_PIXEL*uCol] = POINT_COLOR&0x0000ff;
		frame[BYTES_PIXEL*uRow + 800*BYTES_PIXEL*uCol + 1] = (POINT_COLOR>>8)&0x0000ff;


		xerr += delta_x;
		yerr += delta_y;
		if (xerr > distance) {
			xerr -= distance;
			uRow += incx;
		}
		if (yerr > distance) {
			yerr -= distance;
			uCol += incy;
		}
	}
	//Flush the cache to update the data
	//Xil_DCacheFlush();

	return 0;
}
/**
  *****************************************************************************
  * @Function: draw a line
  *
  * @Parameters: x1,y1: start point
  * 		 x2,y2:end point
  *****************************************************************************
**/
void LCD_DrawLine(uint16_t x1, uint16_t y1, uint16_t x2, uint16_t y2,uint32_t color)
{
	uint16_t t;
	int xerr=0,yerr=0,delta_x,delta_y,distance;
	int incx,incy,uRow,uCol;
	delta_x=x2-x1; //Compute the coordinate increments
	delta_y=y2-y1;
	uRow=x1;
	uCol=y1;
	if(delta_x>0)
		incx=1;  //Set the step direction
	else if(delta_x==0)
		incx=0;  //Vertical line
	else
	{
		incx=-1;
		delta_x=-delta_x;
	}
	if(delta_y>0)
		incy=1;
	else if(delta_y==0)
		incy=0;  //Horizontal line
	else
	{
		incy=-1;
		delta_y=-delta_y;
	}
	if(delta_x>delta_y)
		distance=delta_x;         //Select the major increment axis
	else
		distance=delta_y;
	for(t=0;t<=distance+1;t++ )    //Line output
	{
		frame[BYTES_PIXEL*uRow + 800*BYTES_PIXEL*uCol] = color&0x0000ff;
		frame[BYTES_PIXEL*uRow + 800*BYTES_PIXEL*uCol + 1] = (color>>8)&0x0000ff;

		xerr+=delta_x ;
		yerr+=delta_y ;
		if(xerr>distance)
		{
			xerr-=distance;
			uRow+=incx;
		}
		if(yerr>distance)
		{
			yerr-=distance;
			uCol+=incy;
		}
	}

	//Flush the cache to update the data
	//Xil_DCacheFlush();
}

/**
  *****************************************************************************
  * @Function: draw a rectangle
  *
  * @Parameters: (x1,y1),(x2,y2): opposite corners of the rectangle
  *****************************************************************************
**/
void LCD_DrawRectangle(uint16_t x1, uint16_t y1, uint16_t x2, uint16_t y2, uint32_t color)
{
    LCD_DrawLine(x1, y1, x2, y1, color);
    LCD_DrawLine(x1, y1, x1, y2, color);
    LCD_DrawLine(x1, y2, x2, y2, color);
    LCD_DrawLine(x2, y1, x2, y2, color);
}

/**
  *****************************************************************************
  * @Function: show a character at a given position
  *
  * @Parameters: x,y: start coordinates
  * 		 	num:character to show:" "--->"~"
  * 		 	size:Font size 12/16/24/32
  * 			mode:Overlay (1) or non-overlay mode (0)
  *
  * @Sample:	LCD_ShowChar(200, 50,'A',16,1);//Show a character at (200,50)'A'
  *****************************************************************************
**/
void LCD_ShowChar(uint16_t x,uint16_t y,uint8_t num,uint8_t size,uint8_t mode)
{
    uint8_t temp,t1,t;
    uint16_t y0=y;
    uint8_t csize=(size/8+((size%8)?1:0))*(size/2);   //Number of bytes of one character bitmap in this font
    num=num-' ';//Offset value (the ASCII font starts at space, so subtract ' ' to index the glyph)
    for(t=0;t<csize;t++) {
        if(size==12)
            temp=asc2_1206[num][t];  //Use font 1206
        else if(size==16)
            temp=asc2_1608[num][t];  //Use font 1608
        else if(size==24)
            temp=asc2_2412[num][t];  //Use font 2412
        else if(size==32)
            temp=asc2_3216[num][t];  //Use font 3216
        else return;                 //Font not available
        for(t1=0;t1<8;t1++) {
            if(temp&0x80)
			{
            	frame[BYTES_PIXEL*x + 800*BYTES_PIXEL*y] = POINT_COLOR&0x0000ff;
            	frame[BYTES_PIXEL*x + 800*BYTES_PIXEL*y + 1] = (POINT_COLOR>>8)&0x0000ff;
			}
            else if(mode==0)
            {
				frame[BYTES_PIXEL*x + 800*BYTES_PIXEL*y] = BACK_COLOR&0x0000ff;
				frame[BYTES_PIXEL*x + 800*BYTES_PIXEL*y + 1] = (BACK_COLOR>>8)&0x0000ff;
            }
            temp<<=1;
            y++;
            if(y>=480)
                return;     //Out of range
            if((y-y0)==size) {
                y=y0;
                x++;
                if(x>=800)
                    return;  //Out of range
                break;
            }
        }
    }

    //Flush the cache to update the data
    //Xil_DCacheFlush();
}

/**
  *****************************************************************************
  * @Function: show a string
  *
  * @Input parameters: x,y: start coordinates
  * 		 width,height:area size
  * 		 size:Font size
  * 		 *p:string start address
  * 		 mode:Overlay (1) or non-overlay mode (0)
  *****************************************************************************
**/
void LCD_ShowString(uint16_t x,uint16_t y,uint16_t width,uint16_t height,uint8_t size,uint8_t mode,uint8_t *p)
{
    uint8_t x0=x;
    width+=x;
    height+=y;
    while((*p<='~')&&(*p>=' ')) {	//Check for an invalid character!
        if(x>=width) {
            x=x0;
            y+=size;
        }
        if(y>=height)
            break;//Exit
        LCD_ShowChar(x,y,*p,size,mode);
        x+=size/2;
        p++;
    }

}

/**
  *****************************************************************************
  * @Function: compute m^n
  *
  * @Parameters: m,n
  *
  * @Returns: m to the power n.
  *****************************************************************************
**/
uint32_t LCD_Pow(uint8_t m,uint8_t n)
{
    uint32_t result=1;
    while(n--)
        result*=m;
    return result;
}

/**
  *****************************************************************************
  * @Function: show a number, leading zeros hidden
  *
  * @Input parameters: x,y: start coordinates
  * 		 len:Length (number of digits to display)
  * 		 size:Font size
  * 		 color:colour
  * 		 num:Value (0~4294967295);
  *****************************************************************************
**/
void LCD_ShowNum(uint16_t x,uint16_t y,uint32_t num,uint8_t len,uint8_t size)
{
    uint8_t t,temp;
    uint8_t enshow=0;
    for(t=0;t<len;t++) {
       temp=(num/LCD_Pow(10,len-t-1))%10;
       if(enshow==0&&t<(len-1))
       {
            if(temp==0)
            {
                LCD_ShowChar(x+(size/2)*t,y,' ',size,0);
                continue;
            }else enshow=1;
       }
       LCD_ShowChar(x+(size/2)*t,y,temp+'0',size,0);
    }
}


/**
  *****************************************************************************
  * @Function: show a number, leading zeros shown or 0
  *
  * @Input parameters: x,y: start coordinates
  * 		 num:Value (0~999999999);
  * 		 len:Length (number of digits to display)
  * 		 size:Font size
  * 		 mode[7]:0,0: no padding; 1: pad with 0.
  * 		 mode[1]:0,num=0 Show 0; 1: hide when num=0
  * 		 [6:2]:Reserved
  * 		 mode[0]:0,non-overlay; 1: overlay.
  *****************************************************************************
**/
void LCD_ShowxNum(uint16_t x,uint16_t y,uint32_t num,uint8_t len,uint8_t size,uint8_t mode)
{
    uint8_t t,temp;
    uint8_t enshow=0;
    for(t=0;t<len;t++)
    {
       temp=(num/LCD_Pow(10,len-t-1))%10;
       if(enshow==0&&t<(len-1))
       {
            if(temp==0)
            {
                 if(mode&0X80)LCD_ShowChar(x+(size/2)*t,y,'0',size,mode&0X01);
                 else LCD_ShowChar(x+(size/2)*t,y,' ',size,mode&0X01);
                 continue;
            }else enshow=1;
       }
       if((mode&0X02)&&(!num))
    	   LCD_ShowChar(x+(size/2)*t,y,' ',size,mode&0X01);
       else
    	   LCD_ShowChar(x+(size/2)*t,y,temp+'0',size,mode&0X01);
    }
}

/**
  *****************************************************************************
  * @Function: show an image
  *
  * @Input parameters: x,y: start coordinates
  * 		 pic:pointer to the image array (the image header must be kept)
  *****************************************************************************
**/
void LCD_DisplayPic(uint16_t x, uint16_t y,uint8_t const *Pic)
{
	uint32_t width,height;
	uint32_t x_pos, y_pos;
	uint32_t Cnt = 0;

	width = (Pic[2]<<8) + Pic[3];//Read the image width
	height = (Pic[4]<<8) + Pic[5];//Read the image height

	for(y_pos=y;y_pos<y+height;y_pos++)
	{
		for(x_pos=x;x_pos<x+width;x_pos++)
		{
			frame[BYTES_PIXEL*x_pos + 800*BYTES_PIXEL*y_pos] =  Pic[Cnt + 8 + 1];
			frame[BYTES_PIXEL*x_pos + 800*BYTES_PIXEL*y_pos + 1] = Pic[Cnt + 8];
			Cnt+=BYTES_PIXEL;
		}
	}

	//Flush the cache to update the data
	LCD_Refresh();

}

