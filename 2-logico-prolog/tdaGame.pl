% ============================================================================
% TDA Game: Estado completo de la partida.
%
% Estructura del TDA: Representacion / Constructor / Pertenencia / Selectores.
%
% REPRESENTACION (lista etiquetada):
%   [game, Jugador1, Jugador2, Turno, Semilla, ContadorId, Ganador]
%     - Jugador1/Jugador2 : TDA Player
%     - Turno      : 1 o 2 (de quien es el turno actual)
%     - Semilla     : semilla actual para los proximos eventos aleatorios
%                     (lanzamientos de moneda)
%     - ContadorId : entero para asignar ids unicos a los pokemon que entran
%                     en juego (permite diferenciar dos cartas iguales)
%     - Ganador    : null mientras no termina; 1 o 2 si alguien gano
%
%
% ============================================================================

:- module(tdaGame, [
    createGame/7,
    isGame/1,
    gameGetPlayer1/2,
    gameGetPlayer2/2,
    gameGetTurn/2,
    gameGetSeed/2,
    gameGetIdCounter/2,
    gameGetWinner/2,
    gameGetCurrentPlayer/2,
    gameGetOpponent/2,
    gameGetActivePokemon/2,
    gameSetPlayer1/3,
    gameSetPlayer2/3,
    gameSetCurrentPlayer/3,
    gameSetOpponent/3,
    gameSetTurn/3,
    gameSetSeed/3,
    gameSetIdCounter/3,
    gameSetWinner/3,
    gameSwitchTurn/2
]).

:- use_module(tdaPlayer).

% --- Constructor ------------------

% createGame(+J1,+J2,+Turno,+Semilla,+ContadorId,+Ganador,-Game)
% Descripcion: arma el estado del juego. Constructor de apoyo.
createGame(J1, J2, Turno, Semilla, ContadorId, Ganador,
           [game, J1, J2, Turno, Semilla, ContadorId, Ganador]).

% --- Pertenencia ------------------------------------------------------------

% isGame(+G): verdadero si G es un juego.
isGame([game | _]).

% --- Selectores -------------------------------------------------------------

% gameGetPlayer1(+G, -J1)
gameGetPlayer1([game, J1, _, _, _, _, _], J1).

% gameGetPlayer2(+G, -J2)
gameGetPlayer2([game, _, J2, _, _, _, _], J2).

% gameGetTurn(+G, -Turno)
gameGetTurn([game, _, _, Turno, _, _, _], Turno).

% gameGetSeed(+G, -Semilla)
gameGetSeed([game, _, _, _, Semilla, _, _], Semilla).

% gameGetIdCounter(+G, -ContadorId)
gameGetIdCounter([game, _, _, _, _, ContadorId, _], ContadorId).

% gameGetWinner(+G, -Ganador)
gameGetWinner([game, _, _, _, _, _, Ganador], Ganador).

% gameGetCurrentPlayer(+G, -Player): jugador al que le toca el turno.
gameGetCurrentPlayer(G, Player) :-
    gameGetTurn(G, Turno),
    ( Turno =:= 1 -> gameGetPlayer1(G, Player) ; gameGetPlayer2(G, Player) ).

% gameGetOpponent(+G, -Player): el jugador rival al del turno actual.
gameGetOpponent(G, Player) :-
    gameGetTurn(G, Turno),
    ( Turno =:= 1 -> gameGetPlayer2(G, Player) ; gameGetPlayer1(G, Player) ).

% gameGetActivePokemon(+G, -Activo): pokemon activo del jugador en turno.
% (Selector pedido en el script de pruebas del enunciado.)
gameGetActivePokemon(G, Activo) :-
    gameGetCurrentPlayer(G, Player),
    playerGetActive(Player, Activo).

% --- Modificadores ----------------------------------------------------------

gameSetPlayer1([game, _, J2, T, S, C, W], J1, [game, J1, J2, T, S, C, W]).

gameSetPlayer2([game, J1, _, T, S, C, W], J2, [game, J1, J2, T, S, C, W]).

% gameSetCurrentPlayer(+G, +Player, -GameOut): reemplaza al jugador en turno.
gameSetCurrentPlayer(G, Player, GameOut) :-
    gameGetTurn(G, Turno),
    ( Turno =:= 1 -> gameSetPlayer1(G, Player, GameOut)
    ;               gameSetPlayer2(G, Player, GameOut) ).

% gameSetOpponent(+G, +Player, -GameOut): reemplaza al jugador rival.
gameSetOpponent(G, Player, GameOut) :-
    gameGetTurn(G, Turno),
    ( Turno =:= 1 -> gameSetPlayer2(G, Player, GameOut)
    ;               gameSetPlayer1(G, Player, GameOut) ).

gameSetTurn([game, J1, J2, _, S, C, W], T, [game, J1, J2, T, S, C, W]).

gameSetSeed([game, J1, J2, T, _, C, W], S, [game, J1, J2, T, S, C, W]).

gameSetIdCounter([game, J1, J2, T, S, _, W], C, [game, J1, J2, T, S, C, W]).

gameSetWinner([game, J1, J2, T, S, C, _], W, [game, J1, J2, T, S, C, W]).

% gameSwitchTurn(+G, -GameOut): cambia el turno al otro jugador.
gameSwitchTurn(G, GameOut) :-
    gameGetTurn(G, Turno),
    ( Turno =:= 1 -> NuevoTurno = 2 ; NuevoTurno = 1 ),
    gameSetTurn(G, NuevoTurno, GameOut).
