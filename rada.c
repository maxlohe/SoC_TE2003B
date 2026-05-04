#include "MKL25Z4.h"
#include <stdio.h>

/* ==========================================
 * DEFINICIONES DE PINES Y CONSTANTES
 * ========================================== */

// Pines del Motor a pasos (Puerto D)
#define IN1 (1<<0)   // PTD0
#define IN2 (1<<1)   // PTD1
#define IN3 (1<<2)   // PTD2
#define IN4 (1<<3)   // PTD3
#define PASOS_MAXIMOS 1024 // Aprox 180 grados para el 28BYJ-48

// Pines del Sensor Ultrasónico (Puerto A - según versión funcional)
#define TRIGGER  (1<<13)   // PTA13 - Trigger (GPIO)
#define ECHO     (1<<12)   // PTA12 - Echo (Entrada con divisor 2k/1k)

/* ==========================================
 * VARIABLES GLOBALES VOLÁTILES (Para Interrupciones)
 * ========================================== */
volatile int paso_actual = 0;
volatile int conteo_pasos = 0;
volatile int direccion = 1;     // 1 para adelante, -1 para atrás
volatile int medir_flag = 0;    // Bandera para avisar al main que debe medir

/* ==========================================
 * FUNCIONES DEL PUERTO SERIAL (UART0) - VERSIÓN FUNCIONAL 115200
 * ========================================== */
void UART0_init(void) {
    // 1. Habilitar relojes
    SIM->SCGC4 |= SIM_SCGC4_UART0_MASK;
    SIM->SCGC5 |= SIM_SCGC5_PORTA_MASK;

    // 2. Seleccionar fuente de reloj (FLL a 20.97 MHz approx)
    SIM->SOPT2 &= ~SIM_SOPT2_UART0SRC_MASK;
    SIM->SOPT2 |= SIM_SOPT2_UART0SRC(1);

    // 3. Configurar pines (PTA2 como ALT2 -> UART0_TX)
    PORTA->PCR[2] = PORT_PCR_MUX(2);

    // 4. Configurar Baud Rate a 115200
    // SBR = 20,971,520 / (115200 * 16) = 11.37 -> usamos 11 (0x0B)
    UART0->C2 = 0;           // Desactivar UART mientras configuramos
    UART0->BDH = 0x00;
    UART0->BDL = 0x0B;       // Valor ajustado para ~115200
    UART0->C4 = 0x0F;        // OSR = 16 (15 + 1)

    // 5. Limpieza y habilitación
    UART0->C1 = 0x00;        // 8-bit, sin paridad
    UART0->C2 = UART_C2_TE_MASK; // Habilitar Transmisor
}

void uart0_enviar_char(char c) {
    while(!(UART0->S1 & UART_S1_TDRE_MASK));
    UART0->D = c;
}

void uart0_enviar_string(char* str) {
    while(*str) {
        uart0_enviar_char(*str++);
    }
}

// Función para enviar enteros por UART
void uart0_enviar_int(int n) {
    if (n == 0) {
        uart0_enviar_char('0');
        return;
    }
    if (n < 0) {
        uart0_enviar_char('-');
        n = -n;
    }
    char buf[12];
    int i = 0;
    while (n > 0) {
        buf[i++] = '0' + (n % 10);
        n /= 10;
    }
    for (int j = i-1; j >= 0; j--) {
        uart0_enviar_char(buf[j]);
    }
}

/* ==========================================
 * MANEJADOR DE INTERRUPCIÓN DEL MOTOR (TIMER 0)
 * ========================================== */
void TPM0_IRQHandler(void) {
    // 1. Limpiar todos los pines del motor
    PTD->PCOR = (IN1 | IN2 | IN3 | IN4);

    // 2. Lógica de dirección y límites (Barrido)
    if (direccion == 1) {
        paso_actual = (paso_actual + 1) % 4;
        conteo_pasos++;
        if (conteo_pasos >= PASOS_MAXIMOS) direccion = -1; // Topó a 180°, regresa
    } else {
        paso_actual = (paso_actual - 1);
        if (paso_actual < 0) paso_actual = 3;
        conteo_pasos--;
        if (conteo_pasos <= 0) direccion = 1; // Topó a 0°, avanza
    }

    // 3. Activar el pin correspondiente
    switch(paso_actual) {
        case 0: PTD->PSOR = IN1; break;
        case 1: PTD->PSOR = IN2; break;
        case 2: PTD->PSOR = IN3; break;
        case 3: PTD->PSOR = IN4; break;
    }

    // 4. Levantar bandera de medición cada 11 pasos (aprox cada 2 grados)
    if (conteo_pasos % 11 == 0) {
        medir_flag = 1;
    }

    // 5. Limpiar la bandera de interrupción del Timer
    TPM0->STATUS |= TPM_STATUS_TOF_MASK;
}

