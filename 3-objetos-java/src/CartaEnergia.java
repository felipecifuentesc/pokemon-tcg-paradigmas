/**
 * Carta de energia basica (RF03). Su nombre representa el tipo de energia
 * (por ejemplo: Fuego, Agua, Incolora).
 */
public class CartaEnergia extends Carta {

    /**
     * @param expansion expansion de la carta
     * @param numero    numero dentro de la expansion
     * @param nombre    nombre/tipo de la energia
     */
    public CartaEnergia(String expansion, int numero, String nombre) {
        super(expansion, numero, nombre);
    }

    @Override
    public String descripcion() {
        return datosBase() + " | Energia";
    }
}
