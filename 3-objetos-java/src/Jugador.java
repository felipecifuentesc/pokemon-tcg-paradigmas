import java.util.ArrayList;
import java.util.List;

/**
 * Jugador. Posee su mazo, mano, banca, Pokemon activo, zona de premios y
 * pila de descarte. Ofrece las operaciones basicas usadas al iniciar la partida
 * (robar, mulligan, ubicar premios).
 */
public class Jugador {

    /** Maximo de Pokemon en la banca. */
    private static final int MAX_BANCA = 5;

    /** Nombre del jugador. */
    private final String nombre;
    /** Mazo del jugador. */
    private final Mazo mazo;
    /** Cartas en la mano. */
    private final List<Carta> mano;
    /** Pokemon en la banca (maximo 5). */
    private final List<CartaEnJuego> banca;
    /** Pokemon activo; null si no hay. */
    private CartaEnJuego activo;
    /** Cartas de premio. */
    private final List<Carta> premios;
    /** Pila de descarte. */
    private final List<Carta> descarte;
    /** true si ya realizo alguna accion en el turno (robar debe ser la primera). */
    private boolean haRealizadoAccion;
    /** true si ya unio una energia este turno. */
    private boolean energiaUnidaEsteTurno;
    /** true si ya uso una carta de partidario este turno. */
    private boolean partidarioUsadoEsteTurno;

    /**
     * @param nombre nombre del jugador (ej: "Jugador 1")
     * @param mazo   mazo del jugador
     */
    public Jugador(String nombre, Mazo mazo) {
        this.nombre = nombre;
        this.mazo = mazo;
        this.mano = new ArrayList<>();
        this.banca = new ArrayList<>();
        this.activo = null;
        this.premios = new ArrayList<>();
        this.descarte = new ArrayList<>();
        this.haRealizadoAccion = false;
        this.energiaUnidaEsteTurno = false;
        this.partidarioUsadoEsteTurno = false;
    }

    /** @return nombre del jugador */
    public String getNombre() {
        return nombre;
    }

    /** @return cartas en la mano */
    public List<Carta> getMano() {
        return mano;
    }

    /** @return Pokemon en la banca */
    public List<CartaEnJuego> getBanca() {
        return banca;
    }

    /** @return cantidad de cartas que quedan en el mazo */
    public int cartasEnMazo() {
        return mazo.cantidad();
    }

    /** @return cantidad de cartas en la pila de descarte */
    public int cartasEnDescarte() {
        return descarte.size();
    }

    /** @return true si el jugador ya unio una energia este turno */
    public boolean haUnidoEnergia() {
        return energiaUnidaEsteTurno;
    }

    /** @return Pokemon activo, o null si no hay */
    public CartaEnJuego getActivo() {
        return activo;
    }

    /** @return true si el jugador ya uso una carta de partidario este turno */
    public boolean haUsadoPartidario() {
        return partidarioUsadoEsteTurno;
    }

    /** Registra que el jugador uso una carta de partidario este turno. */
    public void marcarPartidarioUsado() {
        partidarioUsadoEsteTurno = true;
    }

    /**
     * Mueve una carta de la mano a la pila de descarte.
     *
     * @param carta carta de la mano a descartar
     */
    public void descartarDeMano(Carta carta) {
        if (mano.remove(carta)) {
            descarte.add(carta);
        }
    }

    /** @return Pokemon en juego del jugador (activo primero, si existe, y banca) */
    public List<CartaEnJuego> getPokemonEnJuego() {
        List<CartaEnJuego> enJuego = new ArrayList<>();
        if (activo != null) {
            enJuego.add(activo);
        }
        enJuego.addAll(banca);
        return enJuego;
    }

    /** @return true si el jugador ya realizo alguna accion en este turno */
    public boolean haRealizadoAccion() {
        return haRealizadoAccion;
    }

    /** Registra que el jugador realizo una accion en este turno. */
    public void marcarAccion() {
        haRealizadoAccion = true;
    }

    /**
     * Prepara el inicio del turno del jugador: reinicia las banderas de turno e
     * incrementa los turnos en juego de sus Pokemon (habilita evoluciones).
     */
    public void iniciarTurno() {
        haRealizadoAccion = false;
        energiaUnidaEsteTurno = false;
        partidarioUsadoEsteTurno = false;
        if (activo != null) {
            activo.incrementarTurno();
        }
        for (CartaEnJuego c : banca) {
            c.incrementarTurno();
        }
    }

