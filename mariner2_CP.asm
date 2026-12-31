; ****************************************************************************
; VIAJE A VENUS EN 8 BITS. ELEGÍA EN 4 CANTOS DE LÓGICA DISCRETA - MARINER 2 (VENUS, 1962)
; Autor conceptual y poemas: Aimar Rollán-González
; Picado de código y comentarios: IA generativa (Gemini) bajo dirección humana (Human in the loop)
; Abstract: Obra de arte conceptual y Code Poetry por la Mariner 2: reconstrucción
; en microcontrolador de 8 bits del viaje y su lógica discreta. Ejercicio pedagógico,
; también elegíaco por el PIC16F84A y el lenguaje ensamblador.
; Keywords: Code Poetry, Conceptual Art, executable oddities, PIC16F84A, Assembly, NASA, Venus
; Repo: https://github.com/Aimarus22/mariner2-cp
; Licencia: CC-BY-NC-ND 4.0 (ver LICENSE.md)
; Aviso: Obra de arte conceptual ofrecida "tal cual" (as-is), sin garantías técnicas.
; ****************************************************************************
;
; ============================================================================
; CODEBOOK DE HARDWARE :: PIC16F84A (PDIP-18) -> MARINER 2 (VENUS, 1962)
; Referencia técnica: Microchip PIC16F84A Data Sheet (DS35007A, 1998)
; ============================================================================
;
; DIAGRAMA DE ENCAPSULADO PDIP-18
; ---------------------------------------------------------------------------
; .-------U-------.
; Rayo Cósmico (IN) <->| 1 RA2  RA1 18   |<-> Orden GO Goldstone (IN)
; Acelerómetro (IN) <->| 2 RA3  RA0 17   |<-> Sensor Solar LDR (IN)
; Limbo Venus (IN)  <->| 3 RA4  OSC1 16  |<-- Cristal 4 MHz + C1 (22-30 pF)
; Reset / Vpp (IN)  -->| 4 MCLR OSC2 15  |--> Cristal 4 MHz + C2 (22-30 pF)
; Masa / GND (PWR)  ---| 5 Vss  Vdd 14   |--- Alimentación (+4,5V..+5,0V)
; LED Paneles (OUT) <->| 6 RB0  RB7 13   |<-> Piezo 8,33 bps / ICSP PGD
; LED Actitud (OUT) <->| 7 RB1  RB6 12   |<-> LED Escudo TMR / ICSP PGC
; LED Tierra (OUT)  <->| 8 RB2  RB5 11   |<-> LED Radiómetro Venus (OUT)
; LED Giros (OUT)   <->| 9 RB3  RB4 10   |<-> LED Motor Hidracina (OUT)
; '---------------'
;
; 1. CODEBOOK COMPLETO DE LOS 18 PINES DEL PIC16F84A (DS35007A, Tabla 1-1)
; ---------------------------------------------------------------------------
; Pin | Nombre | Tipo | Buffer | Función datasheet y rol en Mariner 2
; ----+-------------+------+---------+---------------------------------------
; 1 | RA2 | I/O | TTL | PORTA<2>. IN: Pulsador "Rayo Cósmico"
; | | | | (activo a 0; corrompe BANCO_B del TMR).
; 2 | RA3 | I/O | TTL | PORTA<3>. IN: Acelerómetro Delta-V
; | | | | (flanco de bajada = +0,03 m/s).
; 3 | RA4/T0CKI | I/O | ST | PORTA<4> / reloj externo TMR0. Salida
; | | | | open-drain (sin diodo a VDD, máx 8,5V).
; | | | | IN: Radiómetro IR/NTC de Venus (aprove-
; | | | | cha histéresis Schmitt Trigger).
; 4 | /MCLR | I/P | ST | Master Clear (reset activo a 0) y Vpp
; | | | | de programación (máx 14 V). Unir a VDD
; | | | | con R = 10 kOhm (<40 kOhm; fuga 5 uA).
; | | | | Si hay pulsador reset, serie 100 Ohm.
; 5 | Vss | PWR | --- | Referencia de masa (0 V). Máx 150 mA.
; 6 | RB0/INT | I/O | TTL/ST* | PORTB<0> / interrupción externa INT.
; | | | | OUT: LED amarillo Paneles Solares.
; 7 | RB1 | I/O | TTL | PORTB<1>. OUT: LED verde Actitud/Sol.
; 8 | RB2 | I/O | TTL | PORTB<2>. OUT: LED azul Antena Tierra.
; 9 | RB3 | I/O | TTL | PORTB<3>. OUT: LED amarillo Giroscopios.
; 10 | RB4 | I/O | TTL | PORTB<4> (Int-on-Change RBIF).
; | | | | OUT: LED rojo Motor Hidracina (225 N).
; 11 | RB5 | I/O | TTL | PORTB<5> (Int-on-Change RBIF).
; | | | | OUT: LED naranja Radiómetro Venus.
; 12 | RB6 | I/O | TTL/ST* | PORTB<6> (RBIF) / Reloj ICSP (PGC).
; | | | | OUT: LED Escudo TMR (desconectar en ICSP).
; 13 | RB7 | I/O | TTL/ST* | PORTB<7> (RBIF) / Datos ICSP (PGD).
; | | | | OUT: Piezo FSK 8,33 bps (aislar en ICSP).
; 14 | Vdd | PWR | --- | Alimentación positiva: 4,0-5,5 V (-04),
; | | | | 4,5-5,5 V (-20) o 2,0-5,5 V (16LF84A).
; | | | | Colocar 100 nF cerámico junto al pin.
; 15 | OSC2/CLKOUT | O | --- | Salida del oscilador de cristal XT.
; | | | | En modo RC saca Fosc/4 (CLKOUT).
; 16 | OSC1/CLKIN | I | CMOS/ST*| Entrada del cristal paralelo de 4 MHz
; | | | | (C1 = C2 = 22-30 pF a Vss, Tabla 6-2).
; 17 | RA0 | I/O | TTL | PORTA<0>. IN: Sensor Solar (LDR a Vss
; | | | | + 10 kOhm a Vdd; luz -> nivel bajo 0).
; 18 | RA1 | I/O | TTL | PORTA<1>. IN: Comando GO de Goldstone
; | | | | (pulsador a Vss + pull-up 10 kOhm).
;
; (*ST en RB0 como INT, en RB6/RB7 en ICSP y en OSC1 en modo RC).
;
; 2. ESPECIFICACIONES DEL CIRCUITO MARINER 2 Y PRESUPUESTO ELÉCTRICO (5 V)
; ---------------------------------------------------------------------------
; - Núcleo: 1024 palabras Flash (14 bits), 68 B RAM (0Ch-4Fh), 64 B EEPROM
; (>40 años retención), pila hardware 8 niveles, 35 instrucciones.
; - Reloj: Cristal paralelo 4,000 MHz (XT) -> Tcy = 4/Fosc = 1,000 us.
; - Arranque: PWRTE activo (72 ms) + OST (1024 Tosc = 256 us). WDT apagado.
; - Entradas: PORTA (TRISA = 0x1F) sin pull-ups internos -> usar 10 kOhm ext.
; Umbrales a 5 V: TTL (VIL<=0,8V, VIH>=2,0V); ST en RA4 (1V/4V).
; - Salidas: PORTB (TRISB = 0x00, /RBPU = 1). Resistencias LED = 470 Ohm
; -> ~6,4 mA/pin (<20 mA máx source); total PORTB ~47 mA (<100 mA).
; - Seguridad: Escrituras vía registro espejo PORTB_IMG (evita bug RMW).
; - Placa: Haiku oculto en EEPROM (0x01..0x33, peso 0 en hardware y Flash).
; Celda 0x00 virgen (0xFF) hasta que Venus estampa 'V' (0x56).
; - Reposo: SLEEP con PORTB = 0x00 -> consumo típico IPD ~1 uA (DS35007A).
; ============================================================================
;
; =============================================================================
; ELEGÍA INSTRUCCIONAL :: MARINER 2 (VENUS, 1962) EN UN PIC16F84A
; Treinta y cinco instrucciones para despedir la era de la lógica discreta
; =============================================================================
;
; La odisea hacia el Lucero del Alba
; sucedió en 1962.
; Lucifer primero nos entregó el fuego
; a través de un rayo certero.
; En cuanto nuestra tecnología fue suficiente,
; fuimos a visitar su hogar.
; Venus lo llamaban algunos.
; Así lo llamamos de forma popular.
;
; Odisea magna, sin duda,
; hasta tal planeta viajar
; sin un solo circuito integrado,
; gobernado a fuerza de transistores,
; diodos, ferrita y un cuarzo latiendo.
;
; Cerebro soldado a mano,
; kilos de peso y decenas de miles de dólares
; para hacer realidad un sueño:
; pisar o rozar otro planeta hermano.
;
; Hoy cualquier lavadora es más avanzada que aquella sonda.
; La tecnología avanza; no lo parece a escala, pero lo hace.
; Hoy costaría céntimos programar un chip
; y empacarlo en placa ligera.
;
; Pero nadie se piense que es fácil
; enviar algo allende la atmósfera
; ni aun con tecnología puntera.
;
; Lógica discreta sigue siendo el asunto...
; Unos y ceros bien ensamblados.
;
; Y el PIC instruccional por antonomasia,
; dispuesto a simular aquella expedición venusina
; cual huevo de Colón en apresto
; y con pecación de presentismo.
;
; Pero la poesía supera al código,
; en lo literal y en lo figurado.
; Nada supera la experiencia analógica 
; que vivió la sonda Mariner 2
; y su transmisión vía ondas de radio.
; 
;
; Ensamblar: gpasm -p 16f84a mariner2_CP.asm
; =============================================================================

        LIST P=16F84A
        #include <p16f84a.inc>
        ERRORLEVEL -302 ; Silencia avisos de acceso al Banco 1

