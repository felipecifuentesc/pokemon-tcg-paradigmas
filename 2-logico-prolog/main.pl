% ============================================================================
% Archivo Main: Reune los TDA mediante reexport (en vez de use_module)
% para facilitar las llamadas de archivos de prueba.
% ============================================================================
%

:- module(main, [
    initGame/4,
    printGame/2,
    playToBench/3,
    changeActivePokemon/3,
    drawCardFromDeck/3,
    useEnergyCard/4,
    evolvePokemon/4,
    useTrainerCard/4,
    usePokemonAbility/4,
    usePokemonAttack/5
]).

% Se reexportan los TDA para que sus predicados queden disponibles

:- reexport(util).
:- reexport(tdaAttack).
:- reexport(tdaCard).
:- reexport(tdaDeck).
:- reexport(tdaPlayer).
:- reexport(tdaGame).
:- reexport(tdaPokemonInGame).

% ============================================================================
% PREDICADOS DE FLUJO DE JUEGO
% ============================================================================

% ----------------------------------------------------------------------------
% initGame(+DeckJugador1, +DeckJugador2, +Seed, -Game)
% Descripcion: prepara una partida nueva:
%   1. Baraja ambos mazos usando la semilla.
%   2. Cada jugador roba 7 cartas; si no tiene un pokemon basico, se vuelve a
%      barajar su mazo completo y roba otras 7 (se repite hasta lograrlo).
%   3. Cada jugador pone las siguientes 6 cartas como premios.
%   4. Se lanza una moneda (con semilla) para decidir quien parte.
%   El pokemon activo queda en null (cada jugador lo coloca en su primer turno).
% Tipo: composición
% Dominio: DeckJ1 (Deck) X DeckJ2 (Deck) X Seed (int) X Game (Juego)
% ----------------------------------------------------------------------------
initGame(DeckJ1, DeckJ2, Seed, Game) :-
    shuffleDeck(DeckJ1, Seed, [deck, Cards1]),
    randomPuro(Seed, SemillaB),
    shuffleDeck(DeckJ2, SemillaB, [deck, Cards2]),
    robarManoInicial(Cards1, SemillaB, Mano1, Resto1, S1),
    robarManoInicial(Cards2, S1, Mano2, Resto2, S2),
    repartirPremios(Resto1, Premios1, Mazo1),
    repartirPremios(Resto2, Premios2, Mazo2),
    flagsIniciales(Flags),
    createPlayer(Mazo1, Mano1, null, [], [], Premios1, Flags, J1),
    createPlayer(Mazo2, Mano2, null, [], [], Premios2, Flags, J2),
    lanzarMoneda(S2, Resultado, S3),
    ( Resultado == "cara" -> Turno = 1 ; Turno = 2 ),
    createGame(J1, J2, Turno, S3, 0, null, Game).

% robarManoInicial(+Cards, +Seed, -Mano, -Resto, -SeedOut)
% Toma las primeras 7 cartas. Si no hay un pokemon basico entre ellas, baraja de
% nuevo el mazo completo y reintenta.
robarManoInicial(Cards, Seed, ManoFinal, RestoFinal, SeedFinal) :-
    length(Mano, 7),
    append(Mano, Resto, Cards),
    ( ( member(C, Mano), isBasicPokemon(C) )
    -> ManoFinal = Mano, RestoFinal = Resto, SeedFinal = Seed
    ;  randomPuro(Seed, Seed1),
       shuffleDeck([deck, Cards], Seed1, [deck, Cards2]),
       robarManoInicial(Cards2, Seed1, ManoFinal, RestoFinal, SeedFinal)
    ).

% repartirPremios(+Cards, -Premios, -Mazo): separa las primeras 6 como premios.
repartirPremios(Cards, Premios, Mazo) :-
    length(Premios, 6),
    append(Premios, Mazo, Cards).

% ----------------------------------------------------------------------------
% printGame(+Game, -Str)
% Descripcion: arma un unico string (con \n y \t) que describe el estado
% del juego, para luego mostrarlo con display/displayln.
% Muestra para cada jugador: pokemon activo, banca, cantidad/cartas de
% mano (las cartas solo del jugador en turno; del rival solo la
% cantidad), numero de premios y de mazo, y los nombres de la pila de
% descarte. De los pokemon muestra nombre, tipo, PS, si es basico o
% evolucion, energias unidas, dano, debilidad, resistencia y estado.
% Tipo: composicion.
% Dominio: Game (Juego) X Str (string)
% ----------------------------------------------------------------------------
%
printGame(Game, Str) :-
    gameGetTurn(Game, Turno),
    gameGetPlayer1(Game, J1),
    gameGetPlayer2(Game, J2),
    jugadorToStr(J1, 1, Turno, StrJ1),
    jugadorToStr(J2, 2, Turno, StrJ2),
    atomic_list_concat([
        "===== ESTADO DEL JUEGO =====\n",
        "Es el turno del Jugador ", Turno, "\n\n",
        StrJ1, "\n",
        StrJ2,
        "============================\n"
    ], Atomo),
    atom_string(Atomo, Str).

