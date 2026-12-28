import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Scanner;

/**
 * Punto de entrada del programa. Solo gestiona el menu interactivo (RF02):
 * lee la opcion, delega en los TDA correspondientes y muestra la
 * retroalimentacion. No contiene logica de dominio del juego.
 */
public class    Main {

    /** Cartas creadas durante la sesion (energias, Pokemon, entrenadores). */
    private static final List<Carta> cartas = new ArrayList<>();

    /** Ataques creados durante la sesion (disponibles para armar Pokemon). */
    private static final List<Ataque> ataques = new ArrayList<>();

    /** Mazos creados durante la sesion (disponibles para barajar e iniciar juego). */
    private static final List<Mazo> mazos = new ArrayList<>();

    /** Partida en curso (null si aun no se ha iniciado). */
    private static Juego juego = null;

    /** Recomendaciones de IA obtenidas y guardadas (RF-Opcional). */
    private static final List<String> recomendacionesIA = new ArrayList<>();

    /**
     * Inicia el bucle del menu principal.
     *
     * @param args no se utilizan
     */
    public static void main(String[] args) {
        Scanner entrada = new Scanner(System.in);
        boolean salir = false;

        while (!salir) {
            mostrarMenu();
            System.out.print("Ingrese su opcion: > ");
            String opcion = entrada.nextLine().trim();

            switch (opcion) {
                case "1":  crearCartaEnergia(entrada); break;
                case "2":  crearAtaque(entrada); break;
                case "3":  crearCartaPokemon(entrada); break;
                case "4":  crearCartaEntrenador(entrada); break;
                case "5":  crearMazo(entrada); break;
                case "6":  barajarMazo(entrada); break;
                case "7":  iniciarJuego(entrada); break;
                case "8":  cargarDemo(entrada); break;
                case "9":  mostrarJuego(entrada); break;
                case "10": jugarABanca(entrada); break;
                case "11": cambiarPokemonActivo(entrada); break;
                case "12": robarCarta(); break;
                case "13": usarCartaEnergia(entrada); break;
                case "14": evolucionarPokemon(entrada); break;
                case "15": usarCartaEntrenador(entrada); break;
                case "16": usarHabilidadPokemon(entrada); break;
                case "17": usarAtaquePokemon(entrada); break;
                case "18": obtenerRecomendacionesIA(entrada); break;
                case "19": verRecomendacionesIA(); break;
                case "0":
                    salir = true;
                    System.out.println("[Sistema] Saliendo. Hasta luego.");
                    break;
                default:
                    System.out.println("[Sistema] Opcion no valida. Intente nuevamente.");
            }
            System.out.println();
        }
        entrada.close();
    }

    /**
     * Imprime el menu de opciones disponibles.
     */
    private static void mostrarMenu() {
        System.out.println("======== POKEMON TCG - Paradigma Orientado a Objetos ========");
        System.out.println("Bienvenido. Seleccione una opcion:");
        System.out.println();
        System.out.println("--- Construccion / Setup ---");
        System.out.println(" 1. Crear carta de energia            (RF03)");
        System.out.println(" 2. Crear ataque                      (RF04)");
        System.out.println(" 3. Crear carta Pokemon               (RF05)");
        System.out.println(" 4. Crear carta de entrenador         (RF06)");
        System.out.println(" 5. Crear mazo (a partir de cartas)   (RF07)");
        System.out.println(" 6. Barajar un mazo (con semilla)     (RF08)");
        System.out.println(" 7. Iniciar juego (2 mazos + semilla) (RF09)");
        System.out.println(" 8. Cargar partida de demostracion    (Demo)");
        System.out.println();
        System.out.println("--- Durante la partida ---");
        System.out.println(" 9. Mostrar estado del juego          (RF10)");
        System.out.println("10. Jugar Pokemon a la banca          (RF11)");
        System.out.println("11. Cambiar Pokemon activo            (RF12)");
        System.out.println("12. Robar carta del mazo              (RF13)");
        System.out.println("13. Unir energia a un Pokemon         (RF14)");
        System.out.println("14. Evolucionar un Pokemon            (RF15)");
        System.out.println("15. Usar carta de entrenador          (RF16)");
        System.out.println("16. Usar habilidad de un Pokemon      (RF17)");
        System.out.println("17. Usar ataque del activo / pasar    (RF18)");
        System.out.println();
        System.out.println("--- Extras ---");
        System.out.println("18. Obtener recomendaciones IA        (RF-Opcional)");
        System.out.println("19. Ver recomendaciones IA guardadas  (RF-Opcional)");
        System.out.println();
        System.out.println(" 0. Salir");
        System.out.println();
    }

