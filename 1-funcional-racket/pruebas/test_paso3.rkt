#lang racket

;; Test Paso 3 - RF04 (deck) + RF05 (shuffleDeck)

(require "../main.rkt")

;; Stubs de acción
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

;; Ataques y habilidades
(define a1 (attack '(psychic) "Pequeña Rabieta" "Inflige 20 de daño" accion-sin-efecto))
(define a2 (attack '(psychic colorless) "Pesadilla" "Lanza 1 moneda. Si sale cara, el Pokémon Activo rival queda Dormido" accion-dormir))
(define a3 (attack '(psychic psychic) "Bola Sombra" "Inflige 50 de daño" accion-sin-efecto))
(define a4 (attack '(psychic psychic colorless) "Golpe Psíquico" "Inflige 80 de daño" accion-sin-efecto))
(define a5 (attack '(fire) "Ascuas" "Inflige 30 de daño" accion-sin-efecto))
(define a6 (attack '(fire colorless) "Lanzallamas" "Inflige 70 de daño. Descarta 1 energía de fuego" accion-sin-efecto))
(define a8 (attack '(colorless) "Arañazo" "Inflige 10 de daño" accion-sin-efecto))
(define a9 (attack '(lightning) "Impactrueno" "Inflige 20 de daño" accion-sin-efecto))
(define a10 (attack '(lightning colorless) "Electrobola" "Inflige 50 de daño" accion-sin-efecto))
(define a11 (attack '(lightning lightning colorless) "Trueno" "Inflige daño variable según monedas" accion-dano-variable))
(define a12 (attack '(water) "Burbuja" "Lanza 1 moneda. Si sale cara, el Pokémon Activo rival queda Paralizado" accion-paralizar))
(define a13 (attack '(water colorless) "Pistola Agua" "Inflige 40 de daño" accion-sin-efecto))
(define a14 (attack '(water water colorless) "Hidrobomba" "Inflige 90 de daño" accion-sin-efecto))
(define a15 (attack '(colorless colorless) "Placaje Tóxico" "Inflige 20 de daño y envenena al rival" accion-envenenar))
(define hab1 (ability "Traspaso de Energía" "Mueve 1 energía" accion-mover-energia))
(define hab2 (ability "Pescar" "Roba 1 carta adicional del mazo" accion-robar-carta))

;; Cartas
(define c1 (card 'pokemon "Gastly" null 40 'psychic 'darkness 'fighting 1 #f null (list a1 a2)))
(define c2 (card 'pokemon "Abra" null 30 'psychic 'darkness null 0 #f hab1 (list a8)))
(define c3 (card 'pokemon "Charmander" null 50 'fire 'water null 1 #f null (list a5 a8)))
(define c4 (card 'pokemon "Haunter" "Gastly" 70 'psychic 'darkness 'fighting 1 #f null (list a2 a3)))
(define c5 (card 'pokemon "Charmeleon" "Charmander" 80 'fire 'water null 1 #f null (list a5 a6)))
(define c6 (card 'pokemon "Mewtwo EX" null 170 'psychic 'darkness null 2 #t null (list a3 a4)))
(define c7 (card 'pokemon "Pikachu" null 60 'lightning 'fighting null 1 #f null (list a9 a10)))
(define c8 (card 'pokemon "Squirtle" null 50 'water 'lightning null 1 #f null (list a12 a13)))
(define c9 (card 'pokemon "Magnemite" null 40 'lightning 'fighting 'metal 1 #f hab2 (list a9)))
(define c10 (card 'pokemon "Raichu" "Pikachu" 100 'lightning 'fighting null 1 #f null (list a10 a11)))
(define c11 (card 'pokemon "Wartortle" "Squirtle" 70 'water 'lightning null 1 #f null (list a13 a14)))
(define c12 (card 'pokemon "Pikachu EX" null 190 'lightning 'fighting null 2 #t null (list a10 a15)))

(define ce-psi (card 'energy "Energía Psíquica" 'psychic))
(define ce-fire (card 'energy "Energía de Fuego" 'fire))
(define ce-elec (card 'energy "Energía Eléctrica" 'lightning))
(define ce-water (card 'energy "Energía de Agua" 'water))

(define ct1 (card 'trainer "Superpoción" "objeto" "Cura 60 PS" accion-superpocion))
(define ct2 (card 'trainer "Pokeball" "objeto" "Busca 1 Pokémon básico" accion-pokeball))
(define ct3 (card 'trainer "Profesora Encina" "partidario" "Descarta tu mano y roba 7" accion-cambio))
(define ct4 (card 'trainer "Cambio" "objeto" "Intercambia activo sin retirada" accion-cambio))
(define ct5 (card 'trainer "Superpoción" "objeto" "Cura 60 PS" accion-superpocion))
(define ct6 (card 'trainer "Profesora Encina" "partidario" "Descarta tu mano y roba 7" accion-cambio))

;; ============================================================
;; RF04 - Crear mazos (del enunciado)
;; ============================================================

(displayln "=== PRUEBAS RF04 - TDA DECK ===\n")

(define d1 (deck
            c1 c1 c1 c1 c4 c4 c4 c2 c2 c2 c2 c3 c3 c3 c3 c5 c5 c5 c6 c6
            ct1 ct1 ct1 ct2 ct2 ct2 ct3 ct3
            ce-psi ce-psi ce-psi ce-psi ce-psi ce-psi ce-psi ce-psi
            ce-psi ce-psi ce-psi ce-psi ce-psi ce-psi ce-psi ce-psi
            ce-fire ce-fire ce-fire ce-fire ce-fire ce-fire ce-fire ce-fire
            ce-fire ce-fire ce-fire ce-fire ce-fire ce-fire ce-fire ce-fire))

(define d2 (deck
            c7 c7 c7 c7 c10 c10 c10 c8 c8 c8 c8 c11 c11 c11 c9 c9 c9 c9 c12 c12
            ct4 ct4 ct4 ct5 ct5 ct5 ct6 ct6
            ce-elec ce-elec ce-elec ce-elec ce-elec ce-elec ce-elec ce-elec
            ce-elec ce-elec ce-elec ce-elec ce-elec ce-elec ce-elec ce-elec
            ce-water ce-water ce-water ce-water ce-water ce-water ce-water ce-water
            ce-water ce-water ce-water ce-water ce-water ce-water ce-water ce-water))

(display "Mazo 1 creado - Cartas: ") (displayln (deck-size d1))
(display "Mazo 2 creado - Cartas: ") (displayln (deck-size d2))
(display "¿Es deck d1?: ") (displayln (deck? d1))
(display "Primera carta d1: ") (displayln (card-name (deck-first-card d1)))

;; ============================================================
;; RF05 - Barajar mazos
;; ============================================================

(displayln "\n=== PRUEBAS RF05 - SHUFFLE ===\n")

;; Verificar determinismo: misma semilla = mismo resultado
(define d1s (shuffleDeck d1 1531312))
(define d1s2 (shuffleDeck d1 1531312))

(display "Barajado d1 - Cartas: ") (displayln (deck-size d1s))
(displayln "Primeras 5 cartas del mazo barajado:")
(for-each (lambda (c) (display "  ") (displayln (card-name c)))
          (take (deck-cards d1s) 5))

(displayln "\nDeterminismo (misma semilla = mismo orden):")
(display "  ¿Iguales?: ")
(displayln (equal? (map card-name (deck-cards d1s))
                   (map card-name (deck-cards d1s2))))

;; Diferente semilla = diferente resultado
(define d1s3 (shuffleDeck d1 999))
(displayln "\nDiferente semilla (999):")
(for-each (lambda (c) (display "  ") (displayln (card-name c)))
          (take (deck-cards d1s3) 5))

;; Verificar randomPuro
(displayln "\nrandomPuro tests:")
(display "  randomPuro(3) = ") (displayln (randomPuro 3))
(display "  randomPuro(1531312) = ") (displayln (randomPuro 1531312))

(displayln "\n=== PRUEBAS RF04+RF05 COMPLETADAS ===")