/* ==========================================
 * FUNCIONES DEL MOTOR
 * ========================================== */
void motor_setup() {
    SIM->SCGC5 |= SIM_SCGC5_PORTD_MASK;

    PORTD->PCR[0] = PORT_PCR_MUX(1);
    PORTD->PCR[1] = PORT_PCR_MUX(1);
    PORTD->PCR[2] = PORT_PCR_MUX(1);
    PORTD->PCR[3] = PORT_PCR_MUX(1);

    PTD->PDDR |= (IN1 | IN2 | IN3 | IN4);

    SIM->SCGC6 |= SIM_SCGC6_TPM0_MASK;
    SIM->SOPT2 |= SIM_SOPT2_TPMSRC(1);

    TPM0->MOD = 1000 - 1; // Velocidad del motor
    TPM0->SC = TPM_SC_PS(7) | TPM_SC_TOIE_MASK;

    NVIC_ClearPendingIRQ(TPM0_IRQn);
    NVIC_EnableIRQ(TPM0_IRQn);

    TPM0->SC |= TPM_SC_CMOD(1);
}

/* ==========================================
 * FUNCIONES DEL SENSOR ULTRASÓNICO (VERSIÓN FUNCIONAL)
 * ========================================== */
void ultrasonico_setup() {
    SIM->SCGC5 |= SIM_SCGC5_PORTA_MASK;  // Habilitar reloj para Puerto A

    // TRIGGER: GPIO normal
    PORTA->PCR[13] = PORT_PCR_MUX(1);
    PTA->PDDR |= TRIGGER;
    PTA->PCOR = TRIGGER;

    // ECHO: Entrada con divisor 2k/1k (configuración que funciona)
    PORTA->PCR[12] = PORT_PCR_MUX(1);
    PTA->PDDR &= ~ECHO;
}

void delay_us(int us) {
    int count = us * 5;  // Calibración según versión funcional
    while(count--) __asm("nop");
}

void delay_ms(int ms) {
    for(int i = 0; i < ms; i++)
        for(int j = 0; j < 7000; j++) {}
}

void enviar_trigger() {
    PTA->PCOR = TRIGGER;
    delay_us(5);
    PTA->PSOR = TRIGGER;
    delay_us(10);
    PTA->PCOR = TRIGGER;
}

int leer_echo() {
    return (PTA->PDIR & ECHO) ? 1 : 0;
}

int medir_distancia() {
    enviar_trigger();

    // Esperar Echo HIGH
    uint32_t timeout_alto = 0;
    while (!leer_echo()) {
        if (++timeout_alto > 500000) {
            return -1;  // Timeout sin eco
        }
    }

    // Medir duración del pulso HIGH
    uint32_t duracion_raw = 0;
    while (leer_echo()) {
        duracion_raw++;
        if (duracion_raw > 30000) {
            return -2;  // Pulso demasiado largo
        }
    }

    // Convertir a cm (fórmula calibrada: 295 raw = 10 cm)
    // distancia = (duracion_raw * 2) / 59
    int distancia = (duracion_raw * 2) / 59;

    return distancia;
}

/* ==========================================
 * FUNCIÓN PRINCIPAL
 * ========================================== */
int main(void) {
    // Inicializar hardware
    UART0_init();        // UART a 115200 baudios
    motor_setup();
    ultrasonico_setup();

    // Pequeña pausa para estabilización
    delay_ms(2000);

    int distancia = 0;
    int angulo = 0;

    uart0_enviar_string("\r\n=== RADAR INICIADO ===\r\n");
    uart0_enviar_string("Sensor HC-SR04 calibrado: 295 raw = 10 cm\r\n");
    uart0_enviar_string("Formula: distancia = (raw * 2) / 59\r\n");
    uart0_enviar_string("Formato: angulo,distancia(cm)\r\n\r\n");

    while(1) {
        if (medir_flag) {
            medir_flag = 0; // Limpiar bandera

            distancia = medir_distancia();

            // Calcular el ángulo (Regla de 3)
            angulo = (conteo_pasos * 180) / PASOS_MAXIMOS;

            // Enviar por serial si la lectura es válida (distancia entre 2 y 400 cm)
            if (distancia >= 2 && distancia <= 400) {
                // Formato: Angulo,Distancia
                uart0_enviar_int(angulo);
                uart0_enviar_char(',');
                uart0_enviar_int(distancia);
                uart0_enviar_string("\r\n");
            }
            else if (distancia < 0) {
                // Error de medición
                uart0_enviar_int(angulo);
                uart0_enviar_string(",ERROR\r\n");
            }
        }
    }
}