; --- Palabra de Configuración (dirección 2007h -> 0x3FF1, DS35007A Fig. 6-1) -
; _CP_OFF (bits 13:4 = 1): memoria abierta; la ciencia no guarda secretos.
; _PWRTE_ON (bit 3 = 0): 72 ms de pausa al nacer, mientras sube VDD.
; _WDT_OFF (bit 2 = 0): sin perro guardián; dejaremos dormir a la nave.
; _XT_OSC (bits 1:0 = 01): cristal paralelo de 4 MHz + OST (1024 Tosc).
        __CONFIG _CP_OFF & _PWRTE_ON & _WDT_OFF & _XT_OSC


; =============================================================================
; CANTO I :: EL CORAZÓN DE CUARZO, LOS BANCOS Y LA FERRITA
; ---------------------------------------------------------------------------
; En el PIC16F84A el tiempo nace partiendo el cristal en cuatro (Tcy = 1 us).
; Cargamos TMR0 en 131 con preescaler 1:64: son 125 pasos de 64 us, más dos
; ciclos de inhibición al escribir TMR0 (Secc. 4.1) = 8.002 us por latido.
; Ciento veinticinco latidos engendran un segundo en el vacío interplanetario.
; =============================================================================

; --- Salidas discretas en PORTB (relés de 1962 reflejados en PORTB_IMG) ---
BIT_PANELES EQU 0 ; RB0 (pin 6) : pirotécnicos y alas
BIT_SOL EQU 1 ; RB1 (pin 7) : actitud / Sol fijado
BIT_TIERRA EQU 2 ; RB2 (pin 8) : antena parabólica 3 W
BIT_GIROS EQU 3 ; RB3 (pin 9) : ruedas de inercia
BIT_MOTOR EQU 4 ; RB4 (pin 10): hidracina (225 N)
BIT_RADIO EQU 5 ; RB5 (pin 11): radiómetro IR/microond.
BIT_TMR_OK EQU 6 ; RB6 (pin 12): escudo TMR activado
BIT_PIEZO EQU 7 ; RB7 (pin 13): portadora a 8,33 bps

