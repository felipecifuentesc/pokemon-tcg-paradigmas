import java.util.List;

/**
 * Efecto asociado a un ataque, habilidad o carta de entrenador. El
 * comportamiento concreto se resuelve polimorficamente: cada efecto es una clase
 * que implementa esta interfaz y define su propia accion sobre la partida.
 */
public interface Efecto {

    /** @return texto corto que describe el efecto */
    String describir();

    /**
     * Ejecuta el efecto sobre la partida.
     *
     * @param juego partida sobre la que actua (jugador del turno = quien lo usa)
     * @param args  argumentos adicionales que el efecto pueda requerir
     */
    void ejecutar(Juego juego, List<Object> args);
}
