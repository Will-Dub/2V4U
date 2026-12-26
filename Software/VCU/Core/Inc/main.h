/* USER CODE BEGIN Header */
/**
  ******************************************************************************
  * @file           : main.h
  * @brief          : Header for main.c file.
  *                   This file contains the common defines of the application.
  ******************************************************************************
  * @attention
  *
  * Copyright (c) 2026 STMicroelectronics.
  * All rights reserved.
  *
  * This software is licensed under terms that can be found in the LICENSE file
  * in the root directory of this software component.
  * If no LICENSE file comes with this software, it is provided AS-IS.
  *
  ******************************************************************************
  */
/* USER CODE END Header */

/* Define to prevent recursive inclusion -------------------------------------*/
#ifndef __MAIN_H
#define __MAIN_H

#ifdef __cplusplus
extern "C" {
#endif

/* Includes ------------------------------------------------------------------*/
#include "stm32g4xx_hal.h"

#include "stm32g4xx_nucleo.h"

/* Private includes ----------------------------------------------------------*/
/* USER CODE BEGIN Includes */

/* USER CODE END Includes */

/* Exported types ------------------------------------------------------------*/
/* USER CODE BEGIN ET */

/* USER CODE END ET */

/* Exported constants --------------------------------------------------------*/
/* USER CODE BEGIN EC */

/* USER CODE END EC */

/* Exported macro ------------------------------------------------------------*/
/* USER CODE BEGIN EM */

/* USER CODE END EM */

/* Exported functions prototypes ---------------------------------------------*/
void Error_Handler(void);

/* USER CODE BEGIN EFP */

/* USER CODE END EFP */

/* Private defines -----------------------------------------------------------*/
#define BTN_BOARD_Pin GPIO_PIN_13
#define BTN_BOARD_GPIO_Port GPIOC
#define RCC_OSC32_OUT_Pin GPIO_PIN_14
#define RCC_OSC32_OUT_GPIO_Port GPIOC
#define RCC_OSC32_OUTC15_Pin GPIO_PIN_15
#define RCC_OSC32_OUTC15_GPIO_Port GPIOC
#define RCC_OSC_IN_Pin GPIO_PIN_0
#define RCC_OSC_IN_GPIO_Port GPIOF
#define RCC_OSC_OUT_Pin GPIO_PIN_1
#define RCC_OSC_OUT_GPIO_Port GPIOF
#define THROTTLE_ADC_Pin GPIO_PIN_0
#define THROTTLE_ADC_GPIO_Port GPIOA
#define SW_BRAKE_Pin GPIO_PIN_1
#define SW_BRAKE_GPIO_Port GPIOA
#define LED_BOARD_Pin GPIO_PIN_5
#define LED_BOARD_GPIO_Port GPIOA
#define BUZZER_Pin GPIO_PIN_0
#define BUZZER_GPIO_Port GPIOB
#define MOSFET_CONTACTOR_GATE_Pin GPIO_PIN_1
#define MOSFET_CONTACTOR_GATE_GPIO_Port GPIOB
#define MOSFET_PRECHARGE_GATE_Pin GPIO_PIN_2
#define MOSFET_PRECHARGE_GATE_GPIO_Port GPIOB
#define IMU_INT_Pin GPIO_PIN_11
#define IMU_INT_GPIO_Port GPIOB
#define IMU_INT_EXTI_IRQn EXTI15_10_IRQn
#define SPI2_IMU_NCS_Pin GPIO_PIN_12
#define SPI2_IMU_NCS_GPIO_Port GPIOB
#define SW_KEY_Pin GPIO_PIN_8
#define SW_KEY_GPIO_Port GPIOA
#define RPI_TX_Pin GPIO_PIN_9
#define RPI_TX_GPIO_Port GPIOA
#define RPI_RX_Pin GPIO_PIN_10
#define RPI_RX_GPIO_Port GPIOA
#define CAN_RX_Pin GPIO_PIN_11
#define CAN_RX_GPIO_Port GPIOA
#define CAN_TX_Pin GPIO_PIN_12
#define CAN_TX_GPIO_Port GPIOA
#define T_SWDIO_Pin GPIO_PIN_13
#define T_SWDIO_GPIO_Port GPIOA
#define T_SWCLK_Pin GPIO_PIN_14
#define T_SWCLK_GPIO_Port GPIOA
#define SW_DIRECTION_Pin GPIO_PIN_15
#define SW_DIRECTION_GPIO_Port GPIOA
#define BMS_TX_Pin GPIO_PIN_10
#define BMS_TX_GPIO_Port GPIOC
#define BMS_RX_Pin GPIO_PIN_11
#define BMS_RX_GPIO_Port GPIOC
#define LED_SW_START_Pin GPIO_PIN_12
#define LED_SW_START_GPIO_Port GPIOC
#define SW_START_Pin GPIO_PIN_2
#define SW_START_GPIO_Port GPIOD
#define T_SWO_Pin GPIO_PIN_3
#define T_SWO_GPIO_Port GPIOB
#define SW_PUSH_EMERGENCY_Pin GPIO_PIN_7
#define SW_PUSH_EMERGENCY_GPIO_Port GPIOB

/* USER CODE BEGIN Private defines */

/* USER CODE END Private defines */

#ifdef __cplusplus
}
#endif

#endif /* __MAIN_H */