; --- Entradas de sensores en PORTA (activas a nivel BAJO = 0 V) ---
IN_SOL EQU 0 ; RA0 (pin 17): LDR solar (TTL)
IN_GO EQU 1 ; RA1 (pin 18): orden GO Goldstone
IN_RAYO EQU 2 ; RA2 (pin 1) : protón / rayo cósmico
IN_ACEL EQU 3 ; RA3 (pin 2) : acelerómetro 0,03 m/s
IN_VENUS EQU 4 ; RA4 (pin 3) : NTC Venus (Schmitt Tr.)

; --- Constantes de vuelo y telemetría ---
TMR0_8MS EQU D'131' ; 256 - 131 = 125 cuentas x 64 us
TICKS_1SEG EQU D'125' ; 125 x 8 ms = 1,00 s de misión
T_PANELES EQU D'44' ; L + 44 min (escala 1 s = 1 min)
T_SOL EQU D'60' ; L + 60 min: búsqueda del Sol
PULSOS_DELTAV EQU D'10' ; 10 pulsos en mesa (1039 en vuelo)
DATO_VENUS EQU 0x56 ; 'V' de Venus (425 °C bajo nubes)
EE_DIR_VENUS EQU 0x00 ; Celda 0 de la EEPROM (>40 años)

; --- Mapa de los 68 bytes de RAM estática (0x0C..0x4F, espejo Banco 0/1) ---
        CBLOCK 0x0C
            PORTB_IMG ; Sombra de PORTB: cura el bug RMW
            SEG_MISION ; Contador mudo desde Cabo Cañaveral
            CNT_8MS ; Divisor de 125 ticks -> 1 segundo
            BANCO_A ; Ferrita A: primera copia del rumbo
            BANCO_B ; Ferrita B: expuesta al viento solar
            BANCO_C ; Ferrita C: tercera voz del acuerdo
            TMR_TMP ; Registro puente de votación booleana
            META_DV ; Pulsos votados por mayoría de puertas
            PULSOS_DV ; Muescas contadas del acelerómetro
            DATO_TX ; Palabra de 8 bits hacia la Tierra
            CNT_BITS ; Índice de 8 bits a 8,333 bps
            CNT_TONO ; Semiperiodos del tono FSK audible
            DLY_CNT ; Bucle fino (4N+4 us; semiper. 4N+12)
        ENDC