% jugadorToStr(+Player, +Num, +Turno, -Str): descripcion de un jugador.
jugadorToStr(Player, Num, Turno, Str) :-
    playerGetActive(Player, Activo),
    playerGetBench(Player, Banca),
    playerGetHand(Player, Mano),
    playerGetDeck(Player, Mazo),
    playerGetDiscard(Player, Descarte),
    playerGetPrizes(Player, Premios),
    activoToStr(Activo, ActivoStr),
    bancaToStr(Banca, BancaStr),
    manoToStr(Mano, Num, Turno, ManoStr),
    length(Premios, NPremios),
    length(Mazo, NMazo),
    listaNombresCartas(Descarte, DescarteStr),
    atomic_list_concat([
        "--- Jugador ", Num, " ---\n",
        "Activo: ", ActivoStr, "\n",
        "Banca:\n", BancaStr,
        ManoStr,
        "Premios: ", NPremios, " | Mazo: ", NMazo, "\n",
        "Descarte: ", DescarteStr, "\n"
    ], Str).

% activoToStr(+Activo, -Str): describe el pokemon activo (o indica que no hay).
activoToStr(null, "(sin pokemon activo)").
activoToStr(Pig, Str) :- isPokemonInGame(Pig), pigToStr(Pig, Str).

% bancaToStr(+Banca, -Str): describe la lista de pokemon en banca.
bancaToStr([], "  (banca vacia)\n").
bancaToStr([P|Resto], Str) :-
    P \== [],
    pigToStr(P, S1),
    bancaToStr(Resto, S2),
    ( S2 == "  (banca vacia)\n" -> Cola = "" ; Cola = S2 ),
    atomic_list_concat(["  - ", S1, "\n", Cola], Str).

% manoToStr(+Mano, +Num, +Turno, -Str): muestra las cartas de la mano solo si
% el jugador es el del turno. Del rival solo muestra la cantidad.
manoToStr(Mano, Num, Turno, Str) :-
    length(Mano, N),
    ( Num =:= Turno
    -> listaNombresCartas(Mano, Nombres),
       atomic_list_concat(["Mano (", N, "): ", Nombres, "\n"], Str)
    ;  atomic_list_concat(["Mano: ", N, " cartas (ocultas)\n"], Str)
    ).

% pigToStr(+PokemonInGame, -Str): descripcion detallada de un pokemon en juego.
pigToStr(Pig, Str) :-
    pigGetCard(Pig, Card),
    cardGetName(Card, Nombre),
    pokemonGetType(Card, Tipo),
    pokemonGetPs(Card, PsMax),
    pigGetDamage(Pig, Danio),
    PsRest is PsMax - Danio,
    pokemonGetEvolvesFrom(Card, Evo),
    ( Evo == null -> Clase = "Basico" ; Clase = "Evolucion" ),
    pigGetEnergies(Pig, Energias),
    length(Energias, NEner),
    tiposEnergiasToStr(Energias, TiposStr),
    pokemonGetWeakness(Card, Deb),
    pokemonGetResistance(Card, Res),
    pigGetStatus(Pig, Estado),
    format(string(Str),
        "~w [~w] PS ~w/~w (~w) | energias: ~w (~w) | dano: ~w | debilidad: ~w | resistencia: ~w | estado: ~w",
        [Nombre, Tipo, PsRest, PsMax, Clase, NEner, TiposStr, Danio, Deb, Res, Estado]).

% listaNombresCartas(+Cards, -Str): nombres de las cartas separados por coma.
listaNombresCartas([], "(ninguna)").
listaNombresCartas([C|Resto], Str) :-
    findall(N, (member(X, [C|Resto]), cardGetName(X, N)), Nombres),
    atomic_list_concat(Nombres, ", ", Str).

% tiposEnergiasToStr(+Energias, -Str): tipos de las energias separados por coma.
tiposEnergiasToStr([], "-").
tiposEnergiasToStr([E|Resto], Str) :-
    findall(T, (member(X, [E|Resto]), energyGetType(X, T)), Tipos),
    atomic_list_concat(Tipos, ",", Str).

% ----------------------------------------------------------------------------
% playToBench(+GameIn, +Card, -GameOut)
% Descripcion: pone un pokemon basico de la mano del jugador en turno en su
%   banca. Solo se permite si:
%     - la carta esta en la mano del jugador y es un pokemon basico, y
%     - la banca tiene espacio (maximo 5 pokemon).
%   El pokemon entra como una "carta en juego" nueva, con un Id unico.
% Tipo: composicion
% Dominio: GameIn (Juego) X Card (Card) X GameOut (Juego)
% ----------------------------------------------------------------------------
playToBench(GameIn, Card, GameOut) :-
    gameGetCurrentPlayer(GameIn, P),
    playerGetHand(P, Mano),
    select(Card, Mano, ManoSinCarta),
    isBasicPokemon(Card),
    playerGetBench(P, Banca),
    length(Banca, NBanca),
    NBanca < 5,
    gameGetIdCounter(GameIn, Id),
    newPokemonInGame(Id, Card, Pig),
    append(Banca, [Pig], BancaNueva),
    playerSetHand(P, ManoSinCarta, P1),
    playerSetBench(P1, BancaNueva, P2),
    marcarOtraAccion(P2, P3),
    gameSetCurrentPlayer(GameIn, P3, G1),
    IdNuevo is Id + 1,
    gameSetIdCounter(G1, IdNuevo, GameOut).

% marcarOtraAccion(+Player, -PlayerOut): marca que el jugador ya realizo una
% accion (distinta de robar) en su turno. Sirve para la regla de que robar
% debe ser la primera accion del turno.
marcarOtraAccion(Player, PlayerOut) :-
    playerGetFlags(Player, Flags),
    flagSetOtraAccion(Flags, true, FlagsNuevas),
    playerSetFlags(Player, FlagsNuevas, PlayerOut).

