import java.util.List;

/**
 * Efecto vacio: el ataque, habilidad o carta no realiza ninguna accion
 * adicional (RF04).
 */
public class EfectoSinEfecto implements Efecto {

    @Override
    public String describir() {
        return "Sin efecto";
    }

    @Override
    public void ejecutar(Juego juego, List<Object> args) {
        // No realiza ninguna accion.
    }
}
