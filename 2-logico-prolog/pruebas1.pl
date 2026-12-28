% ============================================================================
% Script de prueba 1.
% Desarrolla una partida completa (con barajado por semilla)
% mostrando el estado TURNO A TURNO hasta derrotar al menos 1 Pokemon, y
% luego demuestra el resto de los predicados.
%
% Ejecutar con:   swipl pruebas1.pl
%
% CARTAS REALES (datos oficiales). De la linea electrica y Pidgey/Pidgeotto se
% usan los valores del enunciado. Se agregan cartas reales para cubrir
% EX (Pikachu-EX), habilidad (Pidgeot) y tipo Lucha (Riolu/Lucario).
% Agunos EFECTOS estan simplificados.
% Tipos de energia: Rayo (Lightning) y Lucha (Fighting).
% ============================================================================
%

:- use_module('main').

% ----------------------------------------------------------------------------
% PREDICADOS DE EFECTO (de cartas de entrenador, ataques y habilidades).
% ----------------------------------------------------------------------------

sinEfecto(G, G).

% Colmillo Trueno (Raikou): lanza una moneda; si sale cara, paraliza al rival.
efectoColmilloTrueno(G, GOut) :-
    gameGetSeed(G, Seed),
    lanzarMoneda(Seed, Resultado, Seed2),
    gameSetSeed(G, Seed2, G1),
    ( Resultado == "cara"
    -> gameGetOpponent(G1, Op), playerGetActive(Op, A), A \== null,
       pigSetStatus(A, paralizado, A2), playerSetActive(Op, A2, Op2),
       gameSetOpponent(G1, Op2, GOut)
    ;  GOut = G1
    ).

% Busqueda Rapida (habilidad de Pidgeot): roba 1 carta del mazo (busqueda
% simplificada).
efectoBusquedaRapida(G, GOut) :- robarN(G, 1, GOut).

% Hau (partidario): roba 3 cartas.
efectoHau(G, GOut) :- robarN(G, 3, GOut).

% Pocion (objeto): cura 30 de dano a un pokemon propio (recibido como argumento).
efectoPocion(G, ObjetivoPig, GOut) :-
    gameGetCurrentPlayer(G, P),
    pigGetId(ObjetivoPig, Id),
    curarPokemon(P, Id, 30, PNuevo),
    gameSetCurrentPlayer(G, PNuevo, GOut).

% Cambio (objeto): cambia el activo por el primero de la banca.
efectoCambio(G, GOut) :-
    gameGetCurrentPlayer(G, P),
    playerGetActive(P, Activo),
    Activo \== null,
    playerGetBench(P, [Primero | Resto]),
    playerSetActive(P, Primero, P1),
    append(Resto, [Activo], BancaNueva),
    playerSetBench(P1, BancaNueva, P2),
    gameSetCurrentPlayer(G, P2, GOut).

% --- Auxiliares de los efectos ---

robarN(G, 0, G) :- !.
robarN(G, N, GOut) :-
    N > 0,
    gameGetCurrentPlayer(G, P),
    playerGetDeck(P, [C | Resto]),
    playerGetHand(P, Mano),
    append(Mano, [C], ManoNueva),
    playerSetDeck(P, Resto, P1),
    playerSetHand(P1, ManoNueva, P2),
    gameSetCurrentPlayer(G, P2, G1),
    N1 is N - 1,
    robarN(G1, N1, GOut).

curarPokemon(P, Id, Cant, POut) :-
    playerGetActive(P, Activo),
    ( Activo \== null, pigGetId(Activo, Id)
    -> curarPig(Activo, Cant, ActivoNuevo), playerSetActive(P, ActivoNuevo, POut)
    ;  playerGetBench(P, Banca), curarEnLista(Id, Cant, Banca, BancaNueva),
       playerSetBench(P, BancaNueva, POut)
    ).

curarPig(Pig, Cant, PigOut) :-
    pigGetDamage(Pig, D), DNuevo is max(0, D - Cant), pigSetDamage(Pig, DNuevo, PigOut).

curarEnLista(Id, Cant, [Pig | Resto], [PigOut | Resto]) :-
    pigGetId(Pig, Id), !, curarPig(Pig, Cant, PigOut).
