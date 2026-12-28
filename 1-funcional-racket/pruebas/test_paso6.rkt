#lang racket
;; Test completo - Turnos 1-16 del script del enunciado
(require "../main.rkt")

;; Stubs de acciones (simplificados para test)
(define accion-sin-efecto (lambda (j a) j))
(define accion-dormir (lambda (j a) j))
(define accion-paralizar (lambda (j a) j))
(define accion-envenenar (lambda (j a) j))
(define accion-dano-variable (lambda (j a) j))
(define accion-mover-energia (lambda (j a) j))
(define accion-robar-carta (lambda (j a) j))
(define accion-superpocion (lambda (j a) j))
(define accion-pokeball (lambda (j a) j))
(define accion-cambio (lambda (j a) j))

;; Ataques y habilidades
(define a1 (attack '(psychic) "Pequeña Rabieta" "Inflige 20 de daño" accion-sin-efecto))
(define a2 (attack '(psychic colorless) "Pesadilla" "Lanza 1 moneda. Si sale cara, el Pokémon Activo rival queda Dormido" accion-dormir))
(define a3 (attack '(psychic psychic) "Bola Sombra" "Inflige 50 de daño" accion-sin-efecto))
(define a4 (attack '(psychic psychic colorless) "Golpe Psíquico" "Inflige 80 de daño" accion-sin-efecto))
(define a5 (attack '(fire) "Ascuas" "Inflige 30 de daño" accion-sin-efecto))
(define a6 (attack '(fire colorless) "Lanzallamas" "Inflige 70 de daño. Descarta 1 energía de fuego de este Pokémon" accion-sin-efecto))
(define a7 (attack '(fire fire colorless) "Llamarada" "Inflige 120 de daño" accion-sin-efecto))
(define a8 (attack '(colorless) "Arañazo" "Inflige 10 de daño" accion-sin-efecto))
(define a9 (attack '(lightning) "Impactrueno" "Inflige 20 de daño" accion-sin-efecto))
(define a10 (attack '(lightning colorless) "Electrobola" "Inflige 50 de daño" accion-sin-efecto))
(define a11 (attack '(lightning lightning colorless) "Trueno" "Inflige daño variable según monedas" accion-dano-variable))
(define a12 (attack '(water) "Burbuja" "Lanza 1 moneda. Si sale cara, el Pokémon Activo rival queda Paralizado" accion-paralizar))
(define a13 (attack '(water colorless) "Pistola Agua" "Inflige 40 de daño" accion-sin-efecto))
(define a14 (attack '(water water colorless) "Hidrobomba" "Inflige 90 de daño" accion-sin-efecto))
(define a15 (attack '(colorless colorless) "Placaje Tóxico" "Inflige 20 de daño y envenena al rival" accion-envenenar))
(define hab1 (ability "Traspaso de Energía" "Mueve 1 energía de un Pokémon de tu banca a otro" accion-mover-energia))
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
(define ct1 (card 'trainer "Superpoción" "objeto" "Cura 60 PS a 1 Pokémon y descarta 1 energía" accion-superpocion))
(define ct2 (card 'trainer "Pokeball" "objeto" "Busca 1 Pokémon básico en tu mazo" accion-pokeball))
(define ct3 (card 'trainer "Profesora Encina" "partidario" "Descarta tu mano y roba 7 cartas" accion-cambio))
(define ct4 (card 'trainer "Cambio" "objeto" "Intercambia tu Pokémon Activo sin pagar retirada" accion-cambio))
(define ct5 (card 'trainer "Superpoción" "objeto" "Cura 60 PS a 1 Pokémon y descarta 1 energía" accion-superpocion))
(define ct6 (card 'trainer "Profesora Encina" "partidario" "Descarta tu mano y roba 7 cartas" accion-cambio))

;; Mazos
(define d1 (deck c1 c1 c1 c1 c4 c4 c4 c2 c2 c2 c2 c3 c3 c3 c3 c5 c5 c5 c6 c6
                 ct1 ct1 ct1 ct2 ct2 ct2 ct3 ct3
                 ce-psi ce-psi ce-psi ce-psi ce-psi ce-psi ce-psi ce-psi
                 ce-psi ce-psi ce-psi ce-psi ce-psi ce-psi ce-psi ce-psi
                 ce-fire ce-fire ce-fire ce-fire ce-fire ce-fire ce-fire ce-fire
                 ce-fire ce-fire ce-fire ce-fire ce-fire ce-fire ce-fire ce-fire))
(define d2 (deck c7 c7 c7 c7 c10 c10 c10 c8 c8 c8 c8 c11 c11 c11 c9 c9 c9 c9 c12 c12
                 ct4 ct4 ct4 ct5 ct5 ct5 ct6 ct6
                 ce-elec ce-elec ce-elec ce-elec ce-elec ce-elec ce-elec ce-elec
                 ce-elec ce-elec ce-elec ce-elec ce-elec ce-elec ce-elec ce-elec
                 ce-water ce-water ce-water ce-water ce-water ce-water ce-water ce-water
                 ce-water ce-water ce-water ce-water ce-water ce-water ce-water ce-water))

;; ============================================================
;; INICIO
;; ============================================================
(define g0 (initGame d1 d2 1531312))
(display "Empieza Jugador: ") (displayln (game-current-turn g0))
(display "Mano J1: ") (displayln (map card-name (player-hand (game-player1 g0))))
(display "Mano J2: ") (displayln (map card-name (player-hand (game-player2 g0))))

;; ============================================================
;; TURNO 1 - Jugador 1
;; ============================================================
(displayln "\n===== TURNO 1 - Jugador 1 =====")
(define g1 (drawCardFromDeck g0))
(define g2 (playToBench g1 c1))
(define g3 (changeActivePokemon g2 c1))
(define g4 (useEnergyCard g3 c1 ce-psi))
(define g5 (usePokemonAttack g4 c1 null '()))
(displayln (printGame g5 1))

;; ============================================================
;; TURNO 2 - Jugador 2
;; ============================================================
(displayln "===== TURNO 2 - Jugador 2 =====")
(define g6 (drawCardFromDeck g5))
(define g7 (playToBench g6 c7))
(define g8 (changeActivePokemon g7 c7))
(define g9 (useEnergyCard g8 c7 ce-elec))
(define g10 (usePokemonAttack g9 c7 null '()))
(displayln (printGame g10 2))

;; ============================================================
;; TURNO 3 - Jugador 1
;; ============================================================
(displayln "===== TURNO 3 - Jugador 1 =====")
(define g11 (drawCardFromDeck g10))
(define g12 (playToBench g11 c3))
(define g13 (useEnergyCard g12 c1 ce-psi))
(define g14 (usePokemonAttack g13 c1 "Pesadilla" '(777)))
(displayln (printGame g14 1))

;; ============================================================
;; TURNO 4 - Jugador 2
;; ============================================================
(displayln "===== TURNO 4 - Jugador 2 =====")
(define g15 (drawCardFromDeck g14))
(define g16 (playToBench g15 c8))
(define g17 (useEnergyCard g16 c7 ce-elec))
(define g18 (usePokemonAttack g17 c7 "Impactrueno" '()))
(displayln (printGame g18 2))

;; ============================================================
;; TURNO 5 - Jugador 1 (Evolución Gastly → Haunter)
;; ============================================================
(displayln "===== TURNO 5 - Jugador 1 =====")
(define g19 (drawCardFromDeck g18))
(define g20 (evolvePokemon g19 c1 c4))
(define g21 (useEnergyCard g20 c3 ce-fire))
(define g22 (usePokemonAttack g21 c4 "Bola Sombra" '()))
(displayln (printGame g22 1))

;; ============================================================
;; TURNO 6 - Jugador 2 (Entrenador + Habilidad)
;; ============================================================
(displayln "===== TURNO 6 - Jugador 2 =====")
(define g23 (drawCardFromDeck g22))
(define g24 (useTrainerCard g23 ct5 (list c7 ce-elec)))
(define g24b (playToBench g24 c9))
(define g25 (usePokemonAbility g24b c9 '()))
(define g26 (useEnergyCard g25 c7 ce-elec))
(define g27 (usePokemonAttack g26 c7 "Impactrueno" '()))
(displayln (printGame g27 2))

;; ============================================================
;; TURNO 7 - Jugador 1 (Retirada con costo)
;; ============================================================
(displayln "===== TURNO 7 - Jugador 1 =====")
(define g28 (drawCardFromDeck g27))
(define g29 (changeActivePokemon g28 c3))
(define g30 (useEnergyCard g29 c3 ce-fire))
(define g31 (usePokemonAttack g30 c3 "Ascuas" '()))
(displayln (printGame g31 1))

;; ============================================================
;; TURNO 8 - Jugador 2 (Retirada + Burbuja)
;; ============================================================
(displayln "===== TURNO 8 - Jugador 2 =====")
(define g32 (drawCardFromDeck g31))
(define g33 (changeActivePokemon g32 c8))
(define g34 (useEnergyCard g33 c8 ce-water))
(define g35 (usePokemonAttack g34 c8 "Burbuja" '(555)))
(displayln (printGame g35 2))

;; ============================================================
;; TURNO 9 - Jugador 1 (Pokeball + Arañazo)
;; ============================================================
(displayln "===== TURNO 9 - Jugador 1 =====")
(define g36 (drawCardFromDeck g35))
(define g37 (playToBench g36 c2))
(define g38 (useTrainerCard g37 ct2 '()))
(define g39 (useEnergyCard g38 c2 ce-psi))
(define g40 (usePokemonAttack g39 c3 "Arañazo" '()))
(displayln (printGame g40 1))

;; ============================================================
;; TURNO 10 - Jugador 2 (KO Charmander con Pistola Agua x2 debilidad)
;; ============================================================
(displayln "===== TURNO 10 - KO CHARMANDER =====")
(define g41 (drawCardFromDeck g40))
(define g42 (useTrainerCard g41 ct6 '()))
(define g43 (useEnergyCard g42 c8 ce-water))
(define g44 (usePokemonAttack g43 c8 "Pistola Agua" '()))
(displayln (printGame g44 2))

;; ============================================================
;; TURNO 11 - Jugador 1 (Haunter como nuevo activo + KO Squirtle)
;; ============================================================
(displayln "===== TURNO 11 - KO SQUIRTLE =====")
(define g45 (changeActivePokemon g44 c4))
(define g46 (drawCardFromDeck g45))
(define g47 (playToBench g46 c6))
(define g48 (useEnergyCard g47 c4 ce-psi))
(define g49 (usePokemonAbility g48 c2 '()))
(define g50 (usePokemonAttack g49 c4 "Bola Sombra" '()))
(displayln (printGame g50 1))

(displayln "\n===== TURNOS 1-11 COMPLETADOS =====")