% ----------------------------------------------------------------------------
% changeActivePokemon(+GameIn, +PokemonInBenchCard, -GameOut)
% Descripcion: pasa un pokemon de la banca al frente como pokemon activo.
%   - Si ya hay un pokemon activo, este se retira a la banca pagando su coste
%     de retirada: se descartan tantas energias como indique el coste (van a la
%     pila de descarte). Si no tiene suficientes energias, la accion falla.
%   - Si no hay pokemon activo (inicio o tras un KO), se promueve directamente
%     sin coste. Pasar 'null' como segundo argumento promueve el primero de la
%     banca.
%   El pokemon de banca se identifica por su Id (carta en juego).
% Tipo: composicion.
% Dominio: GameIn (Juego) X PokemonInBenchCard (PokemonInGame|null) X GameOut
% ----------------------------------------------------------------------------

% Caso inicial: no hay activo y se pasa null pone el primero de la
% banca.
changeActivePokemon(GameIn, null, GameOut) :-
    gameGetCurrentPlayer(GameIn, P),
    playerGetActive(P, null),
    playerGetBench(P, [Primero | RestoBanca]),
    playerSetActive(P, Primero, P1),
    playerSetBench(P1, RestoBanca, P2),
    marcarOtraAccion(P2, P3),
    gameSetCurrentPlayer(GameIn, P3, GameOut).

% Caso general: el segundo argumento es un pokemon en juego de la banca.
changeActivePokemon(GameIn, BenchPig, GameOut) :-
    BenchPig \== null,
    gameGetCurrentPlayer(GameIn, P),
    playerGetBench(P, Banca),
    pigGetId(BenchPig, Id),
    seleccionarPorId(Id, Banca, PigBanca, BancaSinPig),
    playerGetActive(P, Activo),
    ( Activo == null
    -> % No hay activo: promocion directa, sin coste de retirada.
       playerSetActive(P, PigBanca, P1),
       playerSetBench(P1, BancaSinPig, P2),
       PFinal = P2
    ;  % Hay activo: se retira a la banca pagando su coste en energias.
       pigGetCard(Activo, CartaActiva),
       pokemonGetRetreatCost(CartaActiva, Coste0),
       ( Coste0 == null -> Coste = 0 ; Coste = Coste0 ),
       pigGetEnergies(Activo, Energias),
       length(Energias, NEnergias),
       NEnergias >= Coste,
       quitarNEnergias(Energias, Coste, EnergiasRestantes, EnergiasDescartadas),
       pigSetEnergies(Activo, EnergiasRestantes, ActivoRetirado),
       playerSetActive(P, PigBanca, P1),
       append(BancaSinPig, [ActivoRetirado], BancaConRetirado),
       playerSetBench(P1, BancaConRetirado, P2),
       playerGetDiscard(P2, Descarte),
       append(Descarte, EnergiasDescartadas, DescarteNuevo),
       playerSetDiscard(P2, DescarteNuevo, PFinal)
    ),
    marcarOtraAccion(PFinal, PMarcado),
    gameSetCurrentPlayer(GameIn, PMarcado, GameOut).

% seleccionarPorId(+Id, +ListaPigs, -Pig, -Resto): extrae de la lista el
% pokemon en juego cuyo Id coincide.
seleccionarPorId(Id, [P | Resto], P, Resto) :-
    pigGetId(P, Id), !.
seleccionarPorId(Id, [P | Resto], Pig, [P | RestoSin]) :-
    seleccionarPorId(Id, Resto, Pig, RestoSin).

% quitarNEnergias(+Energias, +N, -Restantes, -Quitadas): separa las primeras N
% energias (las quitadas van al descarte al pagar el retiro).
quitarNEnergias(Energias, N, Restantes, Quitadas) :-
    length(Quitadas, N),
    append(Quitadas, Restantes, Energias).

% ----------------------------------------------------------------------------
% drawCardFromDeck(+GameIn, -CardObtained, -GameOut)
% Descripcion: el jugador en turno roba la primera carta de su mazo.
%   - Solo se permite como primera accion del turno (no haber robado ni hecho
%     otra accion todavia).
%   - La carta robada pasa a la mano y se marca que ya robo.
%   - Si el mazo esta vacio, el oponente gana la partida: se devuelve null como
%     carta y el juego queda con el ganador fijado.
% Tipo: composicion.
% Dominio: GameIn (Juego) X CardObtained (Card|null) X GameOut (Juego)
% ----------------------------------------------------------------------------
drawCardFromDeck(GameIn, CardObtained, GameOut) :-
    gameGetCurrentPlayer(GameIn, P),
    playerGetFlags(P, Flags),
    \+ flagHaRobado(Flags),
    \+ flagOtraAccion(Flags),
    playerGetDeck(P, Mazo),
    ( Mazo == []
    -> % Mazo vacio: gana el oponente.
       CardObtained = null,
       gameGetTurn(GameIn, Turno),
       ( Turno =:= 1 -> Ganador = 2 ; Ganador = 1 ),
       gameSetWinner(GameIn, Ganador, GameOut)
    ;  Mazo = [CardObtained | MazoResto],
       playerGetHand(P, Mano),
       append(Mano, [CardObtained], ManoNueva),
       playerSetDeck(P, MazoResto, P1),
       playerSetHand(P1, ManoNueva, P2),
       flagSetHaRobado(Flags, true, FlagsNuevas),
       playerSetFlags(P2, FlagsNuevas, P3),
       gameSetCurrentPlayer(GameIn, P3, GameOut)
    ).

