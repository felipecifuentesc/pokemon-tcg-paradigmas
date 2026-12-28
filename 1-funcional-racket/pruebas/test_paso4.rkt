#lang racket
;; Test Paso 4 - RF06 (initGame)
(require "../main.rkt")

;; Stubs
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

;; Ataques, habilidades y cartas (del enunciado)
(define a1 (attack '(psychic) "Pequeña Rabieta" "Inflige 20 de daño" accion-sin-efecto))
(define a2 (attack '(psychic colorless) "Pesadilla" "Lanza 1 moneda" accion-dormir))
(define a3 (attack '(psychic psychic) "Bola Sombra" "Inflige 50 de daño" accion-sin-efecto))
(define a4 (attack '(psychic psychic colorless) "Golpe Psíquico" "Inflige 80 de daño" accion-sin-efecto))
(define a5 (attack '(fire) "Ascuas" "Inflige 30 de daño" accion-sin-efecto))
(define a6 (attack '(fire colorless) "Lanzallamas" "Inflige 70 de daño" accion-sin-efecto))
(define a8 (attack '(colorless) "Arañazo" "Inflige 10 de daño" accion-sin-efecto))
(define a9 (attack '(lightning) "Impactrueno" "Inflige 20 de daño" accion-sin-efecto))
(define a10 (attack '(lightning colorless) "Electrobola" "Inflige 50 de daño" accion-sin-efecto))
(define a11 (attack '(lightning lightning colorless) "Trueno" "Inflige daño variable" accion-dano-variable))
(define a12 (attack '(water) "Burbuja" "Lanza 1 moneda" accion-paralizar))
(define a13 (attack '(water colorless) "Pistola Agua" "Inflige 40 de daño" accion-sin-efecto))
(define a14 (attack '(water water colorless) "Hidrobomba" "Inflige 90 de daño" accion-sin-efecto))
(define a15 (attack '(colorless colorless) "Placaje Tóxico" "Inflige 20 de daño" accion-envenenar))
(define hab1 (ability "Traspaso de Energía" "Mueve 1 energía" accion-mover-energia))
(define hab2 (ability "Pescar" "Roba 1 carta" accion-robar-carta))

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
(define ct2 (card 'trainer "Pokeball" "objeto" "Busca pokémon" accion-pokeball))
(define ct3 (card 'trainer "Profesora Encina" "partidario" "Roba 7" accion-cambio))
(define ct4 (card 'trainer "Cambio" "objeto" "Intercambia activo" accion-cambio))
(define ct5 (card 'trainer "Superpoción" "objeto" "Cura 60 PS" accion-superpocion))
(define ct6 (card 'trainer "Profesora Encina" "partidario" "Roba 7" accion-cambio))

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
;; PRUEBAS initGame
;; ============================================================
(displayln "=== PRUEBAS RF06 - initGame ===\n")

(define g0 (initGame d1 d2 1531312))

(displayln "--- Estado del juego ---")
(display "  ¿Es game?: ") (displayln (game? g0))
(display "  Turno actual (jugador): ") (displayln (game-current-turn g0))
(display "  Número de turno: ") (displayln (game-turn-number g0))

(let ([p1 (game-player1 g0)]
      [p2 (game-player2 g0)])
  (displayln "\n--- Jugador 1 ---")
  (display "  Cartas en mano: ") (displayln (length (player-hand p1)))
  (display "  Cartas en mazo: ") (displayln (length (player-deck p1)))
  (display "  Cartas premio: ") (displayln (length (player-prizes p1)))
  (display "  Pokémon activo: ") (displayln (player-active p1))
  (display "  Banca: ") (displayln (player-bench p1))
  (display "  Mano tiene básico: ")
  (displayln (ormap card-basic-pokemon?
                    (filter card-pokemon? (player-hand p1))))
  (display "  Nombres en mano: ")
  (displayln (map card-name (player-hand p1)))

  (displayln "\n--- Jugador 2 ---")
  (display "  Cartas en mano: ") (displayln (length (player-hand p2)))
  (display "  Cartas en mazo: ") (displayln (length (player-deck p2)))
  (display "  Cartas premio: ") (displayln (length (player-prizes p2)))
  (display "  Mano tiene básico: ")
  (displayln (ormap card-basic-pokemon?
                    (filter card-pokemon? (player-hand p2))))
  (display "  Nombres en mano: ")
  (displayln (map card-name (player-hand p2))))

;; Determinismo
(displayln "\n--- Determinismo ---")
(define g0-copy (initGame d1 d2 1531312))
(display "  Mismo turno: ")
(displayln (= (game-current-turn g0) (game-current-turn g0-copy)))
(display "  Misma mano J1: ")
(displayln (equal? (map card-name (player-hand (game-player1 g0)))
                   (map card-name (player-hand (game-player1 g0-copy)))))

;; Diferente semilla
(displayln "\n--- Diferente semilla (123) ---")
(define g0_1 (initGame d1 d2 123))
(display "  Turno: ") (displayln (game-current-turn g0_1))
(display "  Mano J1: ")
(displayln (map card-name (player-hand (game-player1 g0_1))))

;; Verificar 7+6+47 = 60
(displayln "\n--- Verificar distribución (7 mano + 6 premio + 47 mazo = 60) ---")
(let ([p1 (game-player1 g0)])
  (display "  Total J1: ")
  (displayln (+ (length (player-hand p1))
                (length (player-prizes p1))
                (length (player-deck p1)))))

(displayln "\n=== PRUEBAS RF06 COMPLETADAS ===")
