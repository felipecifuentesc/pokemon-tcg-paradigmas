/**
 * Estados especiales que puede tener un Pokemon en juego (regla 12).
 */
public enum EstadoPokemon {
    /** Sin estado especial. */
    NORMAL,
    /** No puede atacar ni retirarse; puede despertar al final del turno. */
    DORMIDO,
    /** No puede atacar ni retirarse; se cura al final del turno. */
    PARALIZADO,
    /** Antes de atacar lanza una moneda; si sale cruz se hace 30 y falla. */
    CONFUNDIDO,
    /** Recibe 10 de dano al final de cada turno. */
    ENVENENADO
}