; --- Vector de Reset (0000h, Secc. 2.1): aquí despierta la sonda ---
        ORG 0x000
        GOTO INICIO ; Saltar sobre el vector de interrupción

; --- Vector de Interrupción (0004h): mudo, pues gobernamos por escrutinio ---
        ORG 0x004
        RETFIE

; --- Inicialización de hardware (Secc. 2.2 y 3.1-3.2 del datasheet) ---
        ORG 0x005
INICIO:
        ; Mantener IRP=0 y RP1=0 (Nota 1, p. 8); RP0=0 selecciona Banco 0.
        BCF STATUS, RP0 ; Banco 0 (00h..7Fh): puertos y RAM
        CLRF INTCON ; Todas las interrupciones en calma
        CLRF PORTB_IMG ; Todo apagado en la sombra
        CLRF PORTB ; Limpiar latch antes de abrir TRISB
        CLRF SEG_MISION ; Reloj a cero en la rampa de agosto

        BSF STATUS, RP0 ; Banco 1 (80h..FFh): TRIS y OPTION
        MOVLW B'00011111' ; 1 = entrada (alta impedancia)
        MOVWF TRISA ; RA0..RA4 escuchan el universo
        CLRF TRISB ; 0 = salida CMOS (RB0..RB7 mandan)

        ; OPTION_REG (81h, Fig. 2-1 p. 9) = B'10000101' (0x85):
        ; bit7 RBPU = 1 : pull-ups de PORTB apagados (son salidas)
        ; bit5 T0CS = 0 : TMR0 cuenta ciclos internos (Fosc/4 = 1 MHz)
        ; bit3 PSA = 0 : el preescaler pertenece a TMR0 (no al WDT)
        ; bit2:0 = 101 : relación 1:64 -> 64 us por incremento de TMR0
        MOVLW B'10000101'
        MOVWF OPTION_REG
        BCF STATUS, RP0 ; Regreso al Banco 0 para volar