    /**
     * Verifica si no hay una partida iniciada e informa por consola.
     *
     * @return true si no hay partida (ya mostro el mensaje); false si hay partida
     */
    private static boolean sinPartida() {
        if (juego == null) {
            System.out.println("[Sistema] No hay partida iniciada (use la opcion 7 u 8).");
            return true;
        }
        return false;
    }

    /**
     * Opcion 1 (RF03): pide los datos y crea una carta de energia.
     *
     * @param sc lector de entrada
     */
    private static void crearCartaEnergia(Scanner sc) {
        System.out.print("Expansion: ");
        String expansion = sc.nextLine().trim();
        System.out.print("Numero: ");
        int numero = leerEntero(sc);
        System.out.print("Nombre/tipo (ej: Fuego, Agua, Incolora): ");
        String nombre = sc.nextLine().trim();

        Carta carta =
                new CartaEnergia(expansion, numero, nombre);
        cartas.add(carta);
        System.out.println("[OK] Carta de energia creada -> " + carta.descripcion());
    }

    /**
     * Opcion 2 (RF04): pide los datos y crea un ataque (con efecto vacio por ahora).
     *
     * @param sc lector de entrada
     */
    private static void crearAtaque(Scanner sc) {
        System.out.print("Nombre del ataque: ");
        String nombre = sc.nextLine().trim();
        System.out.print("Descripcion: ");
        String descripcion = sc.nextLine().trim();
        System.out.print("Dano base: ");
        int dano = leerEntero(sc);

        Map<String, Integer> costo = new LinkedHashMap<>();
        System.out.print("Cuantos tipos de energia tiene el costo? (0 si ninguno): ");
        int tipos = leerEntero(sc);
        for (int i = 0; i < tipos; i++) {
            System.out.print("  Tipo de energia: ");
            String tipo = sc.nextLine().trim();
            System.out.print("  Cantidad: ");
            int cantidad = leerEntero(sc);
            costo.put(tipo, cantidad);
        }

        Efecto efecto = seleccionarEfecto(sc);
        Ataque ataque = new Ataque(
                costo, nombre, descripcion, dano, efecto);
        ataques.add(ataque);
        System.out.println("[OK] Ataque creado -> " + ataque.descripcion());
    }

    /**
     * Lee un entero desde consola, reintentando si el texto no es valido.
     *
     * @param sc lector de entrada
     * @return el entero ingresado
     */
    private static int leerEntero(Scanner sc) {
        while (true) {
            String linea = sc.nextLine().trim();
            try {
                return Integer.parseInt(linea);
            } catch (NumberFormatException e) {
                System.out.print("Numero invalido, intente de nuevo: ");
            }
        }
    }

