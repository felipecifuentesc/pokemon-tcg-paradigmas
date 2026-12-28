import java.util.List;

/**
 * Efecto que cura dano del Pokemon activo del jugador que lo usa.
 */
public class EfectoCurar implements Efecto {

    /** Puntos de dano a curar. */
    private final int cantidad;

    /**
     * @param cantidad puntos de dano a curar
     */
    public EfectoCurar(int cantidad) {
        this.cantidad = cantidad;
    }

    @Override
    public String describir() {
        return "Curar " + cantidad + " de dano al Pokemon activo";
    }

    @Override
    public void ejecutar(Juego juego, List<Object> args) {
        CartaEnJuego activo = juego.getTurno().getActivo();
        if (activo != null) {
            activo.curar(cantidad);
        }
    }
}