% === Helpers para ubicar y actualizar pokemon en juego ===============
% Predicados de apoyo para localizar o reemplazar un pokemon en juego
% (activo o de banca) por su Id. Los usan useEnergyCard, evolvePokemon,
% usePokemonAttack.

% encontrarPig(+Player, +Id, -Pig): obtiene el pokemon en juego (activo o de
% banca) cuyo Id coincide.
encontrarPig(Player, Id, Pig) :-
    playerGetActive(Player, Activo),
    ( Activo \== null, pigGetId(Activo, Id)
    -> Pig = Activo
    ;  playerGetBench(Player, Banca),
       member(Pig, Banca),
       pigGetId(Pig, Id)
    ).

% actualizarPig(+Player, +Id, +PigNuevo, -PlayerOut): reemplaza el pokemon en
% juego con ese Id (sea activo o de banca) por PigNuevo.
actualizarPig(Player, Id, PigNuevo, PlayerOut) :-
    playerGetActive(Player, Activo),
    ( Activo \== null, pigGetId(Activo, Id)
    -> playerSetActive(Player, PigNuevo, PlayerOut)
    ;  playerGetBench(Player, Banca),
       reemplazarPorId(Id, PigNuevo, Banca, BancaNueva),
       playerSetBench(Player, BancaNueva, PlayerOut)
    ).

% reemplazarPorId(+Id, +PigNuevo, +Lista, -ListaNueva)
reemplazarPorId(Id, PigNuevo, [P | Resto], [PigNuevo | Resto]) :-
    pigGetId(P, Id), !.
reemplazarPorId(Id, PigNuevo, [P | Resto], [P | RestoNuevo]) :-
    reemplazarPorId(Id, PigNuevo, Resto, RestoNuevo).

% ----------------------------------------------------------------------------
% useEnergyCard(+GameIn, +PokemonCard, +EnergyCard, -GameOut)
% Descripcion: une una carta de energia de la mano a un pokemon en juego del
%   jugador actual (activo o de banca).
%   - Solo se permite 1 vez por turno.
%   - La energia debe estar en la mano del jugador.
%   - El pokemon (carta en juego, identificado por Id) debe estar en juego.
% Tipo: composicion.
% Dominio: GameIn (Juego) X PokemonCard (PokemonInGame) X EnergyCard (Card) X
%          GameOut (Juego)
% ----------------------------------------------------------------------------
useEnergyCard(GameIn, PokemonCard, EnergyCard, GameOut) :-
    gameGetCurrentPlayer(GameIn, P),
    playerGetFlags(P, Flags),
    \+ flagEnergiaColocada(Flags),
    isEnergyCard(EnergyCard),
    playerGetHand(P, Mano),
    select(EnergyCard, Mano, ManoSin),
    pigGetId(PokemonCard, Id),
    encontrarPig(P, Id, Pig),
    pigGetEnergies(Pig, Energias),
    append(Energias, [EnergyCard], EnergiasNuevas),
    pigSetEnergies(Pig, EnergiasNuevas, PigNuevo),
    playerSetHand(P, ManoSin, P1),
    actualizarPig(P1, Id, PigNuevo, P2),
    flagSetEnergiaColocada(Flags, true, FlagsNuevas),
    playerSetFlags(P2, FlagsNuevas, P3),
    marcarOtraAccion(P3, P4),
    gameSetCurrentPlayer(GameIn, P4, GameOut).

% ----------------------------------------------------------------------------
% evolvePokemon(+GameIn, +PokemonInGameCard, +EvolucionCard, -GameOut)
% Descripcion: coloca una carta de evolucion de la mano sobre un pokemon en
%   juego del jugador actual (activo o de banca).
%   - El pokemon a evolucionar debe llevar al menos 1 turno en juego.
%   - La carta de evolucion debe ser compatible: su campo "EvolucionaDe" debe
%     coincidir con el nombre del pokemon que se evoluciona.
%   La carta de evolucion pasa a ser la carta de arriba; la anterior se guarda
%   en la pila de evoluciones. Se conservan las energias y el dano. Al
%   evolucionar se limpia el estado y se reinician los turnos en juego (el
%   nuevo escalon recien entra, por lo que no puede volver a evolucionar este
%   turno).
% Tipo: composicion.
% Dominio: GameIn (Juego) X PokemonInGameCard (PokemonInGame) X
%          EvolucionCard (Card) X GameOut (Juego)
% ----------------------------------------------------------------------------
evolvePokemon(GameIn, PokemonInGameCard, EvolucionCard, GameOut) :-
    gameGetCurrentPlayer(GameIn, P),
    isPokemonCard(EvolucionCard),
    playerGetHand(P, Mano),
    select(EvolucionCard, Mano, ManoSin),
    pigGetId(PokemonInGameCard, Id),
    encontrarPig(P, Id, Pig),
    pigGetTurns(Pig, Turnos),
    Turnos >= 1,
    pigGetCard(Pig, CartaActual),
    cardGetName(CartaActual, NombreActual),
    pokemonGetEvolvesFrom(EvolucionCard, NombrePrevio),
    NombrePrevio == NombreActual,
    pigGetEvolutions(Pig, Evoluciones),
    pigSetCard(Pig, EvolucionCard, Pig1),
    pigSetEvolutions(Pig1, [CartaActual | Evoluciones], Pig2),
    pigSetStatus(Pig2, none, Pig3),
    pigSetTurns(Pig3, 0, Pig4),
    playerSetHand(P, ManoSin, P1),
    actualizarPig(P1, Id, Pig4, P2),
    marcarOtraAccion(P2, P3),
    gameSetCurrentPlayer(GameIn, P3, GameOut).

