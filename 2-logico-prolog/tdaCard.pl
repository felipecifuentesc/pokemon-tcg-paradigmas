% ============================================================================
% TDA Card: TDA para cualquier tipo de carta del juego:
% energia, pokemon y entrenador. Se distingue el subtipo con una etiqueta.
%
% Estructura del TDA: Representacion / Pertenencia / Selectores.
%
% REPRESENTACION (lista etiquetada [card, Subtipo, ...]):
%
%   Energia    : [card, energia, Expansion, Numero, Nombre]
%                  - Nombre es el tipo de energia (ej: "Agua", "Rayo").
%
%   Pokemon    : [card, pokemon, Expansion, Numero, Nombre, EvolucionaDe, Ps,
%                 Tipo, Debilidad, Resistencia, CosteRetirada, EsEX,
%                 Habilidad, Ataques]
%                  - EvolucionaDe : nombre del pokemon previo, o null si es basico
%                  - Debilidad/Resistencia/CosteRetirada : pueden ser null
%                  - EsEX : true/false
%                  - Habilidad : un TDA Attack, o null si no tiene
%                  - Ataques : lista de TDA Attack
%
%   Entrenador : [card, entrenador, Expansion, Numero, Nombre, Clase, Texto, Pred]
%                  - Clase : "partidario" u "objeto"
%                  - Pred  : predicado con la accion de la carta
%
% ============================================================================

:- module(tdaCard, [
    createEnergyCard/4,
    createPokemonCard/13,
    createTrainerCard/7,
    isCard/1,
    isEnergyCard/1,
    isPokemonCard/1,
    isTrainerCard/1,
    isBasicPokemon/1,
    cardGetExpansion/2,
    cardGetNumber/2,
    cardGetName/2,
    energyGetType/2,
    pokemonGetEvolvesFrom/2,
    pokemonGetPs/2,
    pokemonGetType/2,
    pokemonGetWeakness/2,
    pokemonGetResistance/2,
    pokemonGetRetreatCost/2,
    pokemonIsEx/2,
    pokemonGetAbility/2,
    pokemonGetAttacks/2,
    trainerGetClass/2,
    trainerGetText/2,
    trainerGetEffect/2
]).

% --- Constructores ----------

% ----------------------------------------------------------------------------
% createEnergyCard(+Expansion, +Numero, +Nombre, -EC)
% Descripcion: crea una carta de energia basica. El Nombre indica el tipo de
%              energia (ej: "Agua", "Rayo").
% Tipo: constructor.
% Dominio: Expansion (string) X Numero (int) X Nombre (string) X EC (Card)
% ----------------------------------------------------------------------------
createEnergyCard(Expansion, Numero, Nombre, [card, energia, Expansion, Numero, Nombre]).

% ----------------------------------------------------------------------------
% createPokemonCard(+Expansion, +Numero, +Nombre, +EvolucionaDe, +Ps, +Tipo,
%   +Debilidad, +Resistencia, +CosteRetirada, +EsEX, +Habilidad, +Ataques, -PC)
% Descripcion: crea una carta pokemon. EvolucionaDe es null si es basico.
%   Debilidad/Resistencia/CosteRetirada pueden ser null. Habilidad es un TDA
%   Attack o null. Validaciones del enunciado:
%     - Los PS deben ser mayor que 0.
%     - Maximo 3 ataques; si el pokemon tiene habilidad, maximo 2 ataques.
%   Si no se cumplen, el predicado falla.
% Tipo: constructor con validacion directa.
% Dominio: Expansion (string) X Numero (int) X Nombre (string) X
%   EvolucionaDe (string|null) X Ps (int) X Tipo (string) X Debilidad (string|null)
%   X Resistencia (string|null) X CosteRetirada (int|null) X EsEX (boolean) X
%   Habilidad (Attack|null) X Ataques (lista Attack) X PC (Card)
% ----------------------------------------------------------------------------
createPokemonCard(Expansion, Numero, Nombre, EvolucionaDe, Ps, Tipo, Debilidad,
                  Resistencia, CosteRetirada, EsEX, Habilidad, Ataques,
                  [card, pokemon, Expansion, Numero, Nombre, EvolucionaDe, Ps,
                   Tipo, Debilidad, Resistencia, CosteRetirada, EsEX, Habilidad,
                   Ataques]) :-
    integer(Ps), Ps > 0,
    ( Habilidad == null -> MaxAtaques = 3 ; isAttack(Habilidad), MaxAtaques = 2 ),
    length(Ataques, NAtaques),
    NAtaques =< MaxAtaques.