    /** Envia el Pokemon activo (con sus energias y evoluciones) al descarte. */
    public void descartarActivo() {
        if (activo != null) {
            descarte.addAll(activo.getCartas());
            activo = null;
        }
    }

    /**
     * Toma cartas de la zona de premios y las agrega a la mano.
     *
     * @param n cantidad de premios a tomar
     */
    public void tomarPremios(int n) {
        for (int i = 0; i < n && !premios.isEmpty(); i++) {
            mano.add(premios.remove(0));
        }
    }

    /** @return cantidad de premios que aun le quedan por tomar */
    public int premiosRestantes() {
        return premios.size();
    }

    /** @return true si el jugador tiene algun Pokemon en juego (activo o banca) */
    public boolean tienePokemonEnJuego() {
        return activo != null || !banca.isEmpty();
    }

    /** Intercambia el Pokemon activo por el primero de la banca (efecto "Cambio"). */
    public void intercambiarActivoConPrimeroDeBanca() {
        if (activo == null || banca.isEmpty()) {
            return;
        }
        CartaEnJuego nuevo = banca.remove(0);
        banca.add(activo);
        activo = nuevo;
    }

    /**
     * Juega un Pokemon basico de la mano a la banca.
     *
     * @param carta carta de la mano a jugar
     */
    public void jugarABanca(Carta carta) {
        if (!mano.contains(carta)) {
            throw new IllegalArgumentException("La carta no esta en la mano de " + nombre + ".");
        }
        if (!(carta instanceof CartaPokemon)) {
            throw new IllegalArgumentException("Solo se pueden jugar cartas Pokemon a la banca.");
        }
        CartaPokemon pokemon = (CartaPokemon) carta;
        if (!pokemon.esBasico()) {
            throw new IllegalArgumentException(
                    "Solo los Pokemon basicos se juegan directamente a la banca.");
        }
        if (banca.size() >= MAX_BANCA) {
            throw new IllegalStateException("La banca esta llena (maximo " + MAX_BANCA + ").");
        }
        mano.remove(carta);
        banca.add(new CartaEnJuego(pokemon));
    }

    /**
     * Pone un Pokemon de la banca como activo. Si ya habia un activo,
     * paga su costo de retirada descartando esas energias y pasa a la banca.
     *
     * @param objetivo Pokemon en juego que esta en la banca
     */
    public void cambiarPokemonActivo(CartaEnJuego objetivo) {
        if (!banca.contains(objetivo)) {
            throw new IllegalArgumentException("El Pokemon debe estar en la banca de " + nombre + ".");
        }
        int costo = 0;
        if (activo != null) {
            EstadoPokemon estado = activo.getEstado();
            if (estado == EstadoPokemon.DORMIDO
                    || estado == EstadoPokemon.PARALIZADO) {
                throw new IllegalStateException(
                        "El Pokemon activo esta " + estado + " y no puede retirarse.");
            }
            costo = activo.getPokemon().getCostoRetirada();
            if (activo.getEnergias().size() < costo) {
                throw new IllegalStateException(
                        "Energias insuficientes para pagar el costo de retirada (" + costo + ").");
            }
        }
        banca.remove(objetivo);
        if (activo != null) {
            descarte.addAll(activo.quitarEnergias(costo));
            banca.add(activo);
        }
        activo = objetivo;
    }

    /**
     * Une una energia de la mano a un Pokemon en juego. Solo una vez por
     * turno.
     *
     * @param energia  energia de la mano
     * @param objetivo Pokemon en juego (activo o banca) que la recibe
     */
    public void usarCartaEnergia(CartaEnergia energia,
            CartaEnJuego objetivo) {
        if (energiaUnidaEsteTurno) {
            throw new IllegalStateException("Solo se puede unir 1 energia por turno.");
        }
        if (!mano.contains(energia)) {
            throw new IllegalArgumentException("La energia no esta en la mano.");
        }
        if (activo != objetivo && !banca.contains(objetivo)) {
            throw new IllegalArgumentException("El Pokemon objetivo no esta en juego.");
        }
        objetivo.unirEnergia(energia);
        mano.remove(energia);
        energiaUnidaEsteTurno = true;
    }

