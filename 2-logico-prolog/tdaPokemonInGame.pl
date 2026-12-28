% ============================================================================
% TDA PokemonInGame: Representa un pokemon puesto en el campo, que NO es lo
% mismo que una carta de mazo: lleva energias unidas,dano recibido,
% un estado, su pila de evoluciones y los turnos que lleva en juego.
% El Id unico permite diferenciar dos cartas iguales en juego.
%
% Estructura del TDA: Representacion / Constructores / Pertenencia / Selectores
% / Modificadores.

%
% REPRESENTACION (lista etiquetada):
%   [enjuego, Id, CartaBase, Energias, Danio, Estado, Evoluciones, TurnosEnJuego]
%     - Id            : entero unico asignado al entrar en juego
%     - CartaBase     : carta pokemon actual (la de arriba si esta evolucionado)
%     - Energias      : lista de cartas de energia unidas
%     - Danio         : dano acumulado (PS restantes = PS carta - Daño)
%     - Estado        : none / dormido / paralizado / confundido / envenenado
%     - Evoluciones   : lista de cartas pokemon previas (debajo de CartaBase)
%     - TurnosEnJuego : cuantos turnos lleva en juego.
%
% ============================================================================

:- module(tdaPokemonInGame, [
    createPokemonInGame/8,
    newPokemonInGame/3,
    isPokemonInGame/1,
    pigGetId/2,
    pigGetCard/2,
    pigGetEnergies/2,
    pigGetDamage/2,
    pigGetStatus/2,
    pigGetEvolutions/2,
    pigGetTurns/2,
    pigSetCard/3,
    pigSetEnergies/3,
    pigSetDamage/3,
    pigSetStatus/3,
    pigSetEvolutions/3,
    pigSetTurns/3
]).

% --- Constructores ------------------------

% createPokemonInGame(+Id,+Card,+Energias,+Danio,+Estado,+Evoluciones,+Turnos,-P)
% Constructor general de un pokemon en juego.
createPokemonInGame(Id, Card, Energias, Danio, Estado, Evoluciones, Turnos,
                    [enjuego, Id, Card, Energias, Danio, Estado, Evoluciones, Turnos]).

% newPokemonInGame(+Id, +Card, -P): crea un pokemon que recien entra en juego
% (sin energias, sin dano, estado normal, sin evoluciones, 0 turnos).
newPokemonInGame(Id, Card, P) :-
    createPokemonInGame(Id, Card, [], 0, none, [], 0, P).

% --- Pertenencia ------------------------------------------------------------

% isPokemonInGame(+P): verdadero si P es un pokemon en juego.
isPokemonInGame([enjuego | _]).

% --- Selectores -------------------------------------------------------------

% pigGetId(+P, -Id)
pigGetId([enjuego, Id, _, _, _, _, _, _], Id).

% pigGetCard(+P, -CartaBase)
pigGetCard([enjuego, _, Card, _, _, _, _, _], Card).

% pigGetEnergies(+P, -Energias)
pigGetEnergies([enjuego, _, _, Energias, _, _, _, _], Energias).

% pigGetDamage(+P, -Danio)
pigGetDamage([enjuego, _, _, _, Danio, _, _, _], Danio).

% pigGetStatus(+P, -Estado)
pigGetStatus([enjuego, _, _, _, _, Estado, _, _], Estado).

% pigGetEvolutions(+P, -Evoluciones)
pigGetEvolutions([enjuego, _, _, _, _, _, Evoluciones, _], Evoluciones).

% pigGetTurns(+P, -TurnosEnJuego)
pigGetTurns([enjuego, _, _, _, _, _, _, Turnos], Turnos).

% --- Modificadores ----------------------------------------------------------
% Cada uno reemplaza un campo y devuelve un pokemon en juego nuevo (inmutable).

pigSetCard([enjuego, Id, _, En, Da, Es, Ev, Tu], Card,
           [enjuego, Id, Card, En, Da, Es, Ev, Tu]).

pigSetEnergies([enjuego, Id, Ca, _, Da, Es, Ev, Tu], Energias,
               [enjuego, Id, Ca, Energias, Da, Es, Ev, Tu]).

pigSetDamage([enjuego, Id, Ca, En, _, Es, Ev, Tu], Danio,
             [enjuego, Id, Ca, En, Danio, Es, Ev, Tu]).

pigSetStatus([enjuego, Id, Ca, En, Da, _, Ev, Tu], Estado,
             [enjuego, Id, Ca, En, Da, Estado, Ev, Tu]).

pigSetEvolutions([enjuego, Id, Ca, En, Da, Es, _, Tu], Evoluciones,
                 [enjuego, Id, Ca, En, Da, Es, Evoluciones, Tu]).

pigSetTurns([enjuego, Id, Ca, En, Da, Es, Ev, _], Turnos,
            [enjuego, Id, Ca, En, Da, Es, Ev, Turnos]).