% ----------------------------------------------------------------------------
% createTrainerCard(+Expansion, +Numero, +Nombre, +Tipo, +Texto, +Pred, -C)
%   [RF05]
% Descripcion: crea una carta de entrenador. Tipo es "partidario" u "objeto".
%   Texto es la descripcion del efecto y Pred el predicado que lo realiza.
% Tipo: constructor con validacion directa.
% Dominio: Expansion (string) X Numero (int) X Nombre (string) X Tipo (string)
%   X Texto (string) X Pred (predicado) X C (Card)
% ----------------------------------------------------------------------------
createTrainerCard(Expansion, Numero, Nombre, Tipo, Texto, Pred,
                  [card, entrenador, Expansion, Numero, Nombre, Tipo, Texto, Pred]) :-
    ( Tipo == "partidario" ; Tipo == "objeto" ).

% --- Pertenencia ----------

% isCard(+C): verdadero si C es cualquier carta.
isCard([card | _]).

% isEnergyCard(+C): verdadero si C es una carta de energia.
isEnergyCard([card, energia | _]).

% isPokemonCard(+C): verdadero si C es una carta pokemon.
isPokemonCard([card, pokemon | _]).

% isTrainerCard(+C): verdadero si C es una carta de entrenador.
isTrainerCard([card, entrenador | _]).

% isBasicPokemon(+C): verdadero si C es un pokemon basico (no evoluciona de otro).
isBasicPokemon(C) :-
    isPokemonCard(C),
    pokemonGetEvolvesFrom(C, null).

% --- Selectores comunes-----
% Expansion, Numero y Nombre estan en la misma posicion para los tres subtipos.

% cardGetExpansion(+C, -Expansion)
cardGetExpansion([card, _Sub, Expansion, _Num, _Nom | _], Expansion).

% cardGetNumber(+C, -Numero)
cardGetNumber([card, _Sub, _Exp, Numero, _Nom | _], Numero).

% cardGetName(+C, -Nombre)
cardGetName([card, _Sub, _Exp, _Num, Nombre | _], Nombre).

% --- Selectores de energia --------------------------------------------------

% energyGetType(+C, -Tipo): el tipo de la energia.
energyGetType([card, energia, _, _, Tipo], Tipo).

% --- Selectores de pokemon --------------------------------------------------

% pokemonGetEvolvesFrom(+C, -Nombre): nombre del pokemon del que evoluciona (o null).
pokemonGetEvolvesFrom([card, pokemon, _, _, _, EvolucionaDe, _, _, _, _, _, _, _, _], EvolucionaDe).

% pokemonGetPs(+C, -Ps): puntos de salud.
pokemonGetPs([card, pokemon, _, _, _, _, Ps, _, _, _, _, _, _, _], Ps).

% pokemonGetType(+C, -Tipo): tipo elemental del pokemon.
pokemonGetType([card, pokemon, _, _, _, _, _, Tipo, _, _, _, _, _, _], Tipo).

% pokemonGetWeakness(+C, -Debilidad): tipo al que es debil (o null).
pokemonGetWeakness([card, pokemon, _, _, _, _, _, _, Debilidad, _, _, _, _, _], Debilidad).

% pokemonGetResistance(+C, -Resistencia): tipo al que resiste (o null).
pokemonGetResistance([card, pokemon, _, _, _, _, _, _, _, Resistencia, _, _, _, _], Resistencia).

% pokemonGetRetreatCost(+C, -Coste): cantidad de energias para retirarse (o null).
pokemonGetRetreatCost([card, pokemon, _, _, _, _, _, _, _, _, CosteRetirada, _, _, _], CosteRetirada).

% pokemonIsEx(+C, -EsEX): true/false segun si es pokemon EX.
pokemonIsEx([card, pokemon, _, _, _, _, _, _, _, _, _, EsEX, _, _], EsEX).

% pokemonGetAbility(+C, -Habilidad): TDA Attack de la habilidad, o null.
pokemonGetAbility([card, pokemon, _, _, _, _, _, _, _, _, _, _, Habilidad, _], Habilidad).

% pokemonGetAttacks(+C, -Ataques): lista de ataques del pokemon.
pokemonGetAttacks([card, pokemon, _, _, _, _, _, _, _, _, _, _, _, Ataques], Ataques).

% --- Selectores de entrenador -----------------------------------------------

% trainerGetClass(+C, -Clase): "partidario" u "objeto".
trainerGetClass([card, entrenador, _, _, _, Clase, _, _], Clase).

% trainerGetText(+C, -Texto): descripcion textual de la carta.
trainerGetText([card, entrenador, _, _, _, _, Texto, _], Texto).

% trainerGetEffect(+C, -Pred): predicado con la accion de la carta.
trainerGetEffect([card, entrenador, _, _, _, _, _, Pred], Pred).
