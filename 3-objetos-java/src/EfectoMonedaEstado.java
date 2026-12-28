import java.util.List;

/**
 * Efecto que lanza una moneda y, solo si sale cara, deja al Pokemon activo rival
 * en un estado especial (por ejemplo, "Colmillo Trueno" de Raikou paraliza).
 */
public class EfectoMonedaEstado implements Efecto {

    /** Estado a aplicar al rival si la moneda sale cara. */
    private final EstadoPokemon estado;

    /**
     * @param estado estado a aplicar al rival si la moneda sale cara
     */
    public EfectoMonedaEstado(EstadoPokemon estado) {
        this.estado = estado;
    }

    @Override
    public String describir() {
        return "Lanzar moneda; si es cara, dejar al rival " + estado;
    }

    @Override
    public void ejecutar(Juego juego, List<Object> args) {
        if (juego.lanzarMoneda()) {
            CartaEnJuego rival = juego.getRival().getActivo();
            if (rival != null) {
                rival.cambiarEstado(estado);
            }
        }
    }
}