    /**
     * Opcion 3 (RF05): pide los datos y crea una carta Pokemon, reutilizando
     * ataques ya creados.
     *
     * @param sc lector de entrada
     */
    private static void crearCartaPokemon(Scanner sc) {
        System.out.print("Expansion: ");
        String expansion = sc.nextLine().trim();
        System.out.print("Numero: ");
        int numero = leerEntero(sc);
        System.out.print("Nombre: ");
        String nombre = sc.nextLine().trim();

        String evolucionaDe = null;
        if (!leerSiNo(sc, "Es un Pokemon basico? (s/n): ")) {
            System.out.print("Evoluciona de (nombre del Pokemon anterior): ");
            evolucionaDe = sc.nextLine().trim();
        }

        System.out.print("PS: ");
        int ps = leerEntero(sc);
        System.out.print("Tipo (ej: Fuego, Agua, Planta): ");
        String tipo = sc.nextLine().trim();
        System.out.print("Debilidad (enter si no tiene): ");
        String debilidad = vacioANull(sc.nextLine().trim());
        System.out.print("Resistencia (enter si no tiene): ");
        String resistencia = vacioANull(sc.nextLine().trim());
        System.out.print("Costo de retirada (0 si no tiene): ");
        int costoRetirada = leerEntero(sc);
        boolean esEX = leerSiNo(sc, "Es Pokemon EX? (s/n): ");

        Ataque habilidad = null;
        if (leerSiNo(sc, "Tiene habilidad? (s/n): ")) {
            System.out.println("Ataques creados (se usara uno como habilidad):");
            mostrarAtaques();
            habilidad = seleccionarAtaque(sc);
        }

        int maximo = (habilidad != null) ? 2 : 3;
        List<Ataque> ataquesPokemon = new ArrayList<>();
        System.out.print("Cuantos ataques tendra? (0 a " + maximo + "): ");
        int cantidad = leerEntero(sc);
        if (cantidad > 0) {
            System.out.println("Ataques creados:");
            mostrarAtaques();
            for (int i = 0; i < cantidad; i++) {
                Ataque a = seleccionarAtaque(sc);
                if (a != null) {
                    ataquesPokemon.add(a);
                }
            }
        }

        try {
            Carta carta = new CartaPokemon(
                    expansion, numero, nombre, evolucionaDe, ps, tipo, debilidad, resistencia,
                    costoRetirada, esEX, habilidad, ataquesPokemon);
            cartas.add(carta);
            System.out.println("[OK] Carta Pokemon creada -> " + carta.descripcion());
        } catch (IllegalArgumentException e) {
            System.out.println("[Error] No se pudo crear la carta: " + e.getMessage());
        }
    }

    /**
     * Opcion 4 (RF06): pide los datos y crea una carta de entrenador (con efecto
     * vacio por ahora).
     *
     * @param sc lector de entrada
     */
    private static void crearCartaEntrenador(Scanner sc) {
        System.out.print("Expansion: ");
        String expansion = sc.nextLine().trim();
        System.out.print("Numero: ");
        int numero = leerEntero(sc);
        System.out.print("Nombre: ");
        String nombre = sc.nextLine().trim();
        System.out.print("Tipo (partidario/objeto): ");
        String tipo = sc.nextLine().trim();
        System.out.print("Texto/descripcion: ");
        String texto = sc.nextLine().trim();

        Efecto efecto = seleccionarEfecto(sc);
        try {
            Carta carta = new CartaEntrenador(
                    expansion, numero, nombre, tipo, texto, efecto);
            cartas.add(carta);
            System.out.println("[OK] Carta de entrenador creada -> " + carta.descripcion());
        } catch (IllegalArgumentException e) {
            System.out.println("[Error] No se pudo crear la carta: " + e.getMessage());
        }
    }

    /**
     * Muestra los ataques creados con su indice para poder seleccionarlos.
     */
    private static void mostrarAtaques() {
        if (ataques.isEmpty()) {
            System.out.println("  (no hay ataques creados; use la opcion 2)");
            return;
        }
        for (int i = 0; i < ataques.size(); i++) {
            System.out.println("  [" + i + "] " + ataques.get(i).descripcion());
        }
    }

    /**
     * Pide un indice y devuelve el ataque correspondiente de la lista de sesion.
     *
     * @param sc lector de entrada
     * @return el ataque elegido, o null si el indice no es valido
     */
    private static Ataque seleccionarAtaque(Scanner sc) {
        if (ataques.isEmpty()) {
            return null;
        }
        System.out.print("  Indice del ataque: ");
        int idx = leerEntero(sc);
        if (idx < 0 || idx >= ataques.size()) {
            System.out.println("  Indice invalido; se omite.");
            return null;
        }
        return ataques.get(idx);
    }

    /**
     * Pregunta si/no al usuario.
     *
     * @param sc     lector de entrada
     * @param prompt texto de la pregunta
     * @return true si la respuesta empieza por 's'
     */
    private static boolean leerSiNo(Scanner sc, String prompt) {
        System.out.print(prompt);
        String r = sc.nextLine().trim().toLowerCase();
        return r.equals("s") || r.equals("si") || r.equals("sí");
    }

    /**
     * Convierte un texto vacio en null (para atributos opcionales).
     *
     * @param s texto ingresado
     * @return null si el texto esta vacio; el mismo texto en caso contrario
     */
    private static String vacioANull(String s) {
        return (s == null || s.isEmpty()) ? null : s;
    }