% aplicarEfecto(+Pred, +GameIn, +AdditionalArgs, -GameOut)
% Ejecuta el predicado asociado a una carta de entrenador o a un ataque. El
% predicado recibe el juego, los argumentos adicionales y devuelve el juego
% modificado: Pred(GameIn, Arg1, ..., ArgN, GameOut). Se invoca en el modulo
% 'user', que es donde el script de pruebas define estos predicados.
% Estrategia: construccion dinamica del objetivo con =.. (univ) y call.
aplicarEfecto(Pred, GameIn, AdditionalArgs, GameOut) :-
    append([GameIn | AdditionalArgs], [GameOut], TodosLosArgs),
    Goal =.. [Pred | TodosLosArgs],
    call(user:Goal).

% ----------------------------------------------------------------------------
% useTrainerCard(+GameIn, +TrainerCard, +AdditionalArgs, -GameOut)
% Descripcion: usa una carta de entrenador de la mano del jugador, ejecutando
%   su predicado asociado (que recibe el juego y los argumentos adicionales).
%   - Las cartas "partidario" se pueden usar solo 1 vez por turno; las "objeto"
%     son ilimitadas.
%   - Tras usarse, la carta va a la pila de descarte.
% Tipo: composicion.
% Dominio: GameIn (Juego) X TrainerCard (Card) X AdditionalArgs (lista) X
%          GameOut (Juego)
% ----------------------------------------------------------------------------
useTrainerCard(GameIn, TrainerCard, AdditionalArgs, GameOut) :-
    isTrainerCard(TrainerCard),
    gameGetCurrentPlayer(GameIn, P),
    playerGetHand(P, Mano),
    select(TrainerCard, Mano, ManoSin),
    trainerGetClass(TrainerCard, Clase),
    playerGetFlags(P, Flags),
    ( Clase == "partidario"
    -> \+ flagPartidarioUsado(Flags),
       flagSetPartidarioUsado(Flags, true, Flags1)
    ;  Flags1 = Flags
    ),
    playerGetDiscard(P, Descarte),
    append(Descarte, [TrainerCard], DescarteNuevo),
    playerSetHand(P, ManoSin, P1),
    playerSetDiscard(P1, DescarteNuevo, P2),
    playerSetFlags(P2, Flags1, P3),
    marcarOtraAccion(P3, P4),
    gameSetCurrentPlayer(GameIn, P4, GameMid),
    trainerGetEffect(TrainerCard, Pred),
    aplicarEfecto(Pred, GameMid, AdditionalArgs, GameOut).

% ----------------------------------------------------------------------------
% usePokemonAbility(+GameIn, +PokemonCard, +AdditionalArgs, -GameOut)
% Descripcion: usa la habilidad de un pokemon en juego del jugador actual
%   (activo o de banca), ejecutando su predicado asociado. Las habilidades no
%   cuestan energia. El pokemon debe efectivamente tener una habilidad.
% Tipo: composicion.
% Dominio: GameIn (Juego) X PokemonCard (PokemonInGame) X AdditionalArgs (lista)
%          X GameOut (Juego)
% ----------------------------------------------------------------------------
usePokemonAbility(GameIn, PokemonCard, AdditionalArgs, GameOut) :-
    gameGetCurrentPlayer(GameIn, P),
    pigGetId(PokemonCard, Id),
    encontrarPig(P, Id, Pig),
    pigGetCard(Pig, Carta),
    pokemonGetAbility(Carta, Habilidad),
    Habilidad \== null,
    attackGetEffect(Habilidad, Pred),
    marcarOtraAccion(P, PMarcado),
    gameSetCurrentPlayer(GameIn, PMarcado, GameMid),
    aplicarEfecto(Pred, GameMid, AdditionalArgs, GameOut).

% ----------------------------------------------------------------------------
% usePokemonAttack(+GameIn, +PokemonCard, +AttackName, +AdditionalArgs, -GameOut)
% Descripcion: el pokemon activo del jugador actual usa uno de sus ataques.
%   - Pasar turno: usePokemonAttack(G, null, null, [], GOut) termina el turno
%     sin atacar (procesa fin de turno y cambia de jugador).
%   - Atacar: valida que el pokemon indicado sea el activo, que no este dormido
%     ni paralizado, y que tenga las energias (cantidad y tipo) que pide el
%     ataque. Si esta confundido, lanza una moneda: cruz -> se hace 30 de dano a
%     si mismo y el ataque no surte efecto.
%   - Se ejecuta primero el efecto asociado al ataque y luego se aplica el dano
%     base al activo rival, considerando debilidad (x2) y resistencia (-30).
%   - Si el activo rival queda en 0 PS: se descarta junto a sus energias y
%     evoluciones, el atacante toma 1 carta de premio (2 si el rival es EX) y se
%     revisan las condiciones de victoria.
%   Atacar o pasar siempre termina el turno del jugador.
% Tipo: composicion.
% Dominio: GameIn (Juego) X PokemonCard (PokemonInGame|null) X AttackName
%          (string|null) X AdditionalArgs (lista) X GameOut (Juego)
% ----------------------------------------------------------------------------