; =============================================================================
; CANTO II :: EL DESPERTAR EN EL VACÍO (27 DE AGOSTO DE 1962)
; ---------------------------------------------------------------------------
; El Atlas-Agena la abandona girando como una semilla de metal en la noche.
; Sin sistema operativo ni algoritmo elegante: solo TMR0 descontando el cielo
; hasta que la bandera Z confirma el minuto 44 (alas) y el minuto 60 (Sol).
; =============================================================================

FASE_LANZAMIENTO:
        CALL ESPERAR_1_SEG ; Un segundo tallado en cuarzo
        INCF SEG_MISION, F ; Avanza el reloj del exilio

        ; Comparación sin resta destructiva: XORLW deja Z=1 si son iguales
        MOVF SEG_MISION, W
        XORLW T_PANELES ; ¿Llegamos a L + 44?
        BTFSS STATUS, Z ; Si Z=1, dispara los pirotécnicos
        GOTO COMPROBAR_SOL

        BSF PORTB_IMG, BIT_PANELES ; Corta los pernos; abre el oro solar
        CALL VOLCAR_PORTB ; Escribe PORTB sin riesgo RMW

COMPROBAR_SOL:
        MOVF SEG_MISION, W
        XORLW T_SOL ; ¿Llegamos a L + 60?
        BTFSS STATUS, Z ; Aún no: sigue contando en silencio
        GOTO FASE_LANZAMIENTO

BUSCAR_SOL:
        ; Válvulas de nitrógeno parpadeando hasta que la LDR (RA0) vea la luz
        MOVLW (1 << BIT_SOL)
        XORWF PORTB_IMG, F ; Conmuta en RAM, jamás en el pin
        CALL VOLCAR_PORTB
        CALL ESPERAR_1_SEG
        BTFSC PORTA, IN_SOL ; ¿Cayó RA0 a 0 V bajo tu linterna?
        GOTO BUSCAR_SOL ; Sigue girando a ciegas en lo oscuro

        BSF PORTB_IMG, BIT_SOL ; Sol fijado: fin del vértigo inicial
        BSF PORTB_IMG, BIT_TIERRA ; Parábola de 3 W apuntando a casa
        CALL VOLCAR_PORTB


; =============================================================================
; CANTO III :: LA PALABRA DE GOLDSTONE Y EL ESCUDO TMR (4 SEPTIEMBRE 1962)
; ---------------------------------------------------------------------------
; Desde el desierto de Mojave viaja la corrección de tiro grabada por triple.
; Si pulsas RA2 simularás un rayo cósmico volcando BANCO_B. Cuando llegue GO,
; nueve instrucciones de álgebra booleana —(A&B)|(B&C)|(A&C)— salvarán
; el rumbo a Venus sin un solo salto condicional.
; =============================================================================

        ; Grabar la meta de pulsos de acelerómetro en los tres bancos
        MOVLW PULSOS_DELTAV
        MOVWF BANCO_A
        MOVWF BANCO_B
        MOVWF BANCO_C

ESPERAR_GOLDSTONE:
        BTFSS PORTA, IN_RAYO ; ¿Impactó un protón solar en RA2?
        CALL GOLPE_RAYO_COSMICO ; Corrompe BANCO_B y enciende RB6

        BTFSC PORTA, IN_GO ; ¿Llegó la orden GO en RA1 (=0)?
        GOTO ESPERAR_GOLDSTONE

        ; Soltar la mano de la Tierra y despertar las ruedas de inercia
        BCF PORTB_IMG, BIT_TIERRA ; Antena apartada de la llama
        BSF PORTB_IMG, BIT_GIROS ; Giroscopios guardando el ángulo
        CALL VOLCAR_PORTB
        CALL ESPERAR_1_SEG

        ; Votación por mayoría TMR: la verdad de dos vence al error de uno
        CALL VOTAR_TMR ; Devuelve en W el valor intacto
        MOVWF META_DV
        CLRF PULSOS_DV

        ; Encender 225 newtons de hidracina y contar muescas de 0,03 m/s
        BSF PORTB_IMG, BIT_MOTOR
        CALL VOLCAR_PORTB