    /**
     * Opcion 5 (RF07): arma un mazo agregando cartas ya creadas (por indice y
     * cantidad de copias) y valida las reglas de construccion.
     *
     * @param sc lector de entrada
     */
    private static void crearMazo(Scanner sc) {
        if (cartas.isEmpty()) {
            System.out.println("[Sistema] Primero cree cartas (opciones 1-4).");
            return;
        }
        System.out.print("Nombre del mazo: ");
        String nombre = sc.nextLine().trim();

        System.out.println("Cartas creadas:");
        mostrarCartas();
        System.out.println("Agregue cartas hasta llegar a 60.");

        List<Carta> seleccion = new ArrayList<>();
        boolean terminar = false;
        while (!terminar) {
            System.out.print("Indice de carta a agregar (-1 para terminar): ");
            int idx = leerEntero(sc);
            if (idx == -1) {
                terminar = true;
            } else if (idx < 0 || idx >= cartas.size()) {
                System.out.println("Indice invalido.");
            } else {
                System.out.print("Cuantas copias? ");
                int copias = leerEntero(sc);
                for (int i = 0; i < copias; i++) {
                    seleccion.add(cartas.get(idx));
                }
                System.out.println("  (van " + seleccion.size() + " cartas)");
            }
        }

        try {
            Mazo mazo =
                    new Mazo(nombre, seleccion);
            mazos.add(mazo);
            System.out.println("[OK] Mazo creado -> " + mazo.descripcion());
        } catch (IllegalArgumentException e) {
            System.out.println("[Error] No se pudo crear el mazo: " + e.getMessage());
        }
    }

    /**
     * Opcion 6 (RF08): baraja un mazo elegido usando una semilla reproducible.
     *
     * @param sc lector de entrada
     */
    private static void barajarMazo(Scanner sc) {
        if (mazos.isEmpty()) {
            System.out.println("[Sistema] Primero cree un mazo (opcion 5).");
            return;
        }
        System.out.println("Mazos creados:");
        mostrarMazos();
        System.out.print("Indice del mazo a barajar: ");
        int idx = leerEntero(sc);
        if (idx < 0 || idx >= mazos.size()) {
            System.out.println("Indice invalido.");
            return;
        }
        System.out.print("Semilla (numero): ");
        long semilla = leerLong(sc);

        Mazo mazo = mazos.get(idx);
        mazo.barajar(semilla);
        System.out.println("[OK] Mazo '" + mazo.getNombre() + "' barajado con semilla "
                + semilla + ". Nuevo orden:");
        System.out.print(mazo.contenidoNumerado());
    }

    /**
     * Opcion 18 (RF-Opcional): consulta a Google Gemini recomendaciones en base
     * al estado de la partida o a un mazo, y las guarda.
     *
     * @param sc lector de entrada
     */
    private static void obtenerRecomendacionesIA(Scanner sc) {
        System.out.println("Base para las recomendaciones:");
        System.out.println("  1. Estado de la partida actual");
        System.out.println("  2. Un mazo creado");
        System.out.print("Opcion: ");
        String op = sc.nextLine().trim();

        String contexto;
        if (op.equals("1")) {
            if (juego == null) {
                System.out.println("[Sistema] No hay partida iniciada (use la opcion 7 u 8).");
                return;
            }
            contexto = juego.mostrar(1);
        } else if (op.equals("2")) {
            if (mazos.isEmpty()) {
                System.out.println("[Sistema] No hay mazos creados (use la opcion 5 u 8).");
                return;
            }
            System.out.println("Mazos creados:");
            mostrarMazos();
            System.out.print("Indice del mazo: ");
            int idx = leerEntero(sc);
            if (idx < 0 || idx >= mazos.size()) {
                System.out.println("Indice invalido.");
                return;
            }
            contexto = "Mazo '" + mazos.get(idx).getNombre() + "':\n" + mazos.get(idx).contenidoNumerado();
        } else {
            System.out.println("Opcion invalida.");
            return;
        }

        System.out.println("[Sistema] Consultando a Gemini (requiere GEMINI_API_KEY e internet)...");
        try {
            List<String> recs = RecomendadorIA.obtenerRecomendaciones(contexto);
            recomendacionesIA.clear();
            recomendacionesIA.addAll(recs);
            System.out.println("[OK] Se obtuvieron " + recs.size()
                    + " recomendaciones. Use la opcion 19 para verlas.");
        } catch (IllegalStateException e) {
            System.out.println("[Error] " + e.getMessage());
        }
    }

