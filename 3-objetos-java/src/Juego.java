import java.util.List;

/**
 * Partida. Reune a ambos jugadores y sabe de quien es el turno. Su
 * metodo estatico iniciar realiza el arranque de la partida.
 */
public class Juego {

    /** Jugador 1. */
    private final Jugador jugador1;
    /** Jugador 2. */
    private final Jugador jugador2;
    /** Jugador del turno actual. */
    private Jugador turno;
    /** Ganador; null si la partida sigue en curso. */
    private Jugador ganador;
    /** Estado del generador para las monedas reproducibles. */
    private long semilla;

    private Juego(Jugador j1,
            Jugador j2, Jugador inicial,
            long semilla) {
        this.jugador1 = j1;
        this.jugador2 = j2;
        this.turno = inicial;
        this.ganador = null;
        this.semilla = semilla;
    }

    /**
     * Arranca una partida: copia y baraja ambos mazos, reparte la mano de
     * 7 (rebarajando si no hay Pokemon basico), ubica 6 premios por jugador y
     * decide con una moneda quien comienza (paridad del generador).
     *
     * @param mazo1   mazo del Jugador 1 (no se modifica; se usa una copia)
     * @param mazo2   mazo del Jugador 2 (no se modifica; se usa una copia)
     * @param semilla semilla para el barajado y la moneda
     * @return la partida iniciada
     */
    public static Juego iniciar(Mazo mazo1,
            Mazo mazo2, long semilla) {
        Jugador j1 =
                new Jugador("Jugador 1", mazo1.copia());
        Jugador j2 =
                new Jugador("Jugador 2", mazo2.copia());

        long x = semilla;
        j1.barajarMazo(x);
        x = Mazo.siguienteAleatorio(x);
        j2.barajarMazo(x);
        x = Mazo.siguienteAleatorio(x);

        x = repartirMano(j1, x);
        x = repartirMano(j2, x);

        j1.ubicarPremios(6);
        j2.ubicarPremios(6);

        x = Mazo.siguienteAleatorio(x);
        Jugador inicial = (x % 2 == 0) ? j1 : j2;

        return new Juego(j1, j2, inicial, x);
    }

    /**
     * Reparte 7 cartas al jugador; si no obtiene un Pokemon basico, devuelve la
     * mano, rebaraja y vuelve a robar hasta lograrlo.
     *
     * @param j jugador al que se le reparte
     * @param x estado actual del generador
     * @return nuevo estado del generador
     */
    private static long repartirMano(Jugador j, long x) {
        for (int i = 0; i < 7; i++) {
            j.robar();
        }
        while (!j.manoTieneBasico()) {
            j.reintegrarManoAlMazo();
            x = Mazo.siguienteAleatorio(x);
            j.barajarMazo(x);
            for (int i = 0; i < 7; i++) {
                j.robar();
            }
        }
        return x;
    }

    /**
     * @param numero 1 o 2
     * @return el jugador con ese numero
     */
    public Jugador getJugador(int numero) {
        return (numero == 2) ? jugador2 : jugador1;
    }

    /** @return jugador cuyo turno es el actual */
    public Jugador getTurno() {
        return turno;
    }

    /** @return jugador ganador, o null si la partida sigue en curso */
    public Jugador getGanador() {
        return ganador;
    }

    /**
     * @param j un jugador
     * @return el rival de j
     */
    private Jugador oponente(Jugador j) {
        return (j == jugador1) ? jugador2 : jugador1;
    }

    /** @return rival del jugador cuyo turno es el actual */
    public Jugador getRival() {
        return oponente(turno);
    }

    /**
     * Lanza una moneda reproducible usando el generador congruencial.
     *
     * @return true si sale "cara" (resultado par), false si "cruz"
     */
    public boolean lanzarMoneda() {
        semilla = Mazo.siguienteAleatorio(semilla);
        return semilla % 2 == 0;
    }

    /**
     * Aplica dano al Pokemon activo rival considerando debilidad (x2) y
     * resistencia (-30, minimo 0), y resuelve el Knock Out si corresponde.
     * Publico para que efectos de dano variable (monedas) lo reutilicen.
     *
     * @param danoBase dano base a aplicar
     * @return true si el rival fue vencido (Knock Out)
     */
    public boolean aplicarDanoAlRival(int danoBase) {
        CartaEnJuego atacante = turno.getActivo();
        Jugador dueno = getRival();
        CartaEnJuego defensor = dueno.getActivo();
        if (atacante == null || defensor == null) {
            return false;
        }
        int dano = danoBase;
        if (dano > 0) {
            String tipoAtacante = atacante.getPokemon().getTipo();
            if (tipoAtacante.equals(defensor.getPokemon().getDebilidad())) {
                dano *= 2;
            }
            if (tipoAtacante.equals(defensor.getPokemon().getResistencia())) {
                dano -= 30;
            }
            if (dano < 0) {
                dano = 0;
            }
        }
        defensor.recibirDano(dano);
        if (defensor.estaVencido()) {
            resolverKnockOut(dueno, defensor);
            return true;
        }
        return false;
    }

