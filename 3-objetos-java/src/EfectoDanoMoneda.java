import java.util.List;

/**
 * Efecto de dano variable: lanza N monedas y aplica al Pokemon activo rival un
 * dano igual a (numero de caras) x (dano por cara). Ejemplifica un ataque cuyo
 * dano depende del efecto (RF18).
 */
public class EfectoDanoMoneda implements Efecto {

    /** Cantidad de monedas a lanzar. */
    private final int monedas;
    /** Dano que aporta cada cara. */
    private final int danoPorCara;

    /**
     * @param monedas     cantidad de monedas a lanzar
     * @param danoPorCara dano que aporta cada cara
     */
    public EfectoDanoMoneda(int monedas, int danoPorCara) {
        this.monedas = monedas;
        this.danoPorCara = danoPorCara;
    }

    @Override
    public String describir() {
        return "Lanzar " + monedas + " moneda(s): " + danoPorCara + " de dano por cara";
    }

    @Override
    public void ejecutar(Juego juego, List<Object> args) {
        int caras = 0;
        for (int i = 0; i < monedas; i++) {
            if (juego.lanzarMoneda()) {
                caras++;
            }
        }
        juego.aplicarDanoAlRival(caras * danoPorCara);
    }
}