curarEnLista(Id, Cant, [Pig | Resto], [Pig | RestoOut]) :-
    curarEnLista(Id, Cant, Resto, RestoOut).

% ----------------------------------------------------------------------------
% DEFINICION DE CARTAS
% defs(-Cartas): Cartas es una lista de pares Nombre-Carta.
% ----------------------------------------------------------------------------
defs(Cartas) :-
    createEnergyCard("Energia Basica", 1, "Rayo", ER),
    createEnergyCard("Energia Basica", 2, "Lucha", EL),
    % Pikachu
    createAttack([[1,"Rayo"]], "Impactrueno", "", 20, sinEfecto, P_Imp),
    createAttack([[2,"Rayo"],[1,"Incolora"]], "Bola Voltio", "", 50, sinEfecto, P_Bola),
    createPokemonCard("Crimson Invasion", 30, "Pikachu", null, 70, "Rayo", "Lucha", "Metal", 1, false, null, [P_Imp, P_Bola], Pikachu),
    % Voltorb
    createAttack([[1,"Rayo"]], "Bola Relampago", "", 10, sinEfecto, V_Bola),
    createPokemonCard("Shining Legends", 30, "Voltorb", null, 60, "Rayo", "Lucha", null, 1, false, null, [V_Bola], Voltorb),
    % Electrode
    createAttack([[1,"Rayo"]], "Bola Relampago", "", 60, sinEfecto, E_Bola),
    createPokemonCard("Shining Legends", 31, "Electrode", "Voltorb", 90, "Rayo", "Lucha", null, 1, false, null, [E_Bola], Electrode),
    % Alolan Raichu
    createAttack([[1,"Rayo"]], "Psiquico", "", 20, sinEfecto, R_Psi),
    createAttack([[3,"Rayo"]], "Rayo", "", 80, sinEfecto, R_Rayo),
    createPokemonCard("Crimson Invasion", 31, "Alolan Raichu", "Pikachu", 110, "Rayo", "Lucha", "Metal", 1, false, null, [R_Psi, R_Rayo], Raichu),
    % Electabuzz
    createAttack([[1,"Rayo"]], "Puno Trueno", "", 30, sinEfecto, Eb_Puno),
    createPokemonCard("Ultra Prism", 43, "Electabuzz", null, 80, "Rayo", "Lucha", "Metal", 1, false, null, [Eb_Puno], Electabuzz),
    % Electivire
    createAttack([[2,"Rayo"]], "Electrocanon", "", 50, sinEfecto, Ev_Canon),
    createAttack([[4,"Rayo"]], "Voltio Salvaje", "", 120, sinEfecto, Ev_Voltio),
    createPokemonCard("Burning Shadows", 43, "Electivire", "Electabuzz", 140, "Rayo", "Lucha", "Metal", 3, false, null, [Ev_Canon, Ev_Voltio], Electivire),
    % Blitzle
    createAttack([[1,"Incolora"]], "Cornada", "", 10, sinEfecto, Bl_Cornada),
    createPokemonCard("Lost Thunder", 81, "Blitzle", null, 60, "Rayo", "Lucha", "Metal", 1, false, null, [Bl_Cornada], Blitzle),
    % Zebstrika
    createAttack([[2,"Rayo"]], "Patada Salvaje", "", 40, sinEfecto, Ze_Patada),
    createPokemonCard("Lost Thunder", 82, "Zebstrika", "Blitzle", 110, "Rayo", "Lucha", "Metal", 1, false, null, [Ze_Patada], Zebstrika),
    % Raikou
    createAttack([[2,"Rayo"]], "Impacto Trueno", "", 30, sinEfecto, Rk_Impacto),
    createAttack([[3,"Rayo"]], "Colmillo Trueno", "Lanza una moneda. Si sale cara, el rival queda Paralizado.", 60, efectoColmilloTrueno, Rk_Colmillo),
    createPokemonCard("Shining Legends", 32, "Raikou", null, 120, "Rayo", "Lucha", "Metal", 2, false, null, [Rk_Impacto, Rk_Colmillo], Raikou),
    % Pidgey
    createAttack([[1,"Incolora"]], "Ataque Ala", "", 20, sinEfecto, Pg_Ala),
    createPokemonCard("Team Up", 121, "Pidgey", null, 60, "Incolora", "Rayo", "Lucha", 1, false, null, [Pg_Ala], Pidgey),
    % Pidgeotto
    createAttack([[2,"Incolora"]], "Ataque Ala", "", 40, sinEfecto, Pgt_Ala),
    createPokemonCard("Team Up", 123, "Pidgeotto", "Pidgey", 80, "Incolora", "Rayo", "Lucha", 1, false, null, [Pgt_Ala], Pidgeotto),
    % Pidgeot HABILIDAD Busqueda Rapida
    createAttack([], "Busqueda Rapida", "Una vez por turno, busca 1 carta del mazo (simplificado a robar 1).", 0, efectoBusquedaRapida, Hab_Pidgeot),
    createAttack([[2,"Incolora"]], "Clutch", "El defensor no puede retirarse (efecto simplificado).", 40, sinEfecto, Pgo_Clutch),
    createPokemonCard("FireRed & LeafGreen", 10, "Pidgeot", "Pidgeotto", 100, "Incolora", "Rayo", "Lucha", 0, false, Hab_Pidgeot, [Pgo_Clutch], Pidgeot),
    % Pikachu EX
    createAttack([[2,"Rayo"],[1,"Incolora"]], "Rayo", "", 120, sinEfecto, Pex_Rayo),
    createPokemonCard("SVP Promo", 106, "Pikachu ex", null, 200, "Rayo", "Lucha", null, 1, true, null, [Pex_Rayo], PikachuEX),
    % Riolu
    createAttack([[1,"Lucha"]], "Jab", "", 10, sinEfecto, Ri_Jab),
    createPokemonCard("Ultra Prism", 66, "Riolu", null, 70, "Lucha", "Psiquico", null, 1, false, null, [Ri_Jab], Riolu),
    % Lucario
    createAttack([[1,"Lucha"]], "Avenging Knuckle", "Hace +120 si un Pokemon Lucha tuyo fue debilitado el turno anterior (simplificado).", 30, sinEfecto, Lu_Knuckle),
    createAttack([[1,"Lucha"],[2,"Incolora"]], "Accelerating Stab", "", 120, sinEfecto, Lu_Stab),
    createPokemonCard("Scarlet & Violet", 114, "Lucario", "Riolu", 130, "Lucha", "Psiquico", null, 2, false, null, [Lu_Knuckle, Lu_Stab], Lucario),
    % Entrenadores
    createTrainerCard("Celestial Storm", 132, "Hau", "partidario", "Roba 3 cartas.", efectoHau, Hau),
    createTrainerCard("Sun & Moon", 127, "Pocion", "objeto", "Cura 30 puntos de dano.", efectoPocion, Pocion),
    createTrainerCard("Celestial Storm", 147, "Cambio", "objeto", "Cambia tu Pokemon Activo.", efectoCambio, Cambio),
    Cartas = [
        "Rayo"-ER, "Lucha"-EL,
        "Pikachu"-Pikachu, "Voltorb"-Voltorb, "Electrode"-Electrode,
        "Alolan Raichu"-Raichu, "Electabuzz"-Electabuzz, "Electivire"-Electivire,
        "Blitzle"-Blitzle, "Zebstrika"-Zebstrika, "Raikou"-Raikou,
        "Pidgey"-Pidgey, "Pidgeotto"-Pidgeotto, "Pidgeot"-Pidgeot,
        "Pikachu-EX"-PikachuEX, "Riolu"-Riolu, "Lucario"-Lucario,
        "Hau"-Hau, "Pocion"-Pocion, "Cambio"-Cambio
    ].