    /**
     * Resuelve el Knock Out: descarta al Pokemon vencido con sus cartas, el
     * atacante toma premios (2 si era EX) y determina la victoria.
     *
     * @param dueno   jugador dueño del Pokemon vencido
     * @param vencido Pokemon vencido
     */
    private void resolverKnockOut(Jugador dueno,
            CartaEnJuego vencido) {
        int cantidadPremios = vencido.getPokemon().esEX() ? 2 : 1;
        dueno.descartarActivo();
        turno.tomarPremios(cantidadPremios);
        if (turno.premiosRestantes() == 0 || !dueno.tienePokemonEnJuego()) {
            ganador = turno;
        }
    }

    /**
     * Pasa el turno al oponente: procesa el fin de turno del jugador
     * actual (estados) y prepara el turno del siguiente.
     */
    public void pasarTurno() {
        if (ganador != null) {
            return;
        }
        procesarFinDeTurno(turno);
        if (ganador != null) {
            return;
        }
        turno = oponente(turno);
        turno.iniciarTurno();
    }

    /**
     * Efectos de estado al terminar el turno del jugador: veneno hace 10 de
     * dano, dormido lanza moneda para despertar, paralizado se cura.
     *
     * @param jugador jugador cuyo turno termina
     */
    private void procesarFinDeTurno(Jugador jugador) {
        CartaEnJuego activo = jugador.getActivo();
        if (activo == null) {
            return;
        }
        EstadoPokemon estado = activo.getEstado();
        if (estado == EstadoPokemon.ENVENENADO) {
            activo.recibirDano(10);
            if (activo.estaVencido()) {
                jugador.descartarActivo();
                if (!jugador.tienePokemonEnJuego()) {
                    ganador = oponente(jugador);
                }
            }
        } else if (estado == EstadoPokemon.DORMIDO) {
            if (lanzarMoneda()) {
                activo.cambiarEstado(EstadoPokemon.NORMAL);
            }
        } else if (estado == EstadoPokemon.PARALIZADO) {
            activo.cambiarEstado(EstadoPokemon.NORMAL);
        }
    }

    /**
     * Usa un ataque del Pokemon activo del jugador actual: valida energias,
     * ejecuta el efecto polimorfico, aplica el dano con debilidad/resistencia,
     * resuelve KO/premios/victoria y pasa el turno. Si el nombre es null, no
     * ataca y solo pasa el turno.
     *
     * @param nombreAtaque nombre del ataque, o null para pasar sin atacar
     * @param args         argumentos adicionales para el efecto
     * @return mensaje con el resultado de la accion
     */
    public String usarAtaquePokemon(String nombreAtaque, List<Object> args) {
        verificarEnCurso();
        if (nombreAtaque == null) {
            pasarTurno();
            return "Turno pasado sin atacar.";
        }
        CartaEnJuego atacante = turno.getActivo();
        if (atacante == null) {
            throw new IllegalStateException("No hay Pokemon activo para atacar.");
        }
        EstadoPokemon estado = atacante.getEstado();
        if (estado == EstadoPokemon.DORMIDO
                || estado == EstadoPokemon.PARALIZADO) {
            throw new IllegalStateException("El Pokemon activo esta " + estado + " y no puede atacar.");
        }
        Ataque ataque = atacante.getPokemon().buscarAtaque(nombreAtaque);
        if (ataque == null) {
            throw new IllegalArgumentException("El activo no tiene el ataque '" + nombreAtaque + "'.");
        }
        if (!ataque.puedeSerPagadoPor(atacante.getEnergias())) {
            throw new IllegalStateException("Energias insuficientes para el ataque '" + nombreAtaque + "'.");
        }

        String jugadorNombre = turno.getNombre();

        if (estado == EstadoPokemon.CONFUNDIDO && !lanzarMoneda()) {
            atacante.recibirDano(30);
            if (atacante.estaVencido()) {
                turno.descartarActivo();
                if (!turno.tienePokemonEnJuego()) {
                    ganador = getRival();
                }
            }
            String m = jugadorNombre + " esta confundido: se hirio (30) y el ataque fallo.";
            if (ganador != null) {
                return m + " Gana " + ganador.getNombre() + "!";
            }
            pasarTurno();
            return m;
        }

        ataque.getEfecto().ejecutar(this, args);
        boolean ko = aplicarDanoAlRival(ataque.getDano());

        String resultado = jugadorNombre + " uso '" + nombreAtaque + "'"
                + (ko ? " y debilito al Pokemon rival" : "") + ".";
        if (ganador != null) {
            return resultado + " Gana " + ganador.getNombre() + "!";
        }
        pasarTurno();
        return resultado;
    }

    /** Impide continuar si la partida ya tiene ganador. */
    private void verificarEnCurso() {
        if (ganador != null) {
            throw new IllegalStateException("La partida ya termino. Gano " + ganador.getNombre() + ".");
        }
    }

