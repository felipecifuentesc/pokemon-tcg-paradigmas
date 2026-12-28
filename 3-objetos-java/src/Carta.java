/**
 * Carta base del juego (RF01). Clase abstracta de la que derivan las tres
 * familias: energia, Pokemon y entrenador. Reune los atributos comunes y
 * asigna el id autoincremental unico compartido por todas las cartas.
 */
public abstract class Carta {

    /** Contador compartido: la primera carta creada obtiene id 0. */
    private static int contadorId = 0;

    /** Id unico autoincremental de la carta. */
    private final int id;
    /** Expansion a la que pertenece. */
    private final String expansion;
    /** Numero de la carta en su expansion. */
    private final int numero;
    /** Nombre de la carta. */
    private final String nombre;

    /**
     * @param expansion nombre de la expansion
     * @param numero    numero de la carta dentro de la expansion
     * @param nombre    nombre de la carta
     */
    protected Carta(String expansion, int numero, String nombre) {
        this.id = contadorId++;
        this.expansion = expansion;
        this.numero = numero;
        this.nombre = nombre;
    }

    /** @return nombre de la carta */
    public String getNombre() {
        return nombre;
    }

    /** @return texto con los datos comunes de la carta */
    protected String datosBase() {
        return "[id=" + id + "] " + nombre + " (" + expansion + " #" + numero + ")";
    }

    /** @return descripcion legible de la carta, resuelta polimorficamente */
    public abstract String descripcion();
}