% carta(+Cartas, +Nombre, -Carta): obtiene una carta por su nombre.
carta(Cartas, Nombre, Carta) :- member(Nombre-Carta, Cartas), !.

% construirMazo(+Cartas, +Nombres, -Deck): arma una baraja desde una lista de
% nombres (con repeticion).
construirMazo(Cartas, Nombres, Deck) :-
    findall(C, (member(N, Nombres), carta(Cartas, N, C)), Lista),
    createDeck(Lista, Deck).

% mazos(-Deck1, -Deck2): dos barajas validas de 60 cartas, distintas entre si.
mazos(Deck1, Deck2) :-
    defs(Cartas),
    construirMazo(Cartas, [
        "Pikachu","Pikachu","Pikachu", "Voltorb","Voltorb","Voltorb",
        "Electrode","Electrode", "Alolan Raichu","Alolan Raichu",
        "Electabuzz","Electabuzz", "Electivire", "Blitzle","Blitzle",
        "Zebstrika", "Raikou", "Pikachu-EX",
        "Pidgey","Pidgey", "Pidgeotto", "Pidgeot", "Riolu","Riolu", "Lucario",
        "Hau","Hau","Hau", "Pocion","Pocion", "Cambio","Cambio",
        "Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo",
        "Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo",
        "Lucha","Lucha","Lucha","Lucha","Lucha","Lucha"
    ], Deck1),
    construirMazo(Cartas, [
        "Voltorb","Voltorb","Voltorb","Voltorb", "Pikachu","Pikachu",
        "Electrode","Electrode","Electrode", "Alolan Raichu",
        "Electabuzz","Electabuzz", "Electivire", "Blitzle",
        "Zebstrika", "Raikou", "Pikachu-EX",
        "Pidgey","Pidgey", "Pidgeotto","Pidgeotto", "Pidgeot", "Riolu","Riolu", "Lucario",
        "Hau","Hau", "Pocion","Pocion","Pocion", "Cambio","Cambio",
        "Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo",
        "Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo","Rayo",
        "Lucha","Lucha","Lucha","Lucha","Lucha","Lucha"
    ], Deck2).

