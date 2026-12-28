/**
 * Carta de entrenador. Ejecuta un efecto sobre la partida. Es de tipo
 * "partidario" (una vez por turno) u "objeto" (uso ilimitado). El efecto se
 * resuelve polimorficamente mediante Efecto.
 */
public class CartaEntrenador extends Carta {

    /** Tipo de la carta: "partidario" u "objeto". */
    private final String tipo;
    /** Texto descriptivo de la carta. */
    private final String texto;
    /** Efecto que ejecuta al usarse (polimorfico). */
    private final Efecto efecto;

    /**
     * @param expansion expansion de la carta
     * @param numero    numero dentro de la expansion
     * @param nombre    nombre de la carta
     * @param tipo      "partidario" u "objeto"
     * @param texto     descripcion de la carta
     * @param efecto    efecto asociado (usar EfectoSinEfecto si no aplica)
     */
    public CartaEntrenador(String expansion, int numero, String nombre,
            String tipo, String texto, Efecto efecto) {
        super(expansion, numero, nombre);
        String t = (tipo == null) ? "" : tipo.trim().toLowerCase();
        if (!t.equals("partidario") && !t.equals("objeto")) {
            throw new IllegalArgumentException("El tipo debe ser 'partidario' u 'objeto'.");
        }
        this.tipo = t;
        this.texto = texto;
        this.efecto = efecto;
    }

    /** @return true si la carta es de tipo "partidario" */
    public boolean esPartidario() {
        return tipo.equals("partidario");
    }

    /** @return texto descriptivo de la carta */
    public String getTexto() {
        return texto;
    }

    /** @return efecto asociado a la carta de entrenador */
    public Efecto getEfecto() {
        return efecto;
    }

    @Override
    public String descripcion() {
        StringBuilder sb = new StringBuilder();
        sb.append(datosBase()).append(" | Entrenador (").append(tipo).append(")");
        sb.append(" | Efecto: ").append(efecto.describir());
        if (texto != null && !texto.isEmpty()) {
            sb.append(" | ").append(texto);
        }
        return sb.toString();
    }
}