CONTAR_DELTAV:
        BTFSC PORTA, IN_ACEL ; Espera flanco de bajada en RA3
        GOTO CONTAR_DELTAV
        CALL ESPERAR_8MS ; 16 ms antirrebote al pulsar
        CALL ESPERAR_8MS

SOLTAR_ACEL:
        BTFSS PORTA, IN_ACEL ; Espera a que el muelle vuelva a 1
        GOTO SOLTAR_ACEL
        CALL ESPERAR_8MS ; 16 ms antirrebote al soltar
        CALL ESPERAR_8MS

        INCF PULSOS_DV, F ; Tres centímetros por segundo ganados
        MOVF META_DV, W
        XORWF PULSOS_DV, W ; ¿Alcanzamos la velocidad exacta?
        BTFSS STATUS, Z
        GOTO CONTAR_DELTAV ; Un latido más de fuego en el vacío

        ; Corte limpio de hidracina y regreso al punto azul
        BCF PORTB_IMG, BIT_MOTOR
        BCF PORTB_IMG, BIT_GIROS
        BSF PORTB_IMG, BIT_TIERRA
        CALL VOLCAR_PORTB


; =============================================================================
; CANTO IV :: EL ESPEJO DE VENUS, LA EEPROM ETERNA Y EL SUEÑO (14 DIC 1962)
; ---------------------------------------------------------------------------
; El radiómetro barre nervioso buscando el limbo blanco en la entrada RA4
; (cuyo Schmitt Trigger corta el ruido con precisión de bisturí).
; Al tocar Venus: 1) estampa 'V' (0x56) en la celda 0x00 de la EEPROM, justo
; delante del haiku oculto; 2) canta 'V' a 8,333 bps exactos (120 ms/bit);
; 3) apaga sus luces y entra en SLEEP (~1 uA), orbitando el Sol en silencio.
; =============================================================================

BARRIDO_RAPIDO:
        MOVLW (1 << BIT_RADIO) ; Destello veloz buscando el planeta
        XORWF PORTB_IMG, F
        CALL VOLCAR_PORTB
        CALL ESPERAR_8MS
        CALL ESPERAR_8MS
        CALL ESPERAR_8MS
        CALL ESPERAR_8MS
        CALL ESPERAR_8MS ; ~40 ms por paso de barrido
        BTFSC PORTA, IN_VENUS ; ¿Cruzó la NTC el umbral de RA4?
        GOTO BARRIDO_RAPIDO

        ; Limbo adquirido: barrido lento fijo y sello en la placa EEPROM
        BSF PORTB_IMG, BIT_RADIO
        CALL VOLCAR_PORTB
        CALL GRABAR_MEMORIA_VENUS ; Estampa 0x56 ('V') delante del haiku

        ; El mito de las selvas muere a 8,333 bits por segundo exactos
        MOVLW DATO_VENUS
        CALL TRANSMITIR_8_33_BPS

        ; 3 de enero de 1963: silencio total. PORTB=0 evita fugas en SLEEP
        CLRF PORTB_IMG
        CALL VOLCAR_PORTB

ORBITA_ETERNA:
        SLEEP ; Detiene el cristal; PD=0, TO=1 (~1 uA)
        NOP ; Pre-fetch obligatorio tras SLEEP (p. 31)
        GOTO ORBITA_ETERNA ; Si algo la despierta, vuelve a soñar


; =============================================================================
; SUBRUTINAS :: OFICIO DE SILICIO (PILA MÁXIMA USADA: 3 DE 8 NIVELES)
; =============================================================================

