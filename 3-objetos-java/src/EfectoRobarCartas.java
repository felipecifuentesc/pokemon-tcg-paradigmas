import java.util.List;

/**
 * Efecto que hace robar cartas al jugador que lo usa (por ejemplo, una carta de
 * entrenador tipo "roba 2 cartas").
 */
public class EfectoRobarCartas implements Efecto {

    /** Numero de cartas a robar. */
    private final int cantidad;

    /**
     * @param cantidad numero de cartas a robar
     */
    public EfectoRobarCartas(int cantidad) {
        this.cantidad = cantidad;
    }

    @Override
    public String describir() {
        return "Robar " + cantidad + " carta(s)";
    }

    @Override
    public void ejecutar(Juego juego, List<Object> args) {
        for (int i = 0; i < cantidad; i++) {
            juego.getTurno().robar();
        }
    }
}