    /**
     * Opcion 19 (RF-Opcional): muestra las recomendaciones de IA guardadas.
     */
    private static void verRecomendacionesIA() {
        if (recomendacionesIA.isEmpty()) {
            System.out.println("[Sistema] No hay recomendaciones guardadas. Use la opcion 18.");
            return;
        }
        System.out.println("=== Recomendaciones IA ===");
        for (int i = 0; i < recomendacionesIA.size(); i++) {
            System.out.println((i + 1) + ". " + recomendacionesIA.get(i));
        }
    }

    /**
     * Opcion 8 (conveniencia, no evaluada): carga el set de cartas y los dos
     * mazos de demostracion e inicia una partida.
     *
     * @param sc lector de entrada
     */
    private static void cargarDemo(Scanner sc) {
        Demo.cargarEn(cartas, ataques, mazos);
        System.out.println("[OK] Demo cargada: " + cartas.size() + " cartas, " + ataques.size()
                + " ataques y " + mazos.size() + " mazos (linea Rayo/Lucha, con EX, habilidad y estados).");
        System.out.print("Semilla para iniciar la partida demo: ");
        long semilla = leerLong(sc);
        juego = Juego.iniciar(mazos.get(0), mazos.get(1), semilla);
        System.out.println("[Sistema] Partida demo iniciada. Comienza " + juego.getTurno().getNombre() + ".");
        System.out.println("[Sistema] Use la opcion 9 para ver el estado de la partida.");
    }

    /**
     * Opcion 7 (RF09): inicia una partida a partir de dos mazos y una semilla.
     *
     * @param sc lector de entrada
     */
    private static void iniciarJuego(Scanner sc) {
        if (mazos.isEmpty()) {
            System.out.println("[Sistema] Primero cree al menos un mazo (opcion 5).");
            return;
        }
        System.out.println("Mazos creados:");
        mostrarMazos();
        System.out.print("Indice del mazo del Jugador 1: ");
        int i1 = leerEntero(sc);
        System.out.print("Indice del mazo del Jugador 2: ");
        int i2 = leerEntero(sc);
        if (i1 < 0 || i1 >= mazos.size() || i2 < 0 || i2 >= mazos.size()) {
            System.out.println("Indice invalido.");
            return;
        }
        System.out.print("Semilla: ");
        long semilla = leerLong(sc);

        Mazo m1 = mazos.get(i1);
        Mazo m2 = mazos.get(i2);
        System.out.println("[Sistema] Iniciando juego con los mazos '" + m1.getNombre()
                + "' y '" + m2.getNombre() + "', semilla " + semilla + "...");
        juego = Juego.iniciar(m1, m2, semilla);
        System.out.println("[Sistema] La moneda decidio que comienza el "
                + juego.getTurno().getNombre() + ".");
        System.out.println("[OK] Juego iniciado correctamente.");
    }

    /**
     * Opcion 9 (RF10): imprime el estado de la partida desde la perspectiva de
     * un jugador. La logica arma el string; aqui solo se imprime.
     *
     * @param sc lector de entrada
     */
    private static void mostrarJuego(Scanner sc) {
        if (sinPartida()) {
            return;
        }
        System.out.print("Perspectiva de que jugador? (1/2): ");
        int num = leerEntero(sc);
        if (num != 1 && num != 2) {
            System.out.println("Debe ser 1 o 2.");
            return;
        }
        System.out.println(juego.mostrar(num));
    }

    /**
     * Opcion 10 (RF11): juega un Pokemon basico de la mano a la banca.
     *
     * @param sc lector de entrada
     */
    private static void jugarABanca(Scanner sc) {
        if (sinPartida()) {
            return;
        }
        Jugador jugador = juego.getTurno();
        List<Carta> mano = jugador.getMano();
        if (mano.isEmpty()) {
            System.out.println("[Sistema] La mano esta vacia.");
            return;
        }
        System.out.println("Mano de " + jugador.getNombre() + ":");
        for (int i = 0; i < mano.size(); i++) {
            System.out.println("  [" + i + "] " + mano.get(i).descripcion());
        }
        System.out.print("Indice de la carta a jugar a la banca: ");
        int idx = leerEntero(sc);
        if (idx < 0 || idx >= mano.size()) {
            System.out.println("Indice invalido.");
            return;
        }
        Carta carta = mano.get(idx);
        try {
            juego.jugarABanca(carta);
            System.out.println("[OK] " + carta.getNombre() + " fue jugado a la banca.");
        } catch (IllegalArgumentException | IllegalStateException e) {
            System.out.println("[Error] " + e.getMessage());
        }
    }