; --- Vuelca la imagen en RAM al puerto físico (cura el bug RMW, Secc. 3.1) ---
VOLCAR_PORTB:
        MOVF PORTB_IMG, W
        MOVWF PORTB
        RETURN

; --- Votación TMR en puertas puras: W = (A & B) | (B & C) | (A & C) ---
VOTAR_TMR:
        MOVF BANCO_A, W
        ANDWF BANCO_B, W ; W = A & B
        MOVWF TMR_TMP ; TMR_TMP = A & B
        MOVF BANCO_B, W
        ANDWF BANCO_C, W ; W = B & C
        IORWF TMR_TMP, F ; TMR_TMP = (A & B) | (B & C)
        MOVF BANCO_A, W
        ANDWF BANCO_C, W ; W = A & C
        IORWF TMR_TMP, W ; W = (A & B) | (B & C) | (A & C)
        RETURN

; --- Simula un protón solar invirtiendo los 8 bits de BANCO_B ---
GOLPE_RAYO_COSMICO:
        COMF    BANCO_B, F              ; Herida total en el banco central
        BSF     PORTB_IMG, BIT_TMR_OK   ; Testigo visual: escudo armado
        CALL    VOLCAR_PORTB
        CALL    ESPERAR_8MS             ; 16 ms antirrebote al pulsar RA2
        CALL    ESPERAR_8MS
ESPERAR_FIN_RAYO:
        BTFSS   PORTA, IN_RAYO          ; Espera a soltar el pulsador RA2
        GOTO    ESPERAR_FIN_RAYO
        CALL    ESPERAR_8MS             ; 16 ms antirrebote al soltar RA2
        CALL    ESPERAR_8MS
        RETURN

; --- Ritual exacto de escritura EEPROM (DS35007A Ejemplo 5-1, p. 20) ---
;   Retención > 40 años: sella 'V' en 0x00 sin tocar el haiku de 0x01..0x33.
GRABAR_MEMORIA_VENUS:
        BCF     STATUS, RP0             ; Banco 0: EEADR (09h) y EEDATA (08h)
        MOVLW   EE_DIR_VENUS            ; Dirección 0x00 de las 64 disponibles
        MOVWF   EEADR
        MOVLW   DATO_VENUS              ; Byte 0x56 ('V')
        MOVWF   EEDATA

        BSF     STATUS, RP0             ; Banco 1: EECON1 (88h) y EECON2 (89h)
        BCF     INTCON, GIE             ; Interrupciones mudas durante el sello
        BSF     EECON1, WREN            ; Abrir cerrojo de escritura
        MOVLW   0x55                    ; Llave 1 obligatoria del silicio
        MOVWF   EECON2
        MOVLW   0xAA                    ; Llave 2 obligatoria del silicio
        MOVWF   EECON2
        BSF     EECON1, WR              ; Comienza la grabación (~4 ms típicos)
ESPERAR_EEPROM:
        BTFSC   EECON1, WR              ; El hardware baja WR al terminar
        GOTO    ESPERAR_EEPROM
        BCF     EECON1, WREN            ; Cerrar cerrojo contra fallos errantes
        BCF     EECON1, EEIF            ; Limpiar bandera de fin de escritura
        BCF     STATUS, RP0             ; Regreso al Banco 0
        RETURN

; --- Transmisión FSK audible (MSB primero) a 8,333 bps exactos (120 ms/bit) --
TRANSMITIR_8_33_BPS:
        MOVWF   DATO_TX
        MOVLW   D'8'
        MOVWF   CNT_BITS
SIGUIENTE_BIT:
        RLF     DATO_TX, F              ; Desplaza el bit alto hacia Carry (C)
        BTFSC   STATUS, C               ; ¿Bit = 1 o Bit = 0?
        GOTO    CANTAR_UNO
        CALL    TONO_CERO_625HZ         ; '0': 625,0 Hz durante 120,00 ms
        GOTO    FIN_DE_BIT
CANTAR_UNO:
        CALL    TONO_UNO_1000HZ         ; '1': 1000,0 Hz durante 120,00 ms