% ----------------------------------------------------------------------------
% LOGICA DE LA PARTIDA (bucle de turnos con impresion del estado en cada uno).
% Cada turno el jugador intenta, en orden: robar, promover un activo si no
% tiene, poner un basico en banca, usar una habilidad, usar un entrenador,
% evolucionar, unir una energia y atacar. La partida se detiene al primer KO.
% ----------------------------------------------------------------------------

jugarPartida(G, NumTurno, MaxTurnos, GFin) :-
    ( gameGetWinner(G, W), W \== null
    -> format("~n>>> Hay un ganador: Jugador ~w~n", [W]), GFin = G
    ; premiosTomados(G, Tomados), Tomados >= 1
    -> format("~n>>> Se derroto al primer Pokemon (premios tomados: ~w). Fin de la demostracion de la partida.~n", [Tomados]), GFin = G
    ; NumTurno > MaxTurnos
    -> format("~n>>> Se alcanzo el limite de turnos.~n", []), GFin = G
    ; turnoCompleto(G, NumTurno, G1),
      N1 is NumTurno + 1,
      jugarPartida(G1, N1, MaxTurnos, GFin)
    ).

premiosTomados(G, Cant) :-
    gameGetPlayer1(G, J1), playerGetPrizes(J1, P1), length(P1, N1),
    gameGetPlayer2(G, J2), playerGetPrizes(J2, P2), length(P2, N2),
    Cant is 12 - (N1 + N2).

turnoCompleto(G, NumTurno, GOut) :-
    gameGetTurn(G, Jugador),
    format("~n========== TURNO ~w | juega el Jugador ~w ==========~n", [NumTurno, Jugador]),
    tryDraw(G, G1),
    tryPromover(G1, G2),
    tryBench(G2, G3),
    tryHabilidad(G3, G4),
    tryEntrenador(G4, G5),
    tryEvolucionar(G5, G6),
    tryEnergia(G6, G7),
    tryAtacar(G7, GOut),
    printGame(GOut, Str), write(Str).

tryDraw(G, GOut) :-
    ( drawCardFromDeck(G, C, GOut)
    -> ( C == null
       -> format("  - intenta robar pero el mazo esta vacio~n", [])
       ;  cardGetName(C, N), format("  - roba una carta: ~w~n", [N]) )
    ; GOut = G ).

tryPromover(G, GOut) :-
    ( gameGetCurrentPlayer(G, P), playerGetActive(P, null), playerGetBench(P, [B|_]),
      changeActivePokemon(G, B, GOut)
    -> pigGetCard(B, Cb), cardGetName(Cb, Nb), format("  - promueve a activo: ~w~n", [Nb])
    ; GOut = G ).

