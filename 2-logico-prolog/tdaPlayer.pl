% ============================================================================
% TDA Player: Agrupa todas las zonas de un jugador.
%
% Estructura del TDA: Representacion / Constructor / Pertenencia / Selectores.
%
% REPRESENTACION (lista etiquetada):
%   [player, Mazo, Mano, Activo, Banca, Descarte, Premios, Flags]
%     - Mazo     : lista de cartas que quedan por robar
%     - Mano     : lista de cartas en la mano
%     - Activo   : pokemon en juego activo (TDA PokemonInGame) o null
%     - Banca    : lista de pokemon en juego en la banca (maximo 5)
%     - Descarte : lista de cartas descartadas
%     - Premios  : lista de cartas de premio
%     - Flags    : banderas de lo realizado en el turno actual:
%                  [HaRobado, OtraAccion, EnergiaColocada, PartidarioUsado]
%                  (todas booleanas; se reinician al comenzar el turno)

% ============================================================================

:- module(tdaPlayer, [
    createPlayer/8,
    flagsIniciales/1,
    isPlayer/1,
    playerGetDeck/2,
    playerGetHand/2,
    playerGetActive/2,
    playerGetBench/2,
    playerGetDiscard/2,
    playerGetPrizes/2,
    playerGetFlags/2,
    playerSetDeck/3,
    playerSetHand/3,
    playerSetActive/3,
    playerSetBench/3,
    playerSetDiscard/3,
    playerSetPrizes/3,
    playerSetFlags/3,
    flagHaRobado/1,
    flagOtraAccion/1,
    flagEnergiaColocada/1,
    flagPartidarioUsado/1,
    flagSetHaRobado/3,
    flagSetOtraAccion/3,
    flagSetEnergiaColocada/3,
    flagSetPartidarioUsado/3
]).

% --- Constructor --------------------

% createPlayer(+Mazo,+Mano,+Activo,+Banca,+Descarte,+Premios,+Flags,-Player)
% Descripcion: arma un jugador con sus zonas. Constructor de apoyo.
createPlayer(Mazo, Mano, Activo, Banca, Descarte, Premios, Flags,
             [player, Mazo, Mano, Activo, Banca, Descarte, Premios, Flags]).

% flagsIniciales(-Flags): banderas de turno en su valor inicial (todo false).
flagsIniciales([false, false, false, false]).

% --- Pertenencia ---------------------

% isPlayer(+P): verdadero si P es un jugador.
isPlayer([player | _]).

% --- Selectores -------------------------

% playerGetDeck(+P, -Mazo): cartas restantes en el mazo.
playerGetDeck([player, Mazo, _, _, _, _, _, _], Mazo).

% playerGetHand(+P, -Mano): cartas en la mano.
playerGetHand([player, _, Mano, _, _, _, _, _], Mano).

% playerGetActive(+P, -Activo): pokemon activo (o null).
playerGetActive([player, _, _, Activo, _, _, _, _], Activo).

% playerGetBench(+P, -Banca): pokemon en la banca.
playerGetBench([player, _, _, _, Banca, _, _, _], Banca).

% playerGetDiscard(+P, -Descarte): pila de descarte.
playerGetDiscard([player, _, _, _, _, Descarte, _, _], Descarte).

% playerGetPrizes(+P, -Premios): cartas de premio.
playerGetPrizes([player, _, _, _, _, _, Premios, _], Premios).

% playerGetFlags(+P, -Flags): banderas del turno.
playerGetFlags([player, _, _, _, _, _, _, Flags], Flags).

% --- Modificadores ----------------------
% Cada uno reemplaza una zona y devuelve un jugador nuevo (inmutable).

playerSetDeck([player, _, Mn, Ac, Ba, Di, Pz, Fl], Mazo,
              [player, Mazo, Mn, Ac, Ba, Di, Pz, Fl]).

playerSetHand([player, Mz, _, Ac, Ba, Di, Pz, Fl], Mano,
              [player, Mz, Mano, Ac, Ba, Di, Pz, Fl]).

playerSetActive([player, Mz, Mn, _, Ba, Di, Pz, Fl], Activo,
                [player, Mz, Mn, Activo, Ba, Di, Pz, Fl]).

playerSetBench([player, Mz, Mn, Ac, _, Di, Pz, Fl], Banca,
               [player, Mz, Mn, Ac, Banca, Di, Pz, Fl]).

playerSetDiscard([player, Mz, Mn, Ac, Ba, _, Pz, Fl], Descarte,
                 [player, Mz, Mn, Ac, Ba, Descarte, Pz, Fl]).

playerSetPrizes([player, Mz, Mn, Ac, Ba, Di, _, Fl], Premios,
                [player, Mz, Mn, Ac, Ba, Di, Premios, Fl]).

playerSetFlags([player, Mz, Mn, Ac, Ba, Di, Pz, _], Flags,
               [player, Mz, Mn, Ac, Ba, Di, Pz, Flags]).

% --- Helpers de banderas de turno -------------------
% Flags = [HaRobado, OtraAccion, EnergiaColocada, PartidarioUsado]

flagHaRobado([HR, _, _, _]) :- HR == true.
flagOtraAccion([_, OA, _, _]) :- OA == true.
flagEnergiaColocada([_, _, EC, _]) :- EC == true.
flagPartidarioUsado([_, _, _, PU]) :- PU == true.

flagSetHaRobado([_, OA, EC, PU], V, [V, OA, EC, PU]).
flagSetOtraAccion([HR, _, EC, PU], V, [HR, V, EC, PU]).
flagSetEnergiaColocada([HR, OA, _, PU], V, [HR, OA, V, PU]).
flagSetPartidarioUsado([HR, OA, EC, _], V, [HR, OA, EC, V]).