    /**
     * Opcion 11 (RF12): pone un Pokemon de la banca como activo.
     *
     * @param sc lector de entrada
     */
    private static void cambiarPokemonActivo(Scanner sc) {
        if (sinPartida()) {
            return;
        }
        Jugador jugador = juego.getTurno();
        List<CartaEnJuego> banca = jugador.getBanca();
        if (banca.isEmpty()) {
            System.out.println("[Sistema] No hay Pokemon en la banca (use la opcion 10).");
            return;
        }
        System.out.println("Banca de " + jugador.getNombre() + ":");
        for (int i = 0; i < banca.size(); i++) {
            System.out.println("  [" + i + "] " + banca.get(i).descripcion());
        }
        System.out.print("Indice del Pokemon a poner como activo: ");
        int idx = leerEntero(sc);
        if (idx < 0 || idx >= banca.size()) {
            System.out.println("Indice invalido.");
            return;
        }
        CartaEnJuego objetivo = banca.get(idx);
        try {
            juego.cambiarPokemonActivo(objetivo);
            System.out.println("[OK] " + objetivo.getPokemon().getNombre()
                    + " es ahora el Pokemon activo.");
        } catch (IllegalArgumentException | IllegalStateException e) {
            System.out.println("[Error] " + e.getMessage());
        }
    }

    /**
     * Opcion 13 (RF14): une una energia de la mano a un Pokemon en juego.
     *
     * @param sc lector de entrada
     */
    private static void usarCartaEnergia(Scanner sc) {
        if (sinPartida()) {
            return;
        }
        Jugador jugador = juego.getTurno();
        CartaEnJuego objetivo = seleccionarPokemonEnJuego(jugador, sc);
        if (objetivo == null) {
            return;
        }
        Carta carta = seleccionarCartaMano(jugador, sc);
        if (carta == null) {
            return;
        }
        if (!(carta instanceof CartaEnergia)) {
            System.out.println("[Error] Esa carta no es una energia.");
            return;
        }
        try {
            juego.usarCartaEnergia((CartaEnergia) carta, objetivo);
            System.out.println("[OK] Energia " + carta.getNombre() + " unida a "
                    + objetivo.getPokemon().getNombre() + ".");
        } catch (IllegalArgumentException | IllegalStateException e) {
            System.out.println("[Error] " + e.getMessage());
        }
    }

    /**
     * Opcion 14 (RF15): evoluciona un Pokemon en juego con una carta de la mano.
     *
     * @param sc lector de entrada
     */
    private static void evolucionarPokemon(Scanner sc) {
        if (sinPartida()) {
            return;
        }
        Jugador jugador = juego.getTurno();
        CartaEnJuego objetivo = seleccionarPokemonEnJuego(jugador, sc);
        if (objetivo == null) {
            return;
        }
        Carta carta = seleccionarCartaMano(jugador, sc);
        if (carta == null) {
            return;
        }
        if (!(carta instanceof CartaPokemon)) {
            System.out.println("[Error] Esa carta no es un Pokemon.");
            return;
        }
        try {
            juego.evolucionarPokemon(objetivo, (CartaPokemon) carta);
            System.out.println("[OK] El Pokemon evoluciono a "
                    + objetivo.getPokemon().getNombre() + ".");
        } catch (IllegalArgumentException | IllegalStateException e) {
            System.out.println("[Error] " + e.getMessage());
        }
    }