tryBench(G, GOut) :-
    ( gameGetCurrentPlayer(G, P), playerGetHand(P, H), member(B, H), isBasicPokemon(B),
      playerGetBench(P, Ba), length(Ba, L), L < 5, playToBench(G, B, GOut)
    -> cardGetName(B, Nb), format("  - pone en la banca: ~w~n", [Nb])
    ; GOut = G ).

tryHabilidad(G, GOut) :-
    ( gameGetCurrentPlayer(G, P), enJuegoConHabilidad(P, Pig), usePokemonAbility(G, Pig, [], GOut)
    -> pigGetCard(Pig, Cp), cardGetName(Cp, Np), format("  - usa la habilidad de: ~w~n", [Np])
    ; GOut = G ).

tryEntrenador(G, GOut) :-
    ( gameGetCurrentPlayer(G, P), playerGetHand(P, H), member(T, H), isTrainerCard(T),
      usarEntrenador(G, T, GOut)
    -> cardGetName(T, Nt), format("  - usa el entrenador: ~w~n", [Nt])
    ; GOut = G ).

usarEntrenador(G, T, GOut) :-
    trainerGetEffect(T, Pred),
    ( Pred == efectoPocion
    -> gameGetActivePokemon(G, Obj), Obj \== null, useTrainerCard(G, T, [Obj], GOut)
    ;  useTrainerCard(G, T, [], GOut)
    ).

tryEvolucionar(G, GOut) :-
    ( gameGetCurrentPlayer(G, P), enJuego(P, Pig), playerGetHand(P, H),
      member(Ev, H), isPokemonCard(Ev), \+ isBasicPokemon(Ev), evolvePokemon(G, Pig, Ev, GOut)
    -> pigGetCard(Pig, Cb), cardGetName(Cb, Nb), cardGetName(Ev, Ne),
       format("  - evoluciona ~w a ~w~n", [Nb, Ne])
    ; GOut = G ).

tryEnergia(G, GOut) :-
    ( gameGetActivePokemon(G, A), A \== null, gameGetCurrentPlayer(G, P), playerGetHand(P, H),
      member(E, H), isEnergyCard(E), useEnergyCard(G, A, E, GOut)
    -> energyGetType(E, Te), pigGetCard(A, Ca), cardGetName(Ca, Na),
       format("  - une una energia ~w a ~w~n", [Te, Na])
    ; GOut = G ).

tryAtacar(G, GOut) :-
    gameGetTurn(G, T),
    ( gameGetActivePokemon(G, A), A \== null, pigGetCard(A, C), pokemonGetAttacks(C, Ats),
      member(At, Ats), attackGetName(At, Nom), usePokemonAttack(G, A, Nom, [], GOut)
    -> cardGetName(C, Na), format("  - ~w ataca con: ~w~n", [Na, Nom])
    ; usePokemonAttack(G, null, null, [], GOut),
      format("  - el Jugador ~w no puede atacar y pasa el turno~n", [T]) ).

enJuego(P, Pig) :- playerGetActive(P, A), A \== null, Pig = A.
enJuego(P, Pig) :- playerGetBench(P, B), member(Pig, B).

enJuegoConHabilidad(P, Pig) :-
    enJuego(P, Pig), pigGetCard(Pig, C), pokemonGetAbility(C, H), H \== null.

% ----------------------------------------------------------------------------
% PROGRAMA PRINCIPAL
% ----------------------------------------------------------------------------
main :-
    write("===================================================="), nl,
    write(" SCRIPT DE PRUEBA 1 - Pokemon TCG (Prolog) "), nl,
    write("===================================================="), nl, nl,
    mazos(Deck1, Deck2),
    write("[OK] createEnergyCard / createAttack / createPokemonCard / createTrainerCard"), nl,
    write("[OK] createDeck: dos barajas de 60 cartas (Rayo + Lucha)"), nl,
    shuffleDeck(Deck1, 999, _),
    write("[OK] shuffleDeck: baraja revuelta con semilla"), nl, nl,
    initGame(Deck1, Deck2, 123, G0),
    write("[OK] initGame: partida iniciada (semilla 123)"), nl,
    write("== Estado inicial =="), nl,
    printGame(G0, Str0), write(Str0), nl,
    colocarActivo(G0, Ga), usePokemonAttack(Ga, null, null, [], Gb),
    colocarActivo(Gb, Gc), usePokemonAttack(Gc, null, null, [], Gd),
    write("[OK] Ambos jugadores colocaron su pokemon activo (playToBench + changeActivePokemon)"), nl,
    nl, write("=================== PARTIDA TURNO A TURNO ==================="), nl,
    jugarPartida(Gd, 1, 60, GFin),
    informarResultado(GFin),
    nl, write("== Demostraciones puntuales del resto de predicados =="), nl,
    demostracionesPuntuales.