% Pasar el turno.
usePokemonAttack(GameIn, null, null, _AdditionalArgs, GameOut) :-
    !,
    endTurnAndSwitch(GameIn, GameOut).

% Atacar con el pokemon activo.
usePokemonAttack(GameIn, PokemonCard, AttackName, AdditionalArgs, GameOut) :-
    PokemonCard \== null,
    gameGetCurrentPlayer(GameIn, P),
    playerGetActive(P, Activo),
    Activo \== null,
    pigGetId(Activo, IdActivo),
    pigGetId(PokemonCard, IdActivo),
    pigGetStatus(Activo, Estado),
    Estado \== dormido,
    Estado \== paralizado,
    pigGetCard(Activo, CartaAtacante),
    pokemonGetType(CartaAtacante, TipoAtacante),
    pokemonGetAttacks(CartaAtacante, Ataques),
    buscarAtaquePorNombre(AttackName, Ataques, Ataque),
    attackGetCost(Ataque, Costo),
    pigGetEnergies(Activo, Energias),
    verificarCosto(Costo, Energias),
    ( Estado == confundido
    -> gameGetSeed(GameIn, Seed),
       lanzarMoneda(Seed, Resultado, Seed2),
       gameSetSeed(GameIn, Seed2, GameSeed),
       ( Resultado == "cara"
       -> ejecutarAtaque(GameSeed, Ataque, TipoAtacante, AdditionalArgs, GameTrasAtaque)
       ;  autoDanioConfusion(GameSeed, GameTrasAtaque)
       )
    ;  ejecutarAtaque(GameIn, Ataque, TipoAtacante, AdditionalArgs, GameTrasAtaque)
    ),
    endTurnAndSwitch(GameTrasAtaque, GameOut).

% buscarAtaquePorNombre(+Nombre, +Ataques, -Ataque): busca el ataque por nombre.
buscarAtaquePorNombre(Nombre, [A | _], A) :-
    attackGetName(A, Nombre), !.
buscarAtaquePorNombre(Nombre, [_ | Resto], A) :-
    buscarAtaquePorNombre(Nombre, Resto, A).

% ejecutarAtaque(+GameIn, +Ataque, +TipoAtacante, +AdditionalArgs, -GameOut)
% Ejecuta el efecto del ataque y luego aplica el dano base al rival.
ejecutarAtaque(GameIn, Ataque, TipoAtacante, AdditionalArgs, GameOut) :-
    attackGetEffect(Ataque, Pred),
    aplicarEfecto(Pred, GameIn, AdditionalArgs, GameEfecto),
    attackGetDamage(Ataque, DanioBase),
    aplicarDanioAlOponente(GameEfecto, DanioBase, TipoAtacante, GameOut).

% aplicarDanioAlOponente(+GameIn, +DanioBase, +TipoAtacante, -GameOut)
aplicarDanioAlOponente(GameIn, DanioBase, TipoAtacante, GameOut) :-
    gameGetTurn(GameIn, Turno),
    otroTurno(Turno, TurnoOponente),
    jugadorPorTurno(GameIn, TurnoOponente, Oponente),
    playerGetActive(Oponente, ActivoRival),
    ( ActivoRival == null
    -> GameOut = GameIn
    ;  pigGetCard(ActivoRival, CartaDefensor),
       danioConModificadores(DanioBase, TipoAtacante, CartaDefensor, DanioFinal),
       pokemonGetPs(CartaDefensor, Ps),
       pigGetDamage(ActivoRival, DanioPrevio),
       DanioTotal is DanioPrevio + DanioFinal,
       ( DanioTotal >= Ps
       -> noquearActivoJugador(GameIn, TurnoOponente, GameOut)
       ;  pigSetDamage(ActivoRival, DanioTotal, ActivoRivalNuevo),
          playerSetActive(Oponente, ActivoRivalNuevo, OponenteNuevo),
          setJugadorPorTurno(GameIn, TurnoOponente, OponenteNuevo, GameOut)
       )
    ).

% danioConModificadores(+DanioBase, +TipoAtacante, +CartaDefensor, -DanioFinal)
% Aplica debilidad (x2) y resistencia (-30). El dano nunca es negativo.
danioConModificadores(DanioBase, TipoAtacante, CartaDefensor, DanioFinal) :-
    pokemonGetWeakness(CartaDefensor, Debilidad),
    pokemonGetResistance(CartaDefensor, Resistencia),
    ( Debilidad == TipoAtacante -> Danio1 is DanioBase * 2 ; Danio1 = DanioBase ),
    ( Resistencia == TipoAtacante -> Danio2 is Danio1 - 30 ; Danio2 = Danio1 ),
    ( Danio2 < 0 -> DanioFinal = 0 ; DanioFinal = Danio2 ).

% autoDanioConfusion(+GameIn, -GameOut): el activo en turno se hace 30 de dano.
autoDanioConfusion(GameIn, GameOut) :-
    gameGetTurn(GameIn, Turno),
    jugadorPorTurno(GameIn, Turno, P),
    playerGetActive(P, Activo),
    pigGetCard(Activo, Carta),
    pokemonGetPs(Carta, Ps),
    pigGetDamage(Activo, DanioPrevio),
    DanioTotal is DanioPrevio + 30,
    ( DanioTotal >= Ps
    -> noquearActivoJugador(GameIn, Turno, GameOut)
    ;  pigSetDamage(Activo, DanioTotal, ActivoNuevo),
       playerSetActive(P, ActivoNuevo, PNuevo),
       setJugadorPorTurno(GameIn, Turno, PNuevo, GameOut)
    ).