    /**
     * Opcion 17 (RF18): usa un ataque del Pokemon activo, o pasa el turno.
     *
     * @param sc lector de entrada
     */
    private static void usarAtaquePokemon(Scanner sc) {
        if (sinPartida()) {
            return;
        }
        CartaEnJuego activo = juego.getTurno().getActivo();
        List<Ataque> ataquesActivo = null;
        if (activo == null) {
            System.out.println("(No tienes Pokemon activo; solo puedes pasar el turno.)");
        } else {
            ataquesActivo = activo.getPokemon().getAtaques();
            System.out.println("Activo: " + activo.descripcion());
            if (ataquesActivo.isEmpty()) {
                System.out.println("  (este Pokemon no tiene ataques)");
            } else {
                for (int i = 0; i < ataquesActivo.size(); i++) {
                    System.out.println("  [" + i + "] " + ataquesActivo.get(i).descripcion());
                }
            }
        }
        System.out.print("Indice del ataque (-1 para pasar turno sin atacar): ");
        int idx = leerEntero(sc);

        String nombreAtaque = null;
        if (idx >= 0) {
            if (activo == null || idx >= ataquesActivo.size()) {
                System.out.println("Indice invalido.");
                return;
            }
            nombreAtaque = ataquesActivo.get(idx).getNombre();
        }
        try {
            String resultado = juego.usarAtaquePokemon(nombreAtaque, new ArrayList<>());
            System.out.println("[OK] " + resultado);
        } catch (IllegalArgumentException | IllegalStateException e) {
            System.out.println("[Error] " + e.getMessage());
        }
    }

    /**
     * Opcion 15 (RF16): usa una carta de entrenador de la mano.
     *
     * @param sc lector de entrada
     */
    private static void usarCartaEntrenador(Scanner sc) {
        if (sinPartida()) {
            return;
        }
        Jugador jugador = juego.getTurno();
        Carta carta = seleccionarCartaMano(jugador, sc);
        if (carta == null) {
            return;
        }
        if (!(carta instanceof CartaEntrenador)) {
            System.out.println("[Error] Esa carta no es de entrenador.");
            return;
        }
        try {
            juego.usarCartaEntrenador((CartaEntrenador) carta,
                    new ArrayList<>());
            System.out.println("[OK] Se uso la carta de entrenador " + carta.getNombre() + ".");
        } catch (IllegalArgumentException | IllegalStateException e) {
            System.out.println("[Error] " + e.getMessage());
        }
    }

    /**
     * Opcion 16 (RF17): usa la habilidad de un Pokemon en juego.
     *
     * @param sc lector de entrada
     */
    private static void usarHabilidadPokemon(Scanner sc) {
        if (sinPartida()) {
            return;
        }
        Jugador jugador = juego.getTurno();
        CartaEnJuego objetivo = seleccionarPokemonEnJuego(jugador, sc);
        if (objetivo == null) {
            return;
        }
        try {
            juego.usarHabilidadPokemon(objetivo, new ArrayList<>());
            System.out.println("[OK] Se uso la habilidad de "
                    + objetivo.getPokemon().getNombre() + ".");
        } catch (IllegalArgumentException | IllegalStateException e) {
            System.out.println("[Error] " + e.getMessage());
        }
    }

    /**
     * Ofrece un catalogo de efectos y construye el elegido (para ataques y
     * cartas de entrenador).
     *
     * @param sc lector de entrada
     * @return el efecto construido
     */
    private static Efecto seleccionarEfecto(Scanner sc) {
        System.out.println("Efecto asociado:");
        System.out.println("  1. Sin efecto");
        System.out.println("  2. Robar N cartas");
        System.out.println("  3. Curar N de dano al Pokemon activo");
        System.out.println("  4. Aplicar estado al Pokemon activo rival");
        System.out.println("  5. Dano por monedas (N monedas x dano por cara)");
        System.out.print("Opcion de efecto: ");
        String op = sc.nextLine().trim();
        switch (op) {
            case "2":
                System.out.print("  Cuantas cartas robar? ");
                return new EfectoRobarCartas(leerEntero(sc));
            case "3":
                System.out.print("  Cuanto dano curar? ");
                return new EfectoCurar(leerEntero(sc));
            case "4":
                return new EfectoAplicarEstado(seleccionarEstado(sc));
            case "5":
                System.out.print("  Cuantas monedas? ");
                int monedas = leerEntero(sc);
                System.out.print("  Dano por cara? ");
                int danoPorCara = leerEntero(sc);
                return new EfectoDanoMoneda(monedas, danoPorCara);
            default:
                return new EfectoSinEfecto();
        }
    }

