import java.util.List;

/**
 * Efecto que deja al Pokemon activo rival en un estado especial (dormido,
 * paralizado, confundido o envenenado).
 */
public class EfectoAplicarEstado implements Efecto {

    /** Estado a aplicar al Pokemon activo rival. */
    private final EstadoPokemon estado;

    /**
     * @param estado estado a aplicar al Pokemon activo rival
     */
    public EfectoAplicarEstado(EstadoPokemon estado) {
        this.estado = estado;
    }

    @Override
    public String describir() {
        return "Dejar al rival " + estado;
    }

    @Override
    public void ejecutar(Juego juego, List<Object> args) {
        CartaEnJuego rival = juego.getRival().getActivo();
        if (rival != null) {
            rival.cambiarEstado(estado);
        }
    }
}