% --- Validacion de energias del ataque -----

% verificarCosto(+Costo, +Energias): true si las energias unidas alcanzan para
% pagar el costo. "Incolora" puede pagarse con energia de cualquier tipo.
verificarCosto(Costo, Energias) :-
    separarColorless(Costo, Tipados, NIncoloras),
    consumirTipados(Tipados, Energias, Sobrantes),
    length(Sobrantes, NSobrantes),
    NSobrantes >= NIncoloras.

% separarColorless(+Costo, -Tipados, -NIncoloras): separa el costo en
% requisitos por tipo y la cantidad de energias incoloras requeridas.
separarColorless([], [], 0).
separarColorless([[Cant, "Incolora"] | Resto], Tipados, N) :-
    !,
    separarColorless(Resto, Tipados, N0),
    N is N0 + Cant.
separarColorless([[Cant, Tipo] | Resto], [[Cant, Tipo] | Tipados], N) :-
    separarColorless(Resto, Tipados, N).

% consumirTipados(+Tipados, +Energias, -Sobrantes): quita de las energias las
% necesarias para cubrir cada requisito por tipo; falla si faltan.
consumirTipados([], Energias, Energias).
consumirTipados([[Cant, Tipo] | Resto], Energias, Sobrantes) :-
    quitarEnergiasDeTipo(Tipo, Cant, Energias, Energias1),
    consumirTipados(Resto, Energias1, Sobrantes).

% quitarEnergiasDeTipo(+Tipo, +N, +Energias, -Sobrantes): quita N energias del
% tipo dado.
quitarEnergiasDeTipo(_, 0, Energias, Energias) :- !.
quitarEnergiasDeTipo(Tipo, N, Energias, Sobrantes) :-
    N > 0,
    select(E, Energias, Energias1),
    energyGetType(E, Tipo),
    N1 is N - 1,
    quitarEnergiasDeTipo(Tipo, N1, Energias1, Sobrantes).

% --- Manejo de KO, premios y victoria ---------------

% noquearActivoJugador(+GameIn, +TurnoVictima, -GameOut): el activo del jugador
% victima queda fuera de combate. Su carta, evoluciones y energias van al
% descarte; su lugar de activo queda en null. El jugador contrario toma 1
% premio (2 si el vencido era EX) y se revisa la victoria.
noquearActivoJugador(GameIn, TurnoVictima, GameOut) :-
    jugadorPorTurno(GameIn, TurnoVictima, Victima),
    playerGetActive(Victima, Activo),
    pigGetCard(Activo, Carta),
    pokemonIsEx(Carta, EsEX),
    pigGetEnergies(Activo, Energias),
    pigGetEvolutions(Activo, Evoluciones),
    append([Carta | Evoluciones], Energias, CartasAlDescarte),
    playerGetDiscard(Victima, Descarte),
    append(Descarte, CartasAlDescarte, DescarteNuevo),
    playerSetDiscard(Victima, DescarteNuevo, Victima1),
    playerSetActive(Victima1, null, Victima2),
    setJugadorPorTurno(GameIn, TurnoVictima, Victima2, Game1),
    otroTurno(TurnoVictima, TurnoGanador),
    ( EsEX == true -> NPremios = 2 ; NPremios = 1 ),
    tomarPremiosJugador(Game1, TurnoGanador, NPremios, Game2),
    chequearVictoriaJugador(Game2, TurnoGanador, GameOut).

% tomarPremiosJugador(+GameIn, +Turno, +N, -GameOut): el jugador toma N de sus
% propias cartas de premio a la mano (o todas las que queden si son menos).
tomarPremiosJugador(GameIn, Turno, N, GameOut) :-
    jugadorPorTurno(GameIn, Turno, P),
    playerGetPrizes(P, Premios),
    length(Premios, NPremios),
    ( NPremios =< N
    -> Tomadas = Premios, Restantes = []
    ;  length(Tomadas, N), append(Tomadas, Restantes, Premios)
    ),
    playerGetHand(P, Mano),
    append(Mano, Tomadas, ManoNueva),
    playerSetPrizes(P, Restantes, P1),
    playerSetHand(P1, ManoNueva, P2),
    setJugadorPorTurno(GameIn, Turno, P2, GameOut).

% chequearVictoriaJugador(+GameIn, +Turno, -GameOut): marca como ganador al
% jugador Turno si ya no le quedan premios o si su rival no tiene pokemon en
% juego.
chequearVictoriaJugador(GameIn, Turno, GameOut) :-
    jugadorPorTurno(GameIn, Turno, P),
    playerGetPrizes(P, Premios),
    otroTurno(Turno, TurnoRival),
    jugadorPorTurno(GameIn, TurnoRival, Rival),
    playerGetActive(Rival, ActivoRival),
    playerGetBench(Rival, BancaRival),
    ( ( Premios == [] ; ( ActivoRival == null, BancaRival == [] ) )
    -> gameSetWinner(GameIn, Turno, GameOut)
    ;  GameOut = GameIn
    ).

% --- Fin de turno y cambio de jugador ------------------------

% endTurnAndSwitch(+GameIn, -GameOut): procesa el fin de turno del jugador
% actual y pasa el turno al rival. Si ya hay un ganador, no hace nada.
endTurnAndSwitch(GameIn, GameOut) :-
    gameGetWinner(GameIn, Ganador),
    ( Ganador \== null
    -> GameOut = GameIn
    ;  procesarFinTurno(GameIn, Game1),
       gameGetWinner(Game1, Ganador1),
       ( Ganador1 \== null
       -> GameOut = Game1
       ;  gameSwitchTurn(Game1, Game2),
          reiniciarTurnoNuevoJugador(Game2, GameOut)
       )
    ).

