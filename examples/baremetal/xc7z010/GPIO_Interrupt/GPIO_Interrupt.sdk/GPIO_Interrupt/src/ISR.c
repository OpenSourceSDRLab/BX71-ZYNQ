/**
  *****************************************************************************
  * 					Holds the user interrupt handlers so they are managed in one place
  *****************************************************************************
  *
  * @File   : ISR.c
  * @Version: V0.5
  * @Date   : 2022 / 06 / 01
  *
  *****************************************************************************
**/

#include "ISR.h"
volatile uint32_t Key_Int_Num = 0;//Key interrupt ID
volatile uint32_t Key_Cnt0 = 0,Key_Cnt1 = 0;//Key count

/**
  *****************************************************
  * @brief	Private timer interrupt handler
  * @tag	This function handles the private timer interrupt; add user code inside
  *****************************************************
**/
void ScuTimer_IRQ_Handler(void *CallBackRef)
{
	/* ↓↓↓User processing↓↓↓ */


	/* ↑↑↑Finish processing↑↑↑ */
    XScuTimer_ClearInterruptStatus(&ScuTimer);
}

void PS_GPIO_IRQ_Handler(void *CallBackRef, uint32_t Bank, uint32_t Status)
{
    //PS_KEY is MIO47; Bank 0 has 32 IOs, 15 = 47-32
	//((uint32_t)1 << 15)) shift left by 15 to check the MIO47 interrupt
    if(Status & ((uint32_t)1 << 15)) {
        TTC_Tick_Start(&TTC0_1_Timer);//Start the timer, delay 10ms
        Key_Int_Num |= 1;
    }
}

//GPIO interrupt handler, entered on any level change on GPIO channel 0
void AXI_GPIO_IRQ_Handler(void *CallbackRef)
{
    uint32_t Key_Int_State;

    //Find which bit raised the interrupt
    Key_Int_State = XGpio_InterruptGetStatus(&AXI_GPIO0);

    /* ↓↓↓User processing↓↓↓ */
        if(Key_Int_State & (1<<KEY_S1)) {

                //Key debounce: start TTC0_1 counting
                TTC_Tick_Start(&TTC0_1_Timer);
                Key_Int_Num |= 2;
        }
    /* ↑↑↑Finish processing↑↑↑ */

    //Clear the interrupt flag
    XGpio_InterruptClear(&AXI_GPIO0, XGPIO_IR_CH1_MASK);
}

//TTC0 counter 1 interrupt handler
void TTC0_1_IRQ_Handler(void *CallBackRef)
{
    uint32_t StatusEvent;
    /* ↓↓↓User processing↓↓↓ */
        uint32_t Key_State;

        //Stop TTC0_1 counting
        TTC_Tick_Stop(&TTC0_1_Timer);

        if(Key_Int_Num & 1) {
            //Check the keys
            Key_State = XGpioPs_ReadPin(&GpioPs, PS_KEY);
            if(!Key_State) {//Low means pressed
                Key_Cnt0++;
                LOGW("PS Key Press!\n");
                LOGW("Cnt0: %lu\n",Key_Cnt0);

            } else if(Key_State) {//High level means released
                LOGW("PS Key Release!\n");
            }
            Key_Int_Num ^= 1;
        }

        if(Key_Int_Num & 2) {
            //Read key S1
            Key_State = AXI_GPIO_GetPin(&AXI_GPIO0,XGPIO_IR_CH1_MASK,0);
            if(!Key_State) {//Low means pressed
                Key_Cnt1++;
                LOGW("AXI Key Press!\n");
                LOGW("Cnt1: %lu\n",Key_Cnt1);
            } else if(Key_State){
                LOGW("AXI Key Release!\n");
            }
            Key_Int_Num ^= 2;
        }

    /* ↑↑↑Finish processing↑↑↑ */
    StatusEvent = XTtcPs_GetInterruptStatus(&TTC0_1_Timer);
    XTtcPs_ClearInterruptStatus(&TTC0_1_Timer, StatusEvent);
}
