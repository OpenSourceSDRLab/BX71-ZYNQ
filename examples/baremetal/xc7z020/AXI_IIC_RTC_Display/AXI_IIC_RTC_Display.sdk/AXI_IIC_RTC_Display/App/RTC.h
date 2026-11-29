#ifndef APP_RTC_H_
#define APP_RTC_H_

#include "COMMON.h"

#define BASE_YEARS		2000				//Base year 2000

//Time struct, aligned one-to-one with RTC registers 2~8
typedef struct
{
	uint8_t second;	//second
	uint8_t minute;	//min
	uint8_t hour; 	//hour
	uint8_t day; 	//day
	uint8_t week; 	//weekday
	uint8_t month; 	//month
	uint8_t year; 	//year
} RTC_TypeDef;

void RTC_Init();
void RTC_Get_Time();
void Set_Clock(uint8_t hour,uint8_t min,uint8_t sec);
void Set_Date(uint16_t year,uint8_t month,uint8_t day,uint8_t week);
void Time_Seg_Code(RTC_TypeDef *Data,uint8_t *Buffer);
void Date_Seg_Code(RTC_TypeDef *Data,uint8_t *Buffer);

#endif /* APP_RTC_H_ */
