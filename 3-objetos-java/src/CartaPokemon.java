import java.util.ArrayList;
import java.util.List;

/**
 * Carta Pokemon (RF05). Puede ser basica o evolucion. Tiene PS, tipo, posible
 * debilidad y resistencia, costo de retirada, marca EX, una habilidad opcional
 * (un Ataque sin costo) y hasta 3 ataques (2 si tiene habilidad).
 */
public class CartaPokemon extends Carta {

    /** Nombre del Pokemon del que evoluciona; null si es basico. */
    private final String evolucionaDe;
    /** Puntos de salud maximos. */
    private final int ps;
    /** Tipo del Pokemon. */
    private final String tipo;
    /** Tipo al que es debil; null si no tiene. */
    private final String debilidad;
    /** Tipo al que resiste; null si no tiene. */
    private final String resistencia;
    /** Cantidad de energias incoloras para retirarse. */
    private final int costoRetirada;
    /** true si es Pokemon EX. */
    private final boolean esEX;
    /** Habilidad opcional (un Ataque sin costo); null si no tiene. */
    private final Ataque habilidad;
    /** Ataques del Pokemon (maximo 3; maximo 2 si tiene habilidad). */
    private final List<Ataque> ataques;

    /**
     * @param expansion     expansion de la carta
     * @param numero        numero dentro de la expansion
     * @param nombre        nombre del Pokemon
     * @param evolucionaDe  nombre del Pokemon del que evoluciona; null si es basico
     * @param ps            puntos de salud (debe ser mayor a 0)
     * @param tipo          tipo del Pokemon
     * @param debilidad     tipo al que es debil; null si no tiene
     * @param resistencia   tipo al que resiste; null si no tiene
     * @param costoRetirada energias incoloras para retirarse (0 si no tiene)
     * @param esEX          true si es Pokemon EX
     * @param habilidad     habilidad (Ataque sin costo); null si no tiene
     * @param ataques       lista de ataques (max 3; max 2 si tiene habilidad)
     */
    public CartaPokemon(String expansion, int numero, String nombre,
            String evolucionaDe, int ps, String tipo, String debilidad, String resistencia,
            int costoRetirada, boolean esEX, Ataque habilidad,
            List<Ataque> ataques) {
        super(expansion, numero, nombre);
        if (ps <= 0) {
            throw new IllegalArgumentException("Los PS deben ser mayores a 0.");
        }
        int cantidad = (ataques == null) ? 0 : ataques.size();
        int maximo = (habilidad != null) ? 2 : 3;
        if (cantidad > maximo) {
            throw new IllegalArgumentException(
                    "Un Pokemon tiene maximo " + maximo + " ataques"
                    + (habilidad != null ? " cuando posee habilidad." : "."));
        }
        this.evolucionaDe = evolucionaDe;
        this.ps = ps;
        this.tipo = tipo;
        this.debilidad = debilidad;
        this.resistencia = resistencia;
        this.costoRetirada = costoRetirada;
        this.esEX = esEX;
        this.habilidad = habilidad;
        this.ataques = new ArrayList<>(cantidad == 0 ? new ArrayList<>() : ataques);
    }

    /** @return true si es un Pokemon basico (no evoluciona de otro) */
    public boolean esBasico() {
        return evolucionaDe == null;
    }

    /** @return nombre del Pokemon del que evoluciona, o null si es basico */
    public String getEvolucionaDe() {
        return evolucionaDe;
    }

    /** @return habilidad del Pokemon (un Ataque sin costo), o null si no tiene */
    public Ataque getHabilidad() {
        return habilidad;
    }

    /** @return true si es un Pokemon EX */
    public boolean esEX() {
        return esEX;
    }

    /** @return lista de ataques del Pokemon */
    public List<Ataque> getAtaques() {
        return ataques;
    }

    /**
     * Busca un ataque por su nombre.
     *
     * @param nombreAtaque nombre buscado
     * @return el ataque, o null si el Pokemon no lo tiene
     */
    public Ataque buscarAtaque(String nombreAtaque) {
        for (Ataque a : ataques) {
            if (a.getNombre().equals(nombreAtaque)) {
                return a;
            }
        }
        return null;
    }

    /** @return puntos de salud maximos */
    public int getPs() {
        return ps;
    }

    /** @return tipo del Pokemon */
    public String getTipo() {
        return tipo;
    }

    /** @return tipo al que es debil, o null si no tiene */
    public String getDebilidad() {
        return debilidad;
    }

    /** @return tipo al que resiste, o null si no tiene */
    public String getResistencia() {
        return resistencia;
    }

    /** @return cantidad de energias a descartar para retirarse */
    public int getCostoRetirada() {
        return costoRetirada;
    }

    @Override
    public String descripcion() {
        StringBuilder sb = new StringBuilder();
        sb.append(datosBase()).append(" | Pokemon").append(esEX ? " EX" : "");
        sb.append(" | PS: ").append(ps);
        sb.append(" | Tipo: ").append(tipo);
        sb.append(esBasico() ? " | Basico" : " | Evoluciona de: " + evolucionaDe);
        sb.append(" | Debilidad: ").append(debilidad == null ? "-" : debilidad);
        sb.append(" | Resistencia: ").append(resistencia == null ? "-" : resistencia);
        sb.append(" | Costo retirada: ").append(costoRetirada);
        if (habilidad != null) {
            sb.append(" | Habilidad: ").append(habilidad.getNombre());
        }
        sb.append(" | Ataques: ").append(ataques.size());
        return sb.toString();
    }
}