    /**
     * Juega un Pokemon basico de la mano del jugador actual a su banca.
     *
     * @param carta carta de la mano
     */
    public void jugarABanca(Carta carta) {
        verificarEnCurso();
        turno.jugarABanca(carta);
        turno.marcarAccion();
    }

    /**
     * Cambia el Pokemon activo del jugador actual por uno de su banca.
     *
     * @param objetivo Pokemon en juego de la banca
     */
    public void cambiarPokemonActivo(CartaEnJuego objetivo) {
        verificarEnCurso();
        turno.cambiarPokemonActivo(objetivo);
        turno.marcarAccion();
    }

    /**
     * Une una energia de la mano del jugador actual a un Pokemon en juego.
     *
     * @param energia  energia de la mano
     * @param objetivo Pokemon en juego que la recibe
     */
    public void usarCartaEnergia(CartaEnergia energia,
            CartaEnJuego objetivo) {
        verificarEnCurso();
        turno.usarCartaEnergia(energia, objetivo);
        turno.marcarAccion();
    }

    /**
     * Evoluciona un Pokemon en juego del jugador actual.
     *
     * @param objetivo  Pokemon en juego a evolucionar
     * @param evolucion carta de evolucion de la mano
     */
    public void evolucionarPokemon(CartaEnJuego objetivo,
            CartaPokemon evolucion) {
        verificarEnCurso();
        turno.evolucionarPokemon(objetivo, evolucion);
        turno.marcarAccion();
    }

    /**
     * Usa una carta de entrenador de la mano del jugador actual,
     * ejecutando su efecto polimorficamente. Tras usarse va al descarte. Las
     * "partidario" solo una vez por turno; las "objeto" sin limite.
     *
     * @param carta carta de entrenador de la mano
     * @param args  argumentos adicionales para el efecto
     */
    public void usarCartaEntrenador(CartaEntrenador carta, List<Object> args) {
        verificarEnCurso();
        if (!turno.getMano().contains(carta)) {
            throw new IllegalArgumentException("La carta no esta en la mano.");
        }
        if (carta.esPartidario() && turno.haUsadoPartidario()) {
            throw new IllegalStateException("Ya se uso una carta de partidario este turno.");
        }
        carta.getEfecto().ejecutar(this, args);
        turno.descartarDeMano(carta);
        if (carta.esPartidario()) {
            turno.marcarPartidarioUsado();
        }
        turno.marcarAccion();
    }

    /**
     * Usa la habilidad de un Pokemon en juego del jugador actual,
     * ejecutando su efecto polimorficamente. Las habilidades no cuestan energia.
     *
     * @param pokemon Pokemon en juego cuya habilidad se usa
     * @param args    argumentos adicionales para el efecto
     */
    public void usarHabilidadPokemon(CartaEnJuego pokemon, List<Object> args) {
        verificarEnCurso();
        if (!turno.getPokemonEnJuego().contains(pokemon)) {
            throw new IllegalArgumentException("El Pokemon no esta en juego.");
        }
        Ataque habilidad = pokemon.getPokemon().getHabilidad();
        if (habilidad == null) {
            throw new IllegalStateException("Ese Pokemon no tiene habilidad.");
        }
        habilidad.getEfecto().ejecutar(this, args);
        turno.marcarAccion();
    }

    /**
     * Roba una carta del mazo del jugador actual. Solo puede ser la
     * primera accion del turno. Si el mazo esta vacio, gana el oponente.
     *
     * @return la carta robada, o null si el mazo estaba vacio (partida terminada)
     */
    public Carta robarCarta() {
        verificarEnCurso();
        if (turno.haRealizadoAccion()) {
            throw new IllegalStateException("Robar solo puede ser la primera accion del turno.");
        }
        Carta carta = turno.robar();
        if (carta == null) {
            ganador = oponente(turno);
            return null;
        }
        turno.marcarAccion();
        return carta;
    }

    /**
     * Construye la representacion textual de la partida desde la
     * perspectiva de un jugador: su mano se muestra completa, la del rival solo
     * en cantidad.
     *
     * @param numeroJugadorPerspectiva 1 o 2, jugador desde cuya perspectiva se muestra
     * @return texto con el estado completo de la partida
     */
    public String mostrar(int numeroJugadorPerspectiva) {
        Jugador perspectiva =
                (numeroJugadorPerspectiva == 2) ? jugador2 : jugador1;
        StringBuilder sb = new StringBuilder();
        sb.append("========== ESTADO DE LA PARTIDA ==========\n");
        sb.append("Turno actual: ").append(turno.getNombre()).append("\n");
        sb.append("Perspectiva: ").append(perspectiva.getNombre()).append("\n\n");
        sb.append(jugador1.mostrar(jugador1 == perspectiva)).append("\n");
        sb.append(jugador2.mostrar(jugador2 == perspectiva));
        sb.append("==========================================");
        return sb.toString();
    }
}