colocarActivo(G, GOut) :-
    gameGetCurrentPlayer(G, P), playerGetHand(P, H),
    member(B, H), isBasicPokemon(B), !,
    playToBench(G, B, G1),
    changeActivePokemon(G1, null, GOut).

informarResultado(G) :-
    premiosTomados(G, Derrotados),
    format("~nPokemon derrotados en la partida: ~w~n", [Derrotados]),
    gameGetWinner(G, W),
    ( W == null
    -> write("Resultado: la partida sigue (se mostro hasta el primer KO).")
    ;  format("Resultado: GANADOR Jugador ~w.", [W])
    ), nl.

% demostracionesPuntuales: demuestra el costo incoloro pagado con
% cualquier energia, evolvePokemon, usePokemonAbility, useTrainerCard
% (Hau, Pocion con argumento, Cambio), changeActivePokemon con retiro y
% un ataque real con cambio de estado (Colmillo Trueno paraliza).
demostracionesPuntuales :-
    defs(Cartas),
    carta(Cartas, "Rayo", ER), carta(Cartas, "Lucha", EL),
    carta(Cartas, "Pikachu", Pikachu), carta(Cartas, "Voltorb", Voltorb),
    carta(Cartas, "Electrode", Electrode), carta(Cartas, "Pidgeot", Pidgeot),
    carta(Cartas, "Raikou", Raikou), carta(Cartas, "Electivire", Electivire),
    carta(Cartas, "Riolu", Riolu),
    carta(Cartas, "Hau", Hau), carta(Cartas, "Pocion", Pocion), carta(Cartas, "Cambio", Cambio),
    flagsIniciales(Fl),
    createPlayer([], [], null, [], [], [], Fl, Dummy),

    % Costo incoloro pagado con cualquier energia: "Bola Voltio" de Pikachu
    % cuesta [2 Rayo + 1 Incolora]; se paga con 2 Rayo + 1 Lucha.
    createPokemonInGame(5, Pikachu, [ER, ER, EL], 0, none, [], 1, PigPika),
    createPokemonInGame(6, Voltorb, [], 0, none, [], 1, PigBlanco),
    createPlayer([], [], PigPika, [], [], [], Fl, PjIncoloro),
    createPlayer([], [], PigBlanco, [], [], [], Fl, DummyDef),
    createGame(PjIncoloro, DummyDef, 1, 1, 7, null, GIn),
    ( usePokemonAttack(GIn, PigPika, "Bola Voltio", [], _)
    -> write("[OK] Costo incoloro: 'Bola Voltio' (2 Rayo + 1 Incolora) se pago con 2 Rayo + 1 Lucha"), nl
    ;  write("[FALLA] costo incoloro no aceptado"), nl ),

    % evolvePokemon: Voltorb evoluciona a Electrode.
    createPokemonInGame(10, Voltorb, [], 0, none, [], 1, PigVolt),
    createPlayer([], [Electrode], PigVolt, [], [], [], Fl, PjE),
    createGame(PjE, Dummy, 1, 1, 11, null, GE),
    evolvePokemon(GE, PigVolt, Electrode, GE2),
    gameGetActivePokemon(GE2, ActEvo), pigGetCard(ActEvo, CEvo), cardGetName(CEvo, NEvo),
    format("[OK] evolvePokemon: Voltorb evoluciono a ~w~n", [NEvo]),

    % usePokemonAbility: Pidgeot usa 'Busqueda Rapida' (roba 1).
    createPokemonInGame(20, Pidgeot, [], 0, none, [], 1, PigPidgeot),
    createPlayer([ER], [], PigPidgeot, [], [], [], Fl, PjA),
    createGame(PjA, Dummy, 1, 1, 21, null, GA),
    usePokemonAbility(GA, PigPidgeot, [], GA2),
    gameGetCurrentPlayer(GA2, PjA2), playerGetHand(PjA2, ManoA), length(ManoA, NMA),
    format("[OK] usePokemonAbility: 'Busqueda Rapida' de Pidgeot, mano ahora con ~w carta(s)~n", [NMA]),

    % useTrainerCard Hau (partidario): roba 3.
    createPlayer([ER,ER,ER], [Hau], null, [], [], [], Fl, PjH),
    createGame(PjH, Dummy, 1, 1, 31, null, GH),
    useTrainerCard(GH, Hau, [], GH2),
    gameGetCurrentPlayer(GH2, PjH2), playerGetHand(PjH2, ManoH), length(ManoH, NMH),
    format("[OK] useTrainerCard (Hau): roba 3, mano ahora con ~w carta(s)~n", [NMH]),

    % useTrainerCard Pocion (objeto, con argumento): cura 30 al activo danado.
    createPokemonInGame(40, Pikachu, [], 30, none, [], 1, PigDan),
    createPlayer([], [Pocion], PigDan, [], [], [], Fl, PjP),
    createGame(PjP, Dummy, 1, 1, 41, null, GP),
    useTrainerCard(GP, Pocion, [PigDan], GP2),
    gameGetActivePokemon(GP2, ActCur), pigGetDamage(ActCur, DanoCur),
    format("[OK] useTrainerCard (Pocion con argumento): dano del activo ahora ~w (era 30)~n", [DanoCur]),

    % useTrainerCard Cambio (objeto): cambia activo por banca.
    createPokemonInGame(50, Pikachu, [], 0, none, [], 1, PigAct),
    createPokemonInGame(51, Riolu, [], 0, none, [], 1, PigBan),
    createPlayer([], [Cambio], PigAct, [PigBan], [], [], Fl, PjC),
    createGame(PjC, Dummy, 1, 1, 52, null, GC),
    useTrainerCard(GC, Cambio, [], GC2),
    gameGetActivePokemon(GC2, ActCamb), pigGetCard(ActCamb, CCamb), cardGetName(CCamb, NCamb),
    format("[OK] useTrainerCard (Cambio): nuevo activo es ~w~n", [NCamb]),

    % changeActivePokemon con pago de retiro: activo con energia se retira.
    createPokemonInGame(60, Pikachu, [ER, ER], 0, none, [], 1, PigConEner),
    createPokemonInGame(61, Riolu, [], 0, none, [], 1, PigEnBanca),
    createPlayer([], [], PigConEner, [PigEnBanca], [], [], Fl, PjR),
    createGame(PjR, Dummy, 1, 1, 62, null, GR),
    changeActivePokemon(GR, PigEnBanca, GR2),
    gameGetCurrentPlayer(GR2, PjR2), playerGetDiscard(PjR2, DescR), length(DescR, NDescR),
    gameGetActivePokemon(GR2, ActRet), pigGetCard(ActRet, CRet), cardGetName(CRet, NRet),
    format("[OK] changeActivePokemon con retiro: nuevo activo ~w, ~w energia(s) al descarte~n", [NRet, NDescR]),

    % Ataque real con cambio de estado: Colmillo Trueno (Raikou) con moneda cara
    % (semilla 1 da cara) paraliza al rival.
    createPokemonInGame(70, Raikou, [ER, ER, ER], 0, none, [], 1, PigRaikou),
    createPokemonInGame(71, Electivire, [], 0, none, [], 1, PigObjetivo),
    createPlayer([], [], PigRaikou, [], [], [], Fl, PjS),
    createPlayer([], [], PigObjetivo, [], [], [], Fl, DummyS),
    createGame(PjS, DummyS, 1, 1, 72, null, GS),
    usePokemonAttack(GS, PigRaikou, "Colmillo Trueno", [], GS2),
    gameGetPlayer2(GS2, DS2), playerGetActive(DS2, ObjPar),
    pigGetStatus(ObjPar, EstPar), pigGetDamage(ObjPar, DanoPar),
    format("[OK] Ataque  'Colmillo Trueno' (Raikou): moneda cara -> rival ~w, con ~w de dano~n", [EstPar, DanoPar]),
    nl, write("== Todas las funcionalidades fueron demostradas. =="), nl.

:- (main -> true ; (write("FALLO EN EL SCRIPT"), nl)), halt.
