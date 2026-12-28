import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Mazo de un jugador (RF07, RF08). Coleccion ordenada de exactamente 60 cartas
 * que respeta las reglas de construccion y permite un barajado reproducible a
 * partir de una semilla.
 */
public class Mazo {

    /** Cantidad exacta de cartas que debe tener un mazo. */
    private static final int TAMANO = 60;
    /** Maximo de copias por nombre (no aplica a energias basicas). */
    private static final int MAX_COPIAS = 4;

    /** Nombre identificador del mazo. */
    private final String nombre;
    /** Cartas del mazo en su orden actual. */
    private final List<Carta> cartas;

    /**
     * @param nombre nombre identificador del mazo
     * @param cartas lista de 60 cartas que cumple las reglas del RF07
     */
    public Mazo(String nombre, List<Carta> cartas) {
        validar(cartas);
        this.nombre = nombre;
        this.cartas = new ArrayList<>(cartas);
    }

    /**
     * Verifica las reglas de construccion del mazo (RF07).
     *
     * @param cartas lista de cartas candidata
     */
    private static void validar(List<Carta> cartas) {
        int cantidad = (cartas == null) ? 0 : cartas.size();
        if (cantidad != TAMANO) {
            throw new IllegalArgumentException(
                    "El mazo debe tener exactamente " + TAMANO + " cartas (tiene " + cantidad + ").");
        }
        Map<String, Integer> conteoPorNombre = new HashMap<>();
        boolean tieneBasico = false;
        for (Carta c : cartas) {
            if (c instanceof CartaEnergia) {
                continue; // las energias basicas no tienen limite de copias
            }
            int n = conteoPorNombre.getOrDefault(c.getNombre(), 0) + 1;
            conteoPorNombre.put(c.getNombre(), n);
            if (n > MAX_COPIAS) {
                throw new IllegalArgumentException(
                        "No puede haber mas de " + MAX_COPIAS + " cartas con el nombre '"
                        + c.getNombre() + "'.");
            }
            if (c instanceof CartaPokemon
                    && ((CartaPokemon) c).esBasico()) {
                tieneBasico = true;
            }
        }
        if (!tieneBasico) {
            throw new IllegalArgumentException("El mazo debe contener al menos un Pokemon basico.");
        }
    }

    /**
     * Generador pseudoaleatorio congruencial del enunciado (RF08). Reutilizado
     * tambien para el lanzamiento de moneda (RF09) y efectos de moneda (RF18).
     *
     * @param xn valor actual de la secuencia
     * @return siguiente valor de la secuencia
     */
    public static long siguienteAleatorio(long xn) {
        return (1103515245L * xn + 12345L) % 2147483648L;
    }

    /**
     * Baraja el mazo en su lugar de forma reproducible (RF08), usando el
     * generador congruencial con la semilla dada (mezcla tipo Fisher-Yates).
     *
     * @param semilla semilla inicial de la secuencia
     */
    public void barajar(long semilla) {
        long x = semilla;
        for (int i = cartas.size() - 1; i > 0; i--) {
            x = siguienteAleatorio(x);
            int j = (int) (x % (i + 1));
            Collections.swap(cartas, i, j);
        }
    }

    /**
     * Roba (saca) la carta del tope del mazo.
     *
     * @return la carta del tope, o null si el mazo esta vacio
     */
    public Carta robar() {
        if (cartas.isEmpty()) {
            return null;
        }
        return cartas.remove(0);
    }

    /**
     * Agrega una carta al fondo del mazo (usado para el mulligan inicial).
     *
     * @param carta carta a devolver al mazo
     */
    public void agregar(Carta carta) {
        cartas.add(carta);
    }

    /** @return una copia independiente del mazo (mismas cartas, mismo orden) */
    public Mazo copia() {
        return new Mazo(nombre, new ArrayList<>(cartas));
    }

    /** @return cantidad de cartas actualmente en el mazo */
    public int cantidad() {
        return cartas.size();
    }

    /** @return nombre del mazo */
    public String getNombre() {
        return nombre;
    }

    /** @return resumen corto del mazo (nombre y cantidad de cartas) */
    public String descripcion() {
        return nombre + " (" + cartas.size() + " cartas)";
    }

    /** @return listado numerado con el nombre de cada carta en su orden actual */
    public String contenidoNumerado() {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < cartas.size(); i++) {
            sb.append(String.format("%2d. %s%n", i + 1, cartas.get(i).getNombre()));
        }
        return sb.toString();
    }
}