FIN_DE_BIT:
        DECFSZ  CNT_BITS, F
        GOTO    SIGUIENTE_BIT
        BCF     PORTB_IMG, BIT_PIEZO    ; Silencio en la membrana piezoeléctrica
        CALL    VOLCAR_PORTB
        RETURN

; --- Mark ('1'): 240 semiperiodos x 500 us = 120,00 ms (1000,0 Hz) ---
TONO_UNO_1000HZ:
        MOVLW   D'240'
        MOVWF   CNT_TONO
LOOP_UNO:
        MOVLW   (1 << BIT_PIEZO)        ; 1 ciclo
        XORWF   PORTB_IMG, F            ; 1 ciclo (conmuta sombra)
        MOVF    PORTB_IMG, W            ; 1 ciclo
        MOVWF   PORTB                   ; 1 ciclo (escribe pin sin RMW)
        MOVLW   D'122'                  ; 1 ciclo -> 4*122 + 12 = 500 us exactos
        CALL    RETARDO_4N              ; 4*122 + 4 ciclos
        DECFSZ  CNT_TONO, F             ; 1 ciclo (2 al salir)
        GOTO    LOOP_UNO                ; 2 ciclos
        RETURN

; --- Space ('0'): 150 semiperiodos x 800 us = 120,00 ms (625,0 Hz) ---
TONO_CERO_625HZ:
        MOVLW   D'150'
        MOVWF   CNT_TONO
LOOP_CERO:
        MOVLW   (1 << BIT_PIEZO)
        XORWF   PORTB_IMG, F
        MOVF    PORTB_IMG, W
        MOVWF   PORTB
        MOVLW   D'197'                  ; 4*197 + 12 = 800 us exactos -> 625 Hz
        CALL    RETARDO_4N
        DECFSZ  CNT_TONO, F
        GOTO    LOOP_CERO
        RETURN

; --- Retardo de precisión: CALL + cuerpo + RETURN = (4 * W + 4) us a 4 MHz ---
RETARDO_4N:
        MOVWF   DLY_CNT
LOOP_4N:
        NOP                             ; 1 us de quietud
        DECFSZ  DLY_CNT, F              ; 1 us (2 us en la última vuelta)
        GOTO    LOOP_4N                 ; 2 us
        RETURN                          ; 2 us

; --- Temporizador de 8,002 ms mediante TMR0 (preescaler 1:64, Secc. 4.1) ---
ESPERAR_8MS:
        BCF     INTCON, T0IF            ; Limpiar bandera de desbordamiento
        MOVLW   TMR0_8MS                ; 131 -> 125 cuentas x 64 us + 2 us inh.
        MOVWF   TMR0                    ; Escribir TMR0 también limpia preescaler
ESPERAR_T0IF:
        BTFSS   INTCON, T0IF            ; ¿Desbordó FFh -> 00h?
        GOTO    ESPERAR_T0IF
        RETURN

; --- 1 segundo de vuelo: 125 latidos de 8 ms ---
ESPERAR_1_SEG:
        MOVLW   TICKS_1SEG
        MOVWF   CNT_8MS
BUCLE_1S:
        CALL    ESPERAR_8MS
        DECFSZ  CNT_8MS, F
        GOTO    BUCLE_1S
        RETURN


; =============================================================================
;  PLACA OCULTA EN LA EEPROM INTERNA (ORG 0x2100 :: 64 bytes, > 40 años)
;  ---------------------------------------------------------------------------
;  Peso en hardware: 0 gramos. Peso en Flash ejecutable: 0 instrucciones.
;  Celda 0x00 queda virgen (0xFF) hasta que la sonda detecta Venus en RA4
;  y estampa 'V' (0x56) encima, completando la placa para la posteridad:
;
;      V
;      Primer planeta
;      visitado a lo lejos;
;      pato salvaje.
; =============================================================================
        ORG     0x2100
        DE      0xFF, 0x0A
        DE      "Primer planeta", 0x0A
        DE      "visitado a lo lejos;", 0x0A
        DE      "pato salvaje.", 0x0A

        END
