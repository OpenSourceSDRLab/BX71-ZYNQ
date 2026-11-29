#include "COMMON.h"


int main(void)
{
	uint32_t Tick_Cnt = 0;

	//Initialise the general interrupt controller
	ScuGic_Init();

	//Initialise the private timer to fire every 1s
	ScuTimer_Int_Init(1000000);

	while(1) {
		//Tick The flag is controlled by the private timer interrupt; the service routine is in ISR.c
		if(Tick_Flag) {
			Tick_Flag = 0;

			//Print the Tick_Cnt count
			printf("Tick Cnt: %lu\n", Tick_Cnt);

			//Tick_Cnt Range 0~59
			if(Tick_Cnt >= 59)
				Tick_Cnt = 0;
			else
				Tick_Cnt++;
		}
	}

	return 0;
}