    /**
     * Evoluciona un Pokemon en juego con una carta de evolucion de la mano.
     *
     * @param objetivo  Pokemon en juego a evolucionar
     * @param evolucion carta de evolucion (de la mano)
     */
    public void evolucionarPokemon(CartaEnJuego objetivo,
            CartaPokemon evolucion) {
        if (activo != objetivo && !banca.contains(objetivo)) {
            throw new IllegalArgumentException("El Pokemon a evolucionar no esta en juego.");
        }
        if (!mano.contains(evolucion)) {
            throw new IllegalArgumentException("La carta de evolucion no esta en la mano.");
        }
        if (objetivo.getTurnosEnJuego() < 1) {
            throw new IllegalStateException("El Pokemon debe llevar al menos 1 turno en juego.");
        }
        String base = evolucion.getEvolucionaDe();
        if (base == null || !base.equals(objetivo.getPokemon().getNombre())) {
            throw new IllegalArgumentException("La evolucion no es compatible con "
                    + objetivo.getPokemon().getNombre() + ".");
        }
        objetivo.evolucionar(evolucion);
        mano.remove(evolucion);
    }

    /**
     * Roba la carta del tope del mazo y la coloca en la mano.
     *
     * @return la carta robada, o null si el mazo estaba vacio
     */
    public Carta robar() {
        Carta carta = mazo.robar();
        if (carta != null) {
            mano.add(carta);
        }
        return carta;
    }

    /** @return true si la mano contiene al menos un Pokemon basico */
    public boolean manoTieneBasico() {
        for (Carta c : mano) {
            if (c instanceof CartaPokemon
                    && ((CartaPokemon) c).esBasico()) {
                return true;
            }
        }
        return false;
    }

    /** Devuelve todas las cartas de la mano al mazo (mulligan inicial). */
    public void reintegrarManoAlMazo() {
        for (Carta c : mano) {
            mazo.agregar(c);
        }
        mano.clear();
    }

    /**
     * Baraja el mazo del jugador.
     *
     * @param semilla semilla del generador
     */
    public void barajarMazo(long semilla) {
        mazo.barajar(semilla);
    }

    /**
     * Mueve las siguientes n cartas del mazo a la zona de premios.
     *
     * @param n cantidad de premios a ubicar
     */
    public void ubicarPremios(int n) {
        for (int i = 0; i < n; i++) {
            Carta c = mazo.robar();
            if (c != null) {
                premios.add(c);
            }
        }
    }

    /**
     * Construye la representacion textual del estado del jugador.
     *
     * @param verMano true para listar la mano; false para mostrar solo su cantidad
     * @return texto con activo, banca, mano, premios, mazo y descarte
     */
    public String mostrar(boolean verMano) {
        StringBuilder sb = new StringBuilder();
        sb.append("--- ").append(nombre).append(" ---\n");
        sb.append("Activo: ").append(activo == null ? "(ninguno)" : activo.descripcion()).append("\n");

        sb.append("Banca (").append(banca.size()).append("/5):");
        if (banca.isEmpty()) {
            sb.append(" (vacia)\n");
        } else {
            sb.append("\n");
            for (CartaEnJuego c : banca) {
                sb.append("  - ").append(c.descripcion()).append("\n");
            }
        }

        sb.append("Mano (").append(mano.size()).append(")");
        if (verMano) {
            if (mano.isEmpty()) {
                sb.append(": (vacia)\n");
            } else {
                sb.append(":\n");
                for (Carta c : mano) {
                    sb.append("  - ").append(c.descripcion()).append("\n");
                }
            }
        } else {
            sb.append(" (ocultas)\n");
        }

        sb.append("Premios: ").append(premios.size()).append("\n");
        sb.append("Mazo: ").append(mazo.cantidad()).append(" cartas\n");

        sb.append("Descarte (").append(descarte.size()).append("): ");
        if (descarte.isEmpty()) {
            sb.append("(vacio)\n");
        } else {
            List<String> nombres = new ArrayList<>();
            for (Carta c : descarte) {
                nombres.add(c.getNombre());
            }
            sb.append(String.join(", ", nombres)).append("\n");
        }
        return sb.toString();
    }
}