    /**
     * Pide un estado especial al usuario.
     *
     * @param sc lector de entrada
     * @return el estado elegido
     */
    private static EstadoPokemon seleccionarEstado(Scanner sc) {
        System.out.println("  Estado: 1.Dormido 2.Paralizado 3.Confundido 4.Envenenado");
        System.out.print("  Opcion de estado: ");
        String op = sc.nextLine().trim();
        switch (op) {
            case "1":
                return EstadoPokemon.DORMIDO;
            case "2":
                return EstadoPokemon.PARALIZADO;
            case "3":
                return EstadoPokemon.CONFUNDIDO;
            default:
                return EstadoPokemon.ENVENENADO;
        }
    }

    /**
     * Muestra los Pokemon en juego de un jugador y pide elegir uno.
     *
     * @param jugador jugador dueño de los Pokemon
     * @param sc      lector de entrada
     * @return el Pokemon elegido, o null si no hay o el indice es invalido
     */
    private static CartaEnJuego seleccionarPokemonEnJuego(
            Jugador jugador, Scanner sc) {
        List<CartaEnJuego> enJuego = jugador.getPokemonEnJuego();
        if (enJuego.isEmpty()) {
            System.out.println("[Sistema] No hay Pokemon en juego (use las opciones 10/11).");
            return null;
        }
        System.out.println("Pokemon en juego de " + jugador.getNombre() + ":");
        for (int i = 0; i < enJuego.size(); i++) {
            System.out.println("  [" + i + "] " + enJuego.get(i).descripcion());
        }
        System.out.print("Indice del Pokemon: ");
        int idx = leerEntero(sc);
        if (idx < 0 || idx >= enJuego.size()) {
            System.out.println("Indice invalido.");
            return null;
        }
        return enJuego.get(idx);
    }

    /**
     * Muestra la mano de un jugador y pide elegir una carta.
     *
     * @param jugador jugador dueño de la mano
     * @param sc      lector de entrada
     * @return la carta elegida, o null si la mano esta vacia o el indice es invalido
     */
    private static Carta seleccionarCartaMano(
            Jugador jugador, Scanner sc) {
        List<Carta> mano = jugador.getMano();
        if (mano.isEmpty()) {
            System.out.println("[Sistema] La mano esta vacia.");
            return null;
        }
        System.out.println("Mano de " + jugador.getNombre() + ":");
        for (int i = 0; i < mano.size(); i++) {
            System.out.println("  [" + i + "] " + mano.get(i).descripcion());
        }
        System.out.print("Indice de la carta: ");
        int idx = leerEntero(sc);
        if (idx < 0 || idx >= mano.size()) {
            System.out.println("Indice invalido.");
            return null;
        }
        return mano.get(idx);
    }

    /**
     * Opcion 12 (RF13): roba una carta del mazo del jugador actual.
     */
    private static void robarCarta() {
        if (sinPartida()) {
            return;
        }
        try {
            String nombreJugador = juego.getTurno().getNombre();
            Carta carta = juego.robarCarta();
            if (carta == null) {
                System.out.println("[Sistema] El mazo esta vacio. Gana "
                        + juego.getGanador().getNombre() + ".");
            } else {
                System.out.println("[OK] " + nombreJugador + " robo: " + carta.descripcion());
            }
        } catch (IllegalStateException e) {
            System.out.println("[Error] " + e.getMessage());
        }
    }

    /**
     * Muestra las cartas creadas con su indice.
     */
    private static void mostrarCartas() {
        for (int i = 0; i < cartas.size(); i++) {
            System.out.println("  [" + i + "] " + cartas.get(i).descripcion());
        }
    }

    /**
     * Muestra los mazos creados con su indice.
     */
    private static void mostrarMazos() {
        for (int i = 0; i < mazos.size(); i++) {
            System.out.println("  [" + i + "] " + mazos.get(i).descripcion());
        }
    }

    /**
     * Lee un numero largo (long) desde consola, reintentando si no es valido.
     *
     * @param sc lector de entrada
     * @return el numero ingresado
     */
    private static long leerLong(Scanner sc) {
        while (true) {
            String linea = sc.nextLine().trim();
            try {
                return Long.parseLong(linea);
            } catch (NumberFormatException e) {
                System.out.print("Numero invalido, intente de nuevo: ");
            }
        }
    }
}
