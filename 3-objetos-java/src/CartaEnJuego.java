import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Pokemon en juego. Envuelve a una CartaPokemon y agrega el estado
 * cambiante: energias unidas, dano acumulado, estado especial, cartas de las
 * que evoluciono y turnos en juego. Cada instancia tiene un idInstancia unico
 * que permite distinguir dos Pokemon en juego de la misma carta.
 */
public class CartaEnJuego {

    /** Contador para el identificador unico de instancia (distinto del id de carta). */
    private static int contadorInstancia = 0;

    /** Id unico de esta instancia en juego. */
    private final int idInstancia;
    /** Carta Pokemon superior actual (tras evoluciones). */
    private CartaPokemon pokemon;
    /** Energias unidas. */
    private final List<CartaEnergia> energias;
    /** Dano acumulado. */
    private int danoAcumulado;
    /** Estado especial actual. */
    private EstadoPokemon estado;
    /** Cartas de las que evoluciono (quedan debajo). */
    private final List<CartaPokemon> evoluciones;
    /** Turnos que lleva en juego. */
    private int turnosEnJuego;

    /**
     * @param pokemon carta Pokemon (basica) con la que entra en juego
     */
    public CartaEnJuego(CartaPokemon pokemon) {
        this.idInstancia = contadorInstancia++;
        this.pokemon = pokemon;
        this.energias = new ArrayList<>();
        this.danoAcumulado = 0;
        this.estado = EstadoPokemon.NORMAL;
        this.evoluciones = new ArrayList<>();
        this.turnosEnJuego = 0;
    }

    /** @return carta Pokemon actual (la superior, tras evoluciones) */
    public CartaPokemon getPokemon() {
        return pokemon;
    }

    /** @return energias unidas a este Pokemon */
    public List<CartaEnergia> getEnergias() {
        return energias;
    }

    /** @return PS que le quedan (nunca menos de 0) */
    public int getPsRestantes() {
        return Math.max(0, pokemon.getPs() - danoAcumulado);
    }

    /** @return estado especial actual */
    public EstadoPokemon getEstado() {
        return estado;
    }

    /** @return turnos que este Pokemon lleva en juego */
    public int getTurnosEnJuego() {
        return turnosEnJuego;
    }

    /**
     * Quita energias unidas a este Pokemon (por ejemplo, para pagar el costo de
     * retirada).
     *
     * @param cantidad cantidad de energias a quitar
     * @return las energias quitadas, para enviarlas al descarte
     */
    public List<CartaEnergia> quitarEnergias(int cantidad) {
        List<CartaEnergia> quitadas = new ArrayList<>();
        for (int i = 0; i < cantidad && !energias.isEmpty(); i++) {
            quitadas.add(energias.remove(0));
        }
        return quitadas;
    }

    /**
     * Une una carta de energia a este Pokemon.
     *
     * @param energia energia a unir
     */
    public void unirEnergia(CartaEnergia energia) {
        energias.add(energia);
    }

    /**
     * Cura dano acumulado (no baja de 0).
     *
     * @param cantidad puntos de dano a curar
     */
    public void curar(int cantidad) {
        danoAcumulado = Math.max(0, danoAcumulado - cantidad);
    }

    /**
     * Cambia el estado especial del Pokemon.
     *
     * @param nuevoEstado nuevo estado
     */
    public void cambiarEstado(EstadoPokemon nuevoEstado) {
        estado = nuevoEstado;
    }

    /**
     * Aplica dano a este Pokemon.
     *
     * @param cantidad dano a acumular
     */
    public void recibirDano(int cantidad) {
        danoAcumulado += cantidad;
    }

    /** @return true si el dano acumulado alcanza o supera sus PS */
    public boolean estaVencido() {
        return danoAcumulado >= pokemon.getPs();
    }

    /** Incrementa en 1 los turnos que lleva en juego. */
    public void incrementarTurno() {
        turnosEnJuego++;
    }

    /**
     * @return todas las cartas asociadas (Pokemon actual, evoluciones y
     *         energias), para enviarlas al descarte cuando es vencido
     */
    public List<Carta> getCartas() {
        List<Carta> todas = new ArrayList<>();
        todas.add(pokemon);
        todas.addAll(evoluciones);
        todas.addAll(energias);
        return todas;
    }

    /**
     * Evoluciona este Pokemon: la evolucion pasa a ser la carta superior,
     * la carta anterior queda debajo, se conservan energias y dano, y se curan
     * los estados especiales. Reinicia los turnos en juego.
     *
     * @param evolucion carta de evolucion compatible
     */
    public void evolucionar(CartaPokemon evolucion) {
        evoluciones.add(pokemon);
        pokemon = evolucion;
        estado = EstadoPokemon.NORMAL;
        turnosEnJuego = 0;
    }

    /** @return descripcion legible del Pokemon en juego con su estado actual */
    public String descripcion() {
        Map<String, Integer> porTipo = new LinkedHashMap<>();
        for (CartaEnergia e : energias) {
            porTipo.merge(e.getNombre(), 1, Integer::sum);
        }
        StringBuilder sb = new StringBuilder();
        sb.append(pokemon.getNombre()).append(" (inst#").append(idInstancia).append(")");
        sb.append(" | Tipo: ").append(pokemon.getTipo());
        sb.append(" | PS: ").append(pokemon.getPs() - danoAcumulado).append("/").append(pokemon.getPs());
        sb.append(pokemon.esBasico() ? " | Basico" : " | Evolucion");
        sb.append(" | Energias: ").append(energias.isEmpty() ? "ninguna" : porTipo.toString());
        sb.append(" | Dano: ").append(danoAcumulado);
        sb.append(" | Debilidad: ").append(pokemon.getDebilidad() == null ? "-" : pokemon.getDebilidad());
        sb.append(" | Resistencia: ").append(pokemon.getResistencia() == null ? "-" : pokemon.getResistencia());
        sb.append(" | Estado: ").append(estado);
        return sb.toString();
    }
}
