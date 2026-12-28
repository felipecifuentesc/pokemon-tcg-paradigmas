% ============================================================================
% TDA Deck: Este TDA se usa para representar los mazos de juego.
%
% Estructura del TDA: Representacion / Constructor / Pertenencia / Selectores.
%
% REPRESENTACION (lista etiquetada):
%   [deck, ListaDeCartas]
%
% Usa el TDA Card para validar las cartas que componen la baraja.
% ============================================================================

:- module(tdaDeck, [
    createDeck/2,
    shuffleDeck/3,
    isDeck/1,
    deckGetCards/2,
    deckSize/2
]).

:- use_module(tdaCard).
:- use_module(util).

% --- Constructor ------------------

% ----------------------------------------------------------------------------
% createDeck(+Cards, -Deck)
% Descripcion: crea una baraja a partir de una lista de cartas, aplicando las
%   reglas del juego:
%     - Debe tener exactamente 60 cartas.
%     - Maximo 4 cartas con el mismo nombre (las energias basicas no tienen
%       limite de copias).
%     - Debe incluir al menos un pokemon basico.
%   Si no se cumplen, el predicado falla.
% Tipo: constructor con validacion; usa recursion para contar copias.
% Dominio: Cards (lista Card) X Deck (Baraja)
% ----------------------------------------------------------------------------
createDeck(Cards, [deck, Cards]) :-
    length(Cards, 60),
    hayPokemonBasico(Cards),
    cumpleLimiteCopias(Cards).

% ----------------------------------------------------------------------------
% shuffleDeck(+DeckIn, +Seed, -DeckOut)
% Descripcion: revuelve las cartas de la baraja de forma determinista usando la
%   semilla. Misma semilla implica mismo resultado.
% Tipo: recursivo (recorre la lista extrayendo un elemento por paso).
% Dominio: DeckIn (Baraja) X Seed (int) X DeckOut (Baraja)
% ----------------------------------------------------------------------------
shuffleDeck([deck, Cards], Seed, [deck, Mezcladas]) :-
    mezclarCartas(Cards, Seed, Mezcladas).

% mezclarCartas(+Cards, +Seed, -Mezcladas): baraja una lista de cartas.
mezclarCartas([], _, []).
mezclarCartas(Cards, Seed, [Elegida | Resto]) :-
    randomPuro(Seed, Seed1),
    length(Cards, N),
    Indice is Seed1 mod N,
    nth0(Indice, Cards, Elegida, CardsSinElegida),
    mezclarCartas(CardsSinElegida, Seed1, Resto).

% --- Pertenencia --------------

% isDeck(+D): verdadero si D es una baraja.
isDeck([deck, _]).

% --- Selectores -------------

% deckGetCards(+Deck, -Cards): lista de cartas de la baraja.
deckGetCards([deck, Cards], Cards).

% deckSize(+Deck, -N): cantidad de cartas en la baraja.
deckSize([deck, Cards], N) :- length(Cards, N).

% --- Otros predicados-------------------------------

% hayPokemonBasico(+Cards): verdadero si en la lista hay al menos un basico.
hayPokemonBasico(Cards) :-
    member(C, Cards),
    isBasicPokemon(C),
    !.

% cumpleLimiteCopias(+Cards): verdadero si ninguna carta que NO sea energia
% aparece mas de 4 veces (por nombre). Las energias no tienen limite.
cumpleLimiteCopias(Cards) :-
    filtrarNoEnergias(Cards, NoEnergias),
    forall(member(C, NoEnergias),
           ( cardGetName(C, N),
             contarPorNombre(N, NoEnergias, Cant),
             Cant =< 4 )).

% filtrarNoEnergias(+Cards, -SinEnergias): deja fuera las cartas de energia.
filtrarNoEnergias([], []).
filtrarNoEnergias([C|Resto], Salida) :-
    isEnergyCard(C), !,
    filtrarNoEnergias(Resto, Salida).
filtrarNoEnergias([C|Resto], [C|Salida]) :-
    filtrarNoEnergias(Resto, Salida).

% contarPorNombre(+Nombre, +Cards, -Cantidad): cuenta cuantas cartas de la
% lista tienen ese nombre.
contarPorNombre(_, [], 0).
contarPorNombre(Nombre, [C|Resto], Cantidad) :-
    contarPorNombre(Nombre, Resto, CantResto),
    ( cardGetName(C, Nombre) -> Cantidad is CantResto + 1 ; Cantidad = CantResto ).
