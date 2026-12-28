#lang racket

;; ============================================================
;; Script de verificación - Paso 2 (RF03 - TDA Card)
;; Usa exactamente las definiciones del script del enunciado
;; ============================================================

(require "../main.rkt")

;; Funciones de acción stub
(define accion-sin-efecto (lambda (juego args) juego))
(define accion-dormir (lambda (juego args) juego))
(define accion-paralizar (lambda (juego args) juego))
(define accion-envenenar (lambda (juego args) juego))
(define accion-dano-variable (lambda (juego args) juego))
(define accion-mover-energia (lambda (juego args) juego))
(define accion-robar-carta (lambda (juego args) juego))
(define accion-superpocion (lambda (juego args) juego))
(define accion-pokeball (lambda (juego args) juego))
(define accion-cambio (lambda (juego args) juego))

;; ============================================================
;; RF02 - ATAQUES (del enunciado)
;; ============================================================
(define a1 (attack '(psychic) "Pequeña Rabieta" "Inflige 20 de daño" accion-sin-efecto))
(define a2 (attack '(psychic colorless) "Pesadilla" "Lanza 1 moneda. Si sale cara, el Pokémon Activo rival queda Dormido" accion-dormir))
(define a3 (attack '(psychic psychic) "Bola Sombra" "Inflige 50 de daño" accion-sin-efecto))
(define a4 (attack '(psychic psychic colorless) "Golpe Psíquico" "Inflige 80 de daño" accion-sin-efecto))
(define a5 (attack '(fire) "Ascuas" "Inflige 30 de daño" accion-sin-efecto))
(define a6 (attack '(fire colorless) "Lanzallamas" "Inflige 70 de daño. Descarta 1 energía de fuego de este Pokémon" accion-sin-efecto))
(define a8 (attack '(colorless) "Arañazo" "Inflige 10 de daño" accion-sin-efecto))
(define a9 (attack '(lightning) "Impactrueno" "Inflige 20 de daño" accion-sin-efecto))
(define a10 (attack '(lightning colorless) "Electrobola" "Inflige 50 de daño" accion-sin-efecto))
(define a11 (attack '(lightning lightning colorless) "Trueno" "Inflige daño variable según monedas" accion-dano-variable))
(define a12 (attack '(water) "Burbuja" "Lanza 1 moneda. Si sale cara, el Pokémon Activo rival queda Paralizado" accion-paralizar))
(define a13 (attack '(water colorless) "Pistola Agua" "Inflige 40 de daño" accion-sin-efecto))
(define a14 (attack '(water water colorless) "Hidrobomba" "Inflige 90 de daño" accion-sin-efecto))
(define a15 (attack '(colorless colorless) "Placaje Tóxico" "Inflige 20 de daño y envenena al rival" accion-envenenar))

;; RF02b - HABILIDADES
(define hab1 (ability "Traspaso de Energía" "Mueve 1 energía de un Pokémon de tu banca a otro" accion-mover-energia))
(define hab2 (ability "Pescar" "Roba 1 carta adicional del mazo" accion-robar-carta))

;; ============================================================
;; RF03 - CARTAS (del enunciado)
;; ============================================================

(displayln "=== PRUEBAS RF03 - TDA CARD ===\n")

;; --- Cartas Pokémon Mazo 1 ---
(define c1 (card 'pokemon "Gastly" null 40 'psychic 'darkness 'fighting 1 #f null (list a1 a2)))
(define c2 (card 'pokemon "Abra" null 30 'psychic 'darkness null 0 #f hab1 (list a8)))
(define c3 (card 'pokemon "Charmander" null 50 'fire 'water null 1 #f null (list a5 a8)))
(define c4 (card 'pokemon "Haunter" "Gastly" 70 'psychic 'darkness 'fighting 1 #f null (list a2 a3)))
(define c5 (card 'pokemon "Charmeleon" "Charmander" 80 'fire 'water null 1 #f null (list a5 a6)))
(define c6 (card 'pokemon "Mewtwo EX" null 170 'psychic 'darkness null 2 #t null (list a3 a4)))

;; --- Cartas Pokémon Mazo 2 ---
(define c7 (card 'pokemon "Pikachu" null 60 'lightning 'fighting null 1 #f null (list a9 a10)))
(define c8 (card 'pokemon "Squirtle" null 50 'water 'lightning null 1 #f null (list a12 a13)))
(define c9 (card 'pokemon "Magnemite" null 40 'lightning 'fighting 'metal 1 #f hab2 (list a9)))
(define c10 (card 'pokemon "Raichu" "Pikachu" 100 'lightning 'fighting null 1 #f null (list a10 a11)))
(define c11 (card 'pokemon "Wartortle" "Squirtle" 70 'water 'lightning null 1 #f null (list a13 a14)))
(define c12 (card 'pokemon "Pikachu EX" null 190 'lightning 'fighting null 2 #t null (list a10 a15)))

;; --- Cartas Energía ---
(define ce-psi (card 'energy "Energía Psíquica" 'psychic))
(define ce-fire (card 'energy "Energía de Fuego" 'fire))
(define ce-elec (card 'energy "Energía Eléctrica" 'lightning))
(define ce-water (card 'energy "Energía de Agua" 'water))

;; --- Cartas Entrenador ---
(define ct1 (card 'trainer "Superpoción" "objeto" "Cura 60 PS a 1 Pokémon y descarta 1 energía" accion-superpocion))
(define ct2 (card 'trainer "Pokeball" "objeto" "Busca 1 Pokémon básico en tu mazo" accion-pokeball))
(define ct3 (card 'trainer "Profesora Encina" "partidario" "Descarta tu mano y roba 7 cartas" accion-cambio))
(define ct4 (card 'trainer "Cambio" "objeto" "Intercambia tu Pokémon Activo sin pagar retirada" accion-cambio))

;; ============================================================
;; VERIFICACIONES
;; ============================================================

(displayln "--- Carta Pokémon: Gastly ---")
(display "  Nombre: ") (displayln (card-name c1))
(display "  Tipo: ") (displayln (card-pokemon-type c1))
(display "  PS: ") (displayln (card-hp c1))
(display "  Debilidad: ") (displayln (card-weakness c1))
(display "  Resistencia: ") (displayln (card-resistance c1))
(display "  Costo retirada: ") (displayln (card-retreat-cost c1))
(display "  ¿Básico?: ") (displayln (card-basic-pokemon? c1))
(display "  ¿EX?: ") (displayln (card-is-ex? c1))
(display "  Ataques: ") (displayln (length (card-attacks c1)))

(displayln "\n--- Carta Pokémon: Haunter (evolución) ---")
(display "  Nombre: ") (displayln (card-name c4))
(display "  Evoluciona de: ") (displayln (card-evolves-from c4))
(display "  ¿Básico?: ") (displayln (card-basic-pokemon? c4))
(display "  ¿Evolución?: ") (displayln (card-evolution-pokemon? c4))

(displayln "\n--- Carta Pokémon: Mewtwo EX ---")
(display "  Nombre: ") (displayln (card-name c6))
(display "  PS: ") (displayln (card-hp c6))
(display "  ¿EX?: ") (displayln (card-is-ex? c6))
(display "  Costo retirada: ") (displayln (card-retreat-cost c6))

(displayln "\n--- Carta Pokémon: Abra (con habilidad) ---")
(display "  Nombre: ") (displayln (card-name c2))
(display "  Habilidad: ") (displayln (ability-name (card-ability c2)))
(display "  ¿Tiene habilidad?: ") (displayln (not (null? (card-ability c2))))

(displayln "\n--- Carta Energía ---")
(display "  Nombre: ") (displayln (card-name ce-psi))
(display "  Tipo energía: ") (displayln (card-energy-type ce-psi))
(display "  ¿Es energía?: ") (displayln (card-energy? ce-psi))
(display "  ¿Es pokémon?: ") (displayln (card-pokemon? ce-psi))

(displayln "\n--- Carta Entrenador ---")
(display "  Nombre: ") (displayln (card-name ct1))
(display "  Subtipo: ") (displayln (card-trainer-type ct1))
(display "  Texto: ") (displayln (card-text ct1))
(display "  ¿Es entrenador?: ") (displayln (card-trainer? ct1))

(displayln "\n--- Pertenencia cruzada ---")
(display "  card? de c1: ") (displayln (card? c1))
(display "  card? de ce-psi: ") (displayln (card? ce-psi))
(display "  card? de ct1: ") (displayln (card? ct1))
(display "  card? de 'hola: ") (displayln (card? 'hola))
(display "  card-pokemon? de ce-psi: ") (displayln (card-pokemon? ce-psi))
(display "  card-trainer? de c1: ") (displayln (card-trainer? c1))

(displayln "\n=== TODAS LAS PRUEBAS RF03 COMPLETADAS ===")
