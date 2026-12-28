import java.util.ArrayList;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Carga de conveniencia (opcion 8 del menu, no es un RF evaluado). Reproduce el
 * set de cartas reales y los dos mazos de 60 usados en la version en Prolog (linea Rayo /
 * Lucha), cubriendo: 3 entrenadores con efectos distintos, varios basicos y
 * evoluciones, un Pokemon con habilidad (Pidgeot), un Pokemon EX (Pikachu ex),
 * dos tipos de energia y un ataque que aplica estado (Colmillo Trueno).
 */
public class Demo {

    /**
     * @return un efecto vacio reutilizable (no realiza ninguna accion)
     */
    private static Efecto sinEfecto() {
        return new EfectoSinEfecto();
    }

    /** @return costo de energias vacio (para habilidades) */
    private static Map<String, Integer> costo() {
        return new LinkedHashMap<>();
    }

    /**
     * @param tipo     tipo de energia
     * @param cantidad cantidad requerida
     * @return costo con un tipo de energia
     */
    private static Map<String, Integer> costo(String tipo, int cantidad) {
        Map<String, Integer> c = new LinkedHashMap<>();
        c.put(tipo, cantidad);
        return c;
    }

    /**
     * @param tipo1     primer tipo de energia
     * @param cantidad1 cantidad del primer tipo
     * @param tipo2     segundo tipo de energia
     * @param cantidad2 cantidad del segundo tipo
     * @return costo con dos tipos de energia
     */
    private static Map<String, Integer> costo(String tipo1, int cantidad1, String tipo2, int cantidad2) {
        Map<String, Integer> c = new LinkedHashMap<>();
        c.put(tipo1, cantidad1);
        c.put(tipo2, cantidad2);
        return c;
    }

    /**
     * Crea un ataque, lo registra en la lista y lo devuelve.
     *
     * @param registro    lista donde registrar el ataque
     * @param costo       energias requeridas
     * @param nombre      nombre del ataque
     * @param descripcion texto descriptivo
     * @param dano        dano base
     * @param efecto      efecto asociado
     * @return el ataque creado
     */
    private static Ataque atk(List<Ataque> registro,
            Map<String, Integer> costo, String nombre, String descripcion, int dano,
            Efecto efecto) {
        Ataque a =
                new Ataque(costo, nombre, descripcion, dano, efecto);
        registro.add(a);
        return a;
    }

    /**
     * Registra una carta en la lista y la devuelve.
     *
     * @param registro lista donde registrar la carta
     * @param carta    carta a registrar
     * @return la misma carta registrada
     */
    private static Carta reg(List<Carta> registro,
            Carta carta) {
        registro.add(carta);
        return carta;
    }

    /**
     * Agrega n copias (referencias) de una carta a una lista de mazo.
     *
     * @param mazo  lista de cartas del mazo en construccion
     * @param carta carta a agregar
     * @param n     numero de copias
     */
    private static void agregar(List<Carta> mazo,
            Carta carta, int n) {
        for (int i = 0; i < n; i++) {
            mazo.add(carta);
        }
    }

