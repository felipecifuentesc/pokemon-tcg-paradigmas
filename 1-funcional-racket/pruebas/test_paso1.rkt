#lang racket

;; ============================================================
;; Script de verificación rápida - Paso 1 (RF01 + RF02)
;; ============================================================

(require "../main.rkt")

;; Funciones de acción stub (del script del enunciado)
(define accion-sin-efecto (lambda (juego args) juego))
(define accion-dormir (lambda (juego args) juego))
(define accion-envenenar (lambda (juego args) juego))
(define accion-dano-variable (lambda (juego args) juego))
(define accion-mover-energia (lambda (juego args) juego))
(define accion-robar-carta (lambda (juego args) juego))

;; ============================================================
;; PRUEBAS TDA ATAQUE (RF02)
;; ============================================================

(displayln "=== PRUEBAS TDA ATAQUE ===")

;; Crear ataques del enunciado
(define a1 (attack '(psychic) "Pequeña Rabieta" "Inflige 20 de daño" accion-sin-efecto))
(define a2 (attack '(psychic colorless) "Pesadilla" "Lanza 1 moneda. Si sale cara, el Pokémon Activo rival queda Dormido" accion-dormir))
(define a3 (attack '(psychic psychic) "Bola Sombra" "Inflige 50 de daño" accion-sin-efecto))
(define a11 (attack '(lightning lightning colorless) "Trueno" "Inflige daño variable según monedas" accion-dano-variable))
(define a15 (attack '(colorless colorless) "Placaje Tóxico" "Inflige 20 de daño y envenena al rival" accion-envenenar))

;; Verificar constructores y selectores
(displayln "--- Ataque 1: Pequeña Rabieta ---")
(display "  Nombre: ") (displayln (attack-name a1))
(display "  Costo: ") (displayln (attack-cost a1))
(display "  Daño: ") (displayln (attack-damage a1))
(display "  Descripción: ") (displayln (attack-description a1))
(display "  ¿Es ataque?: ") (displayln (attack? a1))

(displayln "--- Ataque 2: Pesadilla (sin daño, con efecto) ---")
(display "  Nombre: ") (displayln (attack-name a2))
(display "  Daño: ") (displayln (attack-damage a2))

(displayln "--- Ataque 3: Trueno (daño variable) ---")
(display "  Nombre: ") (displayln (attack-name a11))
(display "  Daño: ") (displayln (attack-damage a11))

(displayln "--- Ataque 4: Placaje Tóxico (daño + efecto) ---")
(display "  Nombre: ") (displayln (attack-name a15))
(display "  Daño: ") (displayln (attack-damage a15))

;; Verificar función de pertenencia
(displayln "\n--- Pertenencia ---")
(display "  attack? de a1: ") (displayln (attack? a1))
(display "  attack? de '(1 2 3): ") (displayln (attack? '(1 2 3)))
(display "  attack? de \"hola\": ") (displayln (attack? "hola"))

;; ============================================================
;; PRUEBAS TDA HABILIDAD
;; ============================================================

(displayln "\n=== PRUEBAS TDA HABILIDAD ===")

(define hab1 (ability "Traspaso de Energía" "Mueve 1 energía de un Pokémon de tu banca a otro" accion-mover-energia))
(define hab2 (ability "Pescar" "Roba 1 carta adicional del mazo" accion-robar-carta))

(displayln "--- Habilidad 1: Traspaso de Energía ---")
(display "  Nombre: ") (displayln (ability-name hab1))
(display "  Descripción: ") (displayln (ability-description hab1))
(display "  ¿Es habilidad?: ") (displayln (ability? hab1))

(displayln "--- Habilidad 2: Pescar ---")
(display "  Nombre: ") (displayln (ability-name hab2))

(displayln "\n--- Pertenencia cruzada ---")
(display "  ability? de hab1: ") (displayln (ability? hab1))
(display "  attack? de hab1: ") (displayln (attack? hab1))
(display "  ability? de a1: ") (displayln (ability? a1))

(displayln "\n=== TODAS LAS PRUEBAS COMPLETADAS ===")
