#lang racket
;; ============================================================
;; Archivo Main: require/provide a todos los archivos
;; ============================================================
(require "base.rkt")
(require "TDAataque.rkt")
(require "TDAcarta.rkt")
(require "TDAmazo.rkt")
(require "TDApokemonEnJuego.rkt")
(require "TDAjugador.rkt")
(require "TDAjuego.rkt")
(require "printGame.rkt")
(require "funciones.rkt")

(provide (all-from-out "base.rkt"))
(provide (all-from-out "TDAataque.rkt"))
(provide (all-from-out "TDAcarta.rkt"))
(provide (all-from-out "TDAmazo.rkt"))
(provide (all-from-out "TDApokemonEnJuego.rkt"))
(provide (all-from-out "TDAjugador.rkt"))
(provide (all-from-out "TDAjuego.rkt"))
(provide (all-from-out "printGame.rkt"))
(provide (all-from-out "funciones.rkt"))