    /**
     * Reemplaza el contenido de las listas de sesion por el set de demostracion:
     * crea las cartas y ataques, y arma dos mazos validos de 60 cartas.
     *
     * @param cartas  lista de sesion de cartas (se limpia y recarga)
     * @param ataques lista de sesion de ataques (se limpia y recarga)
     * @param mazos   lista de sesion de mazos (se limpia y recarga)
     */
    public static void cargarEn(List<Carta> cartas,
            List<Ataque> ataques,
            List<Mazo> mazos) {
        cartas.clear();
        ataques.clear();
        mazos.clear();

        // Energias
        Carta rayo =
                reg(cartas, new CartaEnergia("Energia Basica", 1, "Rayo"));
        Carta lucha =
                reg(cartas, new CartaEnergia("Energia Basica", 2, "Lucha"));

        // Pikachu
        Carta pikachu = reg(cartas, new CartaPokemon(
                "Crimson Invasion", 30, "Pikachu", null, 70, "Rayo", "Lucha", "Metal", 1, false, null,
                Arrays.asList(
                        atk(ataques, costo("Rayo", 1), "Impactrueno", "", 20, sinEfecto()),
                        atk(ataques, costo("Rayo", 2, "Incolora", 1), "Bola Voltio", "", 50, sinEfecto()))));

        // Voltorb -> Electrode
        Carta voltorb = reg(cartas, new CartaPokemon(
                "Shining Legends", 30, "Voltorb", null, 60, "Rayo", "Lucha", null, 1, false, null,
                Arrays.asList(atk(ataques, costo("Rayo", 1), "Bola Relampago", "", 10, sinEfecto()))));
        Carta electrode = reg(cartas, new CartaPokemon(
                "Shining Legends", 31, "Electrode", "Voltorb", 90, "Rayo", "Lucha", null, 1, false, null,
                Arrays.asList(atk(ataques, costo("Rayo", 1), "Bola Relampago", "", 60, sinEfecto()))));

        // Alolan Raichu (evoluciona de Pikachu)
        Carta raichu = reg(cartas, new CartaPokemon(
                "Crimson Invasion", 31, "Alolan Raichu", "Pikachu", 110, "Rayo", "Lucha", "Metal", 1, false, null,
                Arrays.asList(
                        atk(ataques, costo("Rayo", 1), "Psiquico", "", 20, sinEfecto()),
                        atk(ataques, costo("Rayo", 3), "Rayo", "", 80, sinEfecto()))));

        // Electabuzz -> Electivire
        Carta electabuzz = reg(cartas, new CartaPokemon(
                "Ultra Prism", 43, "Electabuzz", null, 80, "Rayo", "Lucha", "Metal", 1, false, null,
                Arrays.asList(atk(ataques, costo("Rayo", 1), "Puno Trueno", "", 30, sinEfecto()))));
        Carta electivire = reg(cartas, new CartaPokemon(
                "Burning Shadows", 43, "Electivire", "Electabuzz", 140, "Rayo", "Lucha", "Metal", 3, false, null,
                Arrays.asList(
                        atk(ataques, costo("Rayo", 2), "Electrocanon", "", 50, sinEfecto()),
                        atk(ataques, costo("Rayo", 4), "Voltio Salvaje", "", 120, sinEfecto()))));

        // Blitzle -> Zebstrika
        Carta blitzle = reg(cartas, new CartaPokemon(
                "Lost Thunder", 81, "Blitzle", null, 60, "Rayo", "Lucha", "Metal", 1, false, null,
                Arrays.asList(atk(ataques, costo("Incolora", 1), "Cornada", "", 10, sinEfecto()))));
        Carta zebstrika = reg(cartas, new CartaPokemon(
                "Lost Thunder", 82, "Zebstrika", "Blitzle", 110, "Rayo", "Lucha", "Metal", 1, false, null,
                Arrays.asList(atk(ataques, costo("Rayo", 2), "Patada Salvaje", "", 40, sinEfecto()))));

        // Raikou (ataque que aplica estado con moneda)
        Carta raikou = reg(cartas, new CartaPokemon(
                "Shining Legends", 32, "Raikou", null, 120, "Rayo", "Lucha", "Metal", 2, false, null,
                Arrays.asList(
                        atk(ataques, costo("Rayo", 2), "Impacto Trueno", "", 30, sinEfecto()),
                        atk(ataques, costo("Rayo", 3), "Colmillo Trueno",
                                "Lanza una moneda. Si sale cara, paraliza al rival.", 60,
                                new EfectoMonedaEstado(
                                        EstadoPokemon.PARALIZADO)))));

        // Pidgey -> Pidgeotto -> Pidgeot (con habilidad)
        Carta pidgey = reg(cartas, new CartaPokemon(
                "Team Up", 121, "Pidgey", null, 60, "Incolora", "Rayo", "Lucha", 1, false, null,
                Arrays.asList(atk(ataques, costo("Incolora", 1), "Ataque Ala", "", 20, sinEfecto()))));
        Carta pidgeotto = reg(cartas, new CartaPokemon(
                "Team Up", 123, "Pidgeotto", "Pidgey", 80, "Incolora", "Rayo", "Lucha", 1, false, null,
                Arrays.asList(atk(ataques, costo("Incolora", 2), "Ataque Ala", "", 40, sinEfecto()))));
        Ataque busquedaRapida = atk(ataques, costo(), "Busqueda Rapida",
                "Una vez por turno, roba 1 carta.", 0, new EfectoRobarCartas(1));
        Carta pidgeot = reg(cartas, new CartaPokemon(
                "FireRed & LeafGreen", 10, "Pidgeot", "Pidgeotto", 100, "Incolora", "Rayo", "Lucha", 0, false,
                busquedaRapida,
                Arrays.asList(atk(ataques, costo("Incolora", 2), "Clutch", "", 40, sinEfecto()))));

        // Pikachu ex (EX)
        Carta pikachuEX = reg(cartas, new CartaPokemon(
                "SVP Promo", 106, "Pikachu ex", null, 200, "Rayo", "Lucha", null, 1, true, null,
                Arrays.asList(atk(ataques, costo("Rayo", 2, "Incolora", 1), "Rayo", "", 120, sinEfecto()))));

        // Riolu -> Lucario (tipo Lucha)
        Carta riolu = reg(cartas, new CartaPokemon(
                "Ultra Prism", 66, "Riolu", null, 70, "Lucha", "Psiquico", null, 1, false, null,
                Arrays.asList(atk(ataques, costo("Lucha", 1), "Jab", "", 10, sinEfecto()))));
        Carta lucario = reg(cartas, new CartaPokemon(
                "Scarlet & Violet", 114, "Lucario", "Riolu", 130, "Lucha", "Psiquico", null, 2, false, null,
                Arrays.asList(
                        atk(ataques, costo("Lucha", 1), "Avenging Knuckle", "", 30, sinEfecto()),
                        atk(ataques, costo("Lucha", 1, "Incolora", 2), "Accelerating Stab", "", 120, sinEfecto()))));

        // Entrenadores (3 efectos distintos)
        Carta hau = reg(cartas, new CartaEntrenador(
                "Celestial Storm", 132, "Hau", "partidario", "Roba 3 cartas.",
                new EfectoRobarCartas(3)));
        Carta pocion = reg(cartas, new CartaEntrenador(
                "Sun & Moon", 127, "Pocion", "objeto", "Cura 30 puntos de dano.",
                new EfectoCurar(30)));
        Carta cambio = reg(cartas, new CartaEntrenador(
                "Celestial Storm", 147, "Cambio", "objeto", "Cambia tu Pokemon Activo.",
                new EfectoCambiarActivo()));

        // Mazo 1 (60 cartas)
        List<Carta> l1 = new ArrayList<>();
        agregar(l1, pikachu, 3);
        agregar(l1, voltorb, 3);
        agregar(l1, electrode, 2);
        agregar(l1, raichu, 2);
        agregar(l1, electabuzz, 2);
        agregar(l1, electivire, 1);
        agregar(l1, blitzle, 2);
        agregar(l1, zebstrika, 1);
        agregar(l1, raikou, 1);
        agregar(l1, pikachuEX, 1);
        agregar(l1, pidgey, 2);
        agregar(l1, pidgeotto, 1);
        agregar(l1, pidgeot, 1);
        agregar(l1, riolu, 2);
        agregar(l1, lucario, 1);
        agregar(l1, hau, 3);
        agregar(l1, pocion, 2);
        agregar(l1, cambio, 2);
        agregar(l1, rayo, 22);
        agregar(l1, lucha, 6);
        mazos.add(new Mazo("Mazo Rayo-Lucha (1)", l1));

        // Mazo 2 (60 cartas)
        List<Carta> l2 = new ArrayList<>();
        agregar(l2, voltorb, 4);
        agregar(l2, pikachu, 2);
        agregar(l2, electrode, 3);
        agregar(l2, raichu, 1);
        agregar(l2, electabuzz, 2);
        agregar(l2, electivire, 1);
        agregar(l2, blitzle, 1);
        agregar(l2, zebstrika, 1);
        agregar(l2, raikou, 1);
        agregar(l2, pikachuEX, 1);
        agregar(l2, pidgey, 2);
        agregar(l2, pidgeotto, 2);
        agregar(l2, pidgeot, 1);
        agregar(l2, riolu, 2);
        agregar(l2, lucario, 1);
        agregar(l2, hau, 2);
        agregar(l2, pocion, 3);
        agregar(l2, cambio, 2);
        agregar(l2, rayo, 22);
        agregar(l2, lucha, 6);
        mazos.add(new Mazo("Mazo Rayo-Lucha (2)", l2));
    }
}