% procesarFinTurno(+GameIn, -GameOut): aplica al activo del jugador en turno el
% veneno (10 de dano), el sueno (moneda para despertar) y la cura de paralisis.
procesarFinTurno(GameIn, GameOut) :-
    gameGetTurn(GameIn, Turno),
    jugadorPorTurno(GameIn, Turno, P),
    playerGetActive(P, Activo),
    ( Activo == null
    -> GameOut = GameIn
    ;  procesarVeneno(GameIn, Game1),
       procesarSueno(Game1, Game2),
       procesarParalisis(Game2, GameOut)
    ).

% procesarVeneno(+GameIn, -GameOut)
procesarVeneno(GameIn, GameOut) :-
    gameGetTurn(GameIn, Turno),
    jugadorPorTurno(GameIn, Turno, P),
    playerGetActive(P, Activo),
    ( Activo \== null, pigGetStatus(Activo, envenenado)
    -> pigGetCard(Activo, Carta),
       pokemonGetPs(Carta, Ps),
       pigGetDamage(Activo, DanioPrevio),
       DanioTotal is DanioPrevio + 10,
       ( DanioTotal >= Ps
       -> noquearActivoJugador(GameIn, Turno, GameOut)
       ;  pigSetDamage(Activo, DanioTotal, ActivoNuevo),
          playerSetActive(P, ActivoNuevo, PNuevo),
          setJugadorPorTurno(GameIn, Turno, PNuevo, GameOut)
       )
    ;  GameOut = GameIn
    ).

% procesarSueno(+GameIn, -GameOut): lanza moneda; cara despierta al pokemon.
procesarSueno(GameIn, GameOut) :-
    gameGetTurn(GameIn, Turno),
    jugadorPorTurno(GameIn, Turno, P),
    playerGetActive(P, Activo),
    ( Activo \== null, pigGetStatus(Activo, dormido)
    -> gameGetSeed(GameIn, Seed),
       lanzarMoneda(Seed, Resultado, Seed2),
       gameSetSeed(GameIn, Seed2, Game1),
       ( Resultado == "cara"
       -> pigSetStatus(Activo, none, ActivoNuevo),
          playerSetActive(P, ActivoNuevo, PNuevo),
          setJugadorPorTurno(Game1, Turno, PNuevo, GameOut)
       ;  GameOut = Game1
       )
    ;  GameOut = GameIn
    ).

% procesarParalisis(+GameIn, -GameOut): cura la paralisis del activo en turno.
procesarParalisis(GameIn, GameOut) :-
    gameGetTurn(GameIn, Turno),
    jugadorPorTurno(GameIn, Turno, P),
    playerGetActive(P, Activo),
    ( Activo \== null, pigGetStatus(Activo, paralizado)
    -> pigSetStatus(Activo, none, ActivoNuevo),
       playerSetActive(P, ActivoNuevo, PNuevo),
       setJugadorPorTurno(GameIn, Turno, PNuevo, GameOut)
    ;  GameOut = GameIn
    ).

% reiniciarTurnoNuevoJugador(+GameIn, -GameOut): reinicia las banderas del
% jugador que comienza su turno y suma 1 a los turnos en juego de sus pokemon
% (asi un pokemon recien jugado no puede evolucionar el mismo turno).
reiniciarTurnoNuevoJugador(GameIn, GameOut) :-
    gameGetCurrentPlayer(GameIn, P),
    flagsIniciales(Flags),
    playerSetFlags(P, Flags, P1),
    incrementarTurnosEnJuego(P1, P2),
    gameSetCurrentPlayer(GameIn, P2, GameOut).

% incrementarTurnosEnJuego(+Player, -PlayerOut): +1 turno al activo y a la banca.
incrementarTurnosEnJuego(Player, PlayerOut) :-
    playerGetActive(Player, Activo),
    ( Activo == null
    -> Player1 = Player
    ;  incrementarTurnoPig(Activo, ActivoNuevo),
       playerSetActive(Player, ActivoNuevo, Player1)
    ),
    playerGetBench(Player1, Banca),
    maplist(incrementarTurnoPig, Banca, BancaNueva),
    playerSetBench(Player1, BancaNueva, PlayerOut).

incrementarTurnoPig(Pig, PigNuevo) :-
    pigGetTurns(Pig, Turnos),
    Turnos1 is Turnos + 1,
    pigSetTurns(Pig, Turnos1, PigNuevo).

% --- Acceso a jugador por numero de turno ---------------

% jugadorPorTurno(+Game, +Turno, -Player)
jugadorPorTurno(Game, 1, Player) :- gameGetPlayer1(Game, Player).
jugadorPorTurno(Game, 2, Player) :- gameGetPlayer2(Game, Player).

% setJugadorPorTurno(+Game, +Turno, +Player, -GameOut)
setJugadorPorTurno(Game, 1, Player, GameOut) :- gameSetPlayer1(Game, Player, GameOut).
setJugadorPorTurno(Game, 2, Player, GameOut) :- gameSetPlayer2(Game, Player, GameOut).

% otroTurno(+Turno, -OtroTurno)
otroTurno(1, 2).
otroTurno(2, 1).
