import java.util.List;

/**
 * Efecto que cambia el Pokemon activo del jugador por el primero de su banca
 * (carta de entrenador "Cambio"). No paga costo de retirada.
 */
public class EfectoCambiarActivo implements Efecto {

    @Override
    public String describir() {
        return "Cambiar el Pokemon activo por el primero de la banca";
    }

    @Override
    public void ejecutar(Juego juego, List<Object> args) {
        juego.getTurno().intercambiarActivoConPrimeroDeBanca();
    }
}
