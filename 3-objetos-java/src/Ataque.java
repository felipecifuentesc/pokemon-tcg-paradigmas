import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Ataque de un Pokemon. Se reutiliza como habilidad usando un costo
 * vacio. El efecto adicional se resuelve polimorficamente mediante Efecto.
 */
public class Ataque {

    /** Energias requeridas: tipo de energia -&gt; cantidad. */
    private final Map<String, Integer> costo;
    /** Nombre del ataque. */
    private final String nombre;
    /** Texto descriptivo del ataque. */
    private final String descripcion;
    /** Dano base. */
    private final int dano;
    /** Efecto adicional (polimorfico). */
    private final Efecto efecto;

    /**
     * @param costo       energias requeridas (tipo -&gt; cantidad); vacio si es habilidad
     * @param nombre      nombre del ataque
     * @param descripcion texto descriptivo
     * @param dano        dano base (no negativo)
     * @param efecto      efecto asociado (usar EfectoSinEfecto si no aplica)
     */
    public Ataque(Map<String, Integer> costo, String nombre,
                                           String descripcion, int dano,
                                           Efecto efecto) {
        this.costo = new LinkedHashMap<>(costo);
        this.nombre = nombre;
        this.descripcion = descripcion;
        this.dano = dano;
        this.efecto = efecto;
    }

    /** @return nombre del ataque */
    public String getNombre() {
        return nombre;
    }

    /** @return texto descriptivo del ataque */
    public String getDescripcion() {
        return descripcion;
    }

    /** @return copia del costo: tipo de energia -&gt; cantidad */
    public Map<String, Integer> getCosto() {
        return new LinkedHashMap<>(costo);
    }

    /** @return efecto asociado al ataque o habilidad */
    public Efecto getEfecto() {
        return efecto;
    }

    /** @return dano base del ataque */
    public int getDano() {
        return dano;
    }

    /**
     * Indica si las energias dadas alcanzan para pagar el costo del ataque.
     * Los costos "Incolora" se pagan con energias de cualquier tipo.
     *
     * @param energias energias unidas al Pokemon
     * @return true si el costo puede pagarse
     */
    public boolean puedeSerPagadoPor(List<CartaEnergia> energias) {
        Map<String, Integer> disponibles = new HashMap<>();
        for (CartaEnergia e : energias) {
            disponibles.merge(e.getNombre(), 1, Integer::sum);
        }
        int incoloras = 0;
        for (Map.Entry<String, Integer> requisito : costo.entrySet()) {
            if (requisito.getKey().equalsIgnoreCase("Incolora")) {
                incoloras += requisito.getValue();
                continue;
            }
            int tiene = disponibles.getOrDefault(requisito.getKey(), 0);
            if (tiene < requisito.getValue()) {
                return false;
            }
            disponibles.put(requisito.getKey(), tiene - requisito.getValue());
        }
        int restantes = 0;
        for (int cantidad : disponibles.values()) {
            restantes += cantidad;
        }
        return restantes >= incoloras;
    }

    /** @return descripcion legible del ataque con su costo, dano y efecto */
    public String descripcion() {
        StringBuilder sb = new StringBuilder();
        sb.append(nombre).append(" | Dano: ").append(dano);
        sb.append(" | Costo: ").append(costo.isEmpty() ? "(ninguno)" : costo.toString());
        sb.append(" | Efecto: ").append(efecto.describir());
        if (descripcion != null && !descripcion.isEmpty()) {
            sb.append(" | ").append(descripcion);
        }
        return sb.toString();
    }
}
