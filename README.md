# Viaje a Venus en 8 bits — Elegía en 4 cantos de lógica discreta

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25843805.svg)](https://doi.org/10.5281/zenodo.25843805)

* **Autor:** Aimar Rollán-González
* **GitHub:** https://github.com/Aimarus22
* **Disponibilidad:** https://github.com/Aimarus22/mariner2-cp
* **Fecha:** Dic 2026

**Abstract:**
Obra de arte conceptual y *Code Poetry* escrita en lenguaje ensamblador para el microcontrolador **PIC16F84A** (35 instrucciones, 1K palabras Flash, 68 bytes de RAM), inspirada en la lógica discreta del *Central Computer and Sequencer* (CC&S) de la sonda **Mariner 2** (Venus, 1962). Un único texto autosuficiente (`mariner2_CP.asm`, 184 palabras de código) con *codebook* de silicio, cuatro cantos comentados, votación booleana TMR contra rayos cósmicos, telemetría FSK audible a 8,333 bps y un haiku oculto en la memoria EEPROM interna. Concebida estrictamente como pieza literaria y artística, no como software utilitario.

**Keywords:** Code Poetry, Conceptual Art, Executable Oddities, PIC16F84A, Assembly, Mariner 2, Venus, Triple Modular Redundancy, Human in the Loop Creation, New Media Art

---

## El poema (`mariner2_CP.asm`)

El archivo fuente es la obra completa. Está pensado para ser leído como un texto técnico-elegíaco: un doble réquiem por la electrónica discreta de 1962 y por el propio PIC16F84A de 1998.

* **Cabecera y *Codebook*:** Mapeo completo de los 18 pines del encapsulado PDIP-18 según la hoja de datos oficial de Microchip (`DS35007A`) y elegía introductoria.
* **Canto I — El corazón de cuarzo, los bancos y la ferrita:** Base de tiempos de 8,002 ms en `TMR0` (cristal de 4 MHz, preescaler `1:64`) y registros espejo en RAM (`PORTB_IMG`) para evitar el fallo *Read-Modify-Write*.
* **Canto II — El despertar en el vacío (27 de agosto de 1962):** Secuencia temporal de despliegue de paneles (`L+44`), búsqueda solar (`L+60`) y fijación de antena hacia la Tierra.
* **Canto III — La palabra de Goldstone y el escudo TMR (4 de septiembre de 1962):** Votación por mayoría en álgebra booleana pura —`W = (A & B) | (B & C) | (A & C)`— inmune a la corrupción de un banco por radiación cósmica durante la corrección de trayectoria.
* **Canto IV — El espejo de Venus y el sueño (14 de diciembre de 1962):** Detección del limbo planetario, escritura no volátil de `'V'` (`0x56`) en la celda `0x00` de la EEPROM mediante secuencia `55h / AAh`, emisión FSK a 8,333 bps (1000 Hz / 625 Hz, 120 ms/bit) y entrada en `SLEEP` (~1 µA).
* **Placa oculta (`ORG 0x2100`):** Haiku grabado en la EEPROM interna (peso cero en hardware y en memoria de programa) cuya primera celda permanece virgen (`0xFF`) hasta que la sonda alcanza Venus.

---

## Nota técnica

Este repositorio no distribuye binarios ejecutables ni software de uso práctico. Aunque su naturaleza es puramente conceptual, el texto sigue la sintaxis real del PIC16F84A y puede verificarse con `gpasm` (`gputils`) o `MPASM`:

```bash
gpasm -p 16f84a mariner2_CP.asm
```

---

## CRediT (Contributor Roles Taxonomy)

* **Aimar Rollán-González:** Idea original, arquitectura conceptual, dirección artística, financiación (pago de tarifa de datos y suscripción a Gemini Pro), validación, revisión tipográfica, poemas y haiku final.

## Agradecimientos y declaración de uso de IA

* A una LLM (Gemini): por la asistencia en el picado del ensamblador, la auditoría sobre el datasheet `DS35007A` y los comentarios técnicos bajo dirección humana (*Human in the loop*).
* Al lenguaje ensamblador de Microchip (35 instrucciones) y al PIC16F84A: por seguir siendo el aula más honesta para entender cómo piensa el silicio.
* A los ingenieros del JPL de 1962: por cruzar el espacio interplanetario con transistores discretos, ferrita y 3 vatios de radio.
* A mi profe de Electrónica Digital: recuerdo que era un apasionado del PIC16F84A, que ya estaba anticuado en esa época (2012), y que me regaló unos cuantos y un grabador (PicKit) para cacharrear un poco. Él también me enseñó a hacer los primeros pinitos en ensamblador (lo típico: crear parpadeos, el proyecto de un semáforo y alguna otra cosa); ha sido refrescante y pedagógico retomar ese lenguaje de tan bajo nivel y verlo volar en las manos de Gemini.

## Licencia y exención de responsabilidad

La totalidad de este repositorio (`mariner2_CP.asm`, `README.md`, *codebook*, elegía y haiku en `ORG 0x2100`) constituye una obra unitaria de arte conceptual bajo licencia **[CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/deed.es)** (ver `LICENSE.md`).

**Aviso:** Esta obra se publica exclusivamente como pieza de arte conceptual y *Code Poetry*, «tal cual» (*as-is*), sin garantía de funcionamiento ni idoneidad técnica. Cualquier ensamblado, grabación en silicio o montaje electrónico realizado a partir de este texto corre bajo la exclusiva responsabilidad de quien lo ejecute.

## Haiku: Placa de silicio (EEPROM `0x2101`)

> Primer planeta  
> visitado a lo lejos;  
> pato salvaje.
