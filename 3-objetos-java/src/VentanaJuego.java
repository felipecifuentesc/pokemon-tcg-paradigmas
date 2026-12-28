import java.awt.BorderLayout;
import java.awt.Color;
import java.awt.Component;
import java.awt.Dimension;
import java.awt.FlowLayout;
import java.awt.Font;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import javax.swing.BorderFactory;
import javax.swing.Box;
import javax.swing.BoxLayout;
import javax.swing.JButton;
import javax.swing.JFrame;
import javax.swing.JLabel;
import javax.swing.JOptionPane;
import javax.swing.JPanel;
import javax.swing.JScrollPane;
import javax.swing.JTextArea;
import javax.swing.SwingUtilities;
import javax.swing.UIManager;

/**
 * Interfaz grafica para jugar la partida de demostracion entre dos personas en
 * el mismo computador. Reutiliza la logica de Juego: aqui no hay reglas, solo
 * se muestran las opciones y se informa el resultado.
 */
public class VentanaJuego extends JFrame {

    private static final Color MESA = new Color(0x1F4B43);
    private static final Color MESA_CLARA = new Color(0x28594F);
    private static final Color PANEL = new Color(0xF3F1EA);
    private static final Color TINTA = new Color(0x22282F);
    private static final int ANCHO_PANEL = 290;

    private Juego juego;
    /** Carta de la mano o Pokemon en juego elegido; null si no hay. */
    private Object elegido;
    /** Posicion de la carta elegida en la mano; -1 si no es de la mano. */
    private int posicion = -1;
    /** true si la mano del jugador actual esta a la vista. */
    private boolean manoVisible;

    private final JPanel mesa = columna(MESA);
    private final JPanel acciones = columna(PANEL);
    private final JTextArea historial = new JTextArea();
    /** Zona de la mano; se conserva para mantener su desplazamiento. */
    private JScrollPane zonaMano;

    /**
     * @param semilla semilla de la partida; la misma semilla repite la partida
     */
    public VentanaJuego(long semilla) {
        super("Pokémon TCG");
        setDefaultCloseOperation(EXIT_ON_CLOSE);

        mesa.setBorder(BorderFactory.createEmptyBorder(10, 14, 10, 14));
        acciones.setBorder(BorderFactory.createEmptyBorder(16, 16, 16, 16));

        historial.setEditable(false);
        historial.setLineWrap(true);
        historial.setWrapStyleWord(true);
        historial.setFont(new Font(Font.SANS_SERIF, Font.PLAIN, 12));
        historial.setForeground(TINTA);
        historial.setBackground(Color.WHITE);
        historial.setBorder(BorderFactory.createEmptyBorder(8, 10, 8, 10));
        JScrollPane zonaHistorial = new JScrollPane(historial);
        zonaHistorial.setPreferredSize(new Dimension(ANCHO_PANEL, 210));
        zonaHistorial.setBorder(BorderFactory.createTitledBorder("Historial (lo último arriba)"));
        zonaHistorial.setBackground(PANEL);

        JScrollPane zonaAcciones = new JScrollPane(acciones);
        zonaAcciones.setBorder(null);
        zonaAcciones.setHorizontalScrollBarPolicy(JScrollPane.HORIZONTAL_SCROLLBAR_NEVER);
        zonaAcciones.getViewport().setBackground(PANEL);

        JPanel lateral = new JPanel(new BorderLayout());
        lateral.setBackground(PANEL);
        lateral.setPreferredSize(new Dimension(ANCHO_PANEL, 0));
        lateral.add(zonaAcciones, BorderLayout.CENTER);
        lateral.add(zonaHistorial, BorderLayout.SOUTH);

        add(mesa, BorderLayout.CENTER);
        add(lateral, BorderLayout.EAST);

        nuevaPartida(semilla);
        setSize(1180, 760);
        setMinimumSize(new Dimension(1040, 740));
        setLocationRelativeTo(null);
    }

    /**
     * Inicia una partida nueva con los mazos de demostracion.
     *
     * @param semilla semilla de la partida
     */
    private void nuevaPartida(long semilla) {
        List<Mazo> mazos = new ArrayList<>();
        Demo.cargarEn(new ArrayList<>(), new ArrayList<>(), mazos);
        juego = Juego.iniciar(mazos.get(0), mazos.get(1), semilla);
        historial.setText("");
        limpiarSeleccion();
        manoVisible = false;
        anotar("Partida nueva con la semilla " + semilla + ". Comienza " + juego.getTurno().getNombre() + ".");
        refrescar();
    }

    /** Vuelve a construir la mesa y el panel de acciones desde el estado del juego. */
    private void refrescar() {
        Jugador actual = juego.getTurno();
        Jugador rival = juego.getRival();
        int desplazamiento = (zonaMano == null || !manoVisible) ? 0 : zonaMano.getHorizontalScrollBar().getValue();

        mesa.removeAll();
        mesa.add(resumen(rival, false));
        mesa.add(filaBanca(rival, false));
        mesa.add(filaActivos(actual, rival));
        mesa.add(filaBanca(actual, true));
        mesa.add(resumen(actual, true));
        zonaMano = mano(actual);
        mesa.add(zonaMano);

        acciones.removeAll();
        mostrarAcciones(actual);

        validate();
        zonaMano.getHorizontalScrollBar().setValue(desplazamiento);
        repaint();
    }

    // ---------------------------------------------------------------- Mesa

    private JPanel resumen(Jugador j, boolean esTurno) {
        JPanel p = fila(FlowLayout.CENTER);
        JLabel nombre = etiqueta(j.getNombre() + (esTurno ? "  ·  su turno" : ""), Font.BOLD, 15, Color.WHITE);
        JLabel datos = etiqueta("Premios " + j.premiosRestantes() + "     Mazo " + j.cartasEnMazo()
                + "     Descarte " + j.cartasEnDescarte() + "     Mano " + j.getMano().size(),
                Font.PLAIN, 13, new Color(0xD5E3DE));
        p.add(nombre);
        p.add(Box.createHorizontalStrut(18));
        p.add(datos);
        return p;
    }

    private JPanel filaBanca(Jugador j, boolean propia) {
        JPanel p = fila(FlowLayout.CENTER);
        for (int i = 0; i < 5; i++) {
            if (i < j.getBanca().size()) {
                p.add(vistaEnJuego(j.getBanca().get(i), propia));
            } else {
                p.add(VistaCarta.vacia("Banca"));
            }
        }
        return p;
    }

    private JPanel filaActivos(Jugador actual, Jugador rival) {
        JPanel p = fila(FlowLayout.CENTER);
        p.setOpaque(true);
        p.setBackground(MESA_CLARA);
        p.add(etiqueta("Tu activo", Font.PLAIN, 13, new Color(0xD5E3DE)));
        p.add(actual.getActivo() == null ? VistaCarta.vacia("Sin activo") : vistaEnJuego(actual.getActivo(), true));
        p.add(etiqueta("  contra  ", Font.BOLD, 14, Color.WHITE));
        p.add(rival.getActivo() == null ? VistaCarta.vacia("Sin activo") : vistaEnJuego(rival.getActivo(), false));
        p.add(etiqueta("Activo rival", Font.PLAIN, 13, new Color(0xD5E3DE)));
        return p;
    }

    private VistaCarta vistaEnJuego(CartaEnJuego c, boolean propia) {
        VistaCarta v = VistaCarta.enJuego(c);
        if (propia && juego.getGanador() == null) {
            v.alPresionar(c == elegido, () -> elegir(c, -1));
        }
        return v;
    }

    private JScrollPane mano(Jugador j) {
        JPanel p = fila(FlowLayout.LEFT);
        for (int i = 0; i < j.getMano().size(); i++) {
            Carta c = j.getMano().get(i);
            int indice = i;
            if (manoVisible) {
                p.add(VistaCarta.deMano(c).alPresionar(i == posicion, () -> elegir(c, indice)));
            } else {
                p.add(VistaCarta.reverso());
            }
        }
        JScrollPane s = new JScrollPane(p, JScrollPane.VERTICAL_SCROLLBAR_NEVER,
                JScrollPane.HORIZONTAL_SCROLLBAR_AS_NEEDED);
        s.setBorder(null);
        s.setOpaque(false);
        s.getViewport().setOpaque(false);
        s.getHorizontalScrollBar().setUnitIncrement(30);
        s.setPreferredSize(new Dimension(100, VistaCarta.ALTO + 30));
        s.setMinimumSize(new Dimension(100, VistaCarta.ALTO + 30));
        return s;
    }

    private void elegir(Object objeto, int indice) {
        elegido = objeto;
        posicion = indice;
        refrescar();
    }

    private void limpiarSeleccion() {
        elegido = null;
        posicion = -1;
    }

    // ------------------------------------------------------------ Acciones

    private void mostrarAcciones(Jugador actual) {
        if (juego.getGanador() != null) {
            titulo("Ganó " + juego.getGanador().getNombre());
            boton("Jugar otra partida", true, this::pedirSemilla);
            return;
        }
        if (!manoVisible) {
            titulo("Turno de " + actual.getNombre());
            texto("Pásale el computador a " + actual.getNombre() + " antes de mostrar sus cartas.");
            boton("Mostrar mis cartas", true, () -> {
                manoVisible = true;
                refrescar();
            });
            return;
        }

        if (elegido == null) {
            titulo("¿Qué quieres hacer?");
            texto(actual.tienePokemonEnJuego()
                    ? "Elige una carta de tu mano o uno de tus Pokémon para ver sus acciones."
                    : "Elige un Pokémon básico de tu mano y juégalo a la banca.");
        } else if (elegido instanceof CartaEnJuego) {
            accionesPokemon(actual, (CartaEnJuego) elegido);
        } else {
            accionesMano(actual, (Carta) elegido);
        }

        acciones.add(Box.createVerticalStrut(18));
        titulo("Turno");
        boton("Robar una carta", !actual.haRealizadoAccion(), () -> ejecutar(() -> {
            Carta robada = juego.robarCarta();
            return robada == null
                    ? actual.getNombre() + " no tiene cartas para robar."
                    : actual.getNombre() + " robó una carta.";
        }));
        boton("Terminar el turno", true, () -> ejecutar(() -> {
            juego.usarAtaquePokemon(null, Collections.emptyList());
            return actual.getNombre() + " terminó su turno.";
        }));
        boton("Partida nueva", true, this::pedirSemilla);
    }

    private void accionesMano(Jugador actual, Carta carta) {
        titulo(carta.getNombre());
        if (carta instanceof CartaEnergia) {
            if (actual.haUnidoEnergia()) {
                texto("Ya uniste una energía en este turno.");
                return;
            }
            texto("Elige a qué Pokémon unirla.");
            for (CartaEnJuego p : actual.getPokemonEnJuego()) {
                boton("Unir a " + nombreEnMesa(actual, p), true, () -> ejecutar(() -> {
                    juego.usarCartaEnergia((CartaEnergia) carta, p);
                    return actual.getNombre() + " unió " + carta.getNombre() + " a "
                            + p.getPokemon().getNombre() + ".";
                }));
            }
        } else if (carta instanceof CartaEntrenador) {
            CartaEntrenador entrenador = (CartaEntrenador) carta;
            texto(entrenador.getTexto());
            boton("Usar", !entrenador.esPartidario() || !actual.haUsadoPartidario(), () -> ejecutar(() -> {
                juego.usarCartaEntrenador(entrenador, Collections.emptyList());
                return actual.getNombre() + " usó " + carta.getNombre() + ".";
            }));
        } else {
            CartaPokemon pokemon = (CartaPokemon) carta;
            detalleAtaques(pokemon);
            if (pokemon.esBasico()) {
                boton("Jugar a la banca", true, () -> ejecutar(() -> {
                    juego.jugarABanca(carta);
                    return actual.getNombre() + " jugó a " + carta.getNombre() + ".";
                }));
                return;
            }
            boolean hayBase = false;
            for (CartaEnJuego p : actual.getPokemonEnJuego()) {
                if (p.getPokemon().getNombre().equals(pokemon.getEvolucionaDe())) {
                    hayBase = true;
                    boton("Evolucionar a " + nombreEnMesa(actual, p), p.getTurnosEnJuego() > 0,
                            () -> ejecutar(() -> {
                                juego.evolucionarPokemon(p, pokemon);
                                return pokemon.getEvolucionaDe() + " evolucionó a " + carta.getNombre() + ".";
                            }));
                }
            }
            if (!hayBase) {
                texto("Necesitas a " + pokemon.getEvolucionaDe() + " en juego para usarla.");
            }
        }
    }

    private void accionesPokemon(Jugador actual, CartaEnJuego p) {
        CartaPokemon carta = p.getPokemon();
        titulo(carta.getNombre());
        texto("Debilidad: " + (carta.getDebilidad() == null ? "ninguna" : carta.getDebilidad())
                + ".  Resistencia: " + (carta.getResistencia() == null ? "ninguna" : carta.getResistencia()) + ".");

        if (p == actual.getActivo()) {
            boolean puede = p.getEstado() != EstadoPokemon.DORMIDO && p.getEstado() != EstadoPokemon.PARALIZADO;
            for (Ataque a : carta.getAtaques()) {
                boton(a.getNombre() + " · " + a.getDano() + " de daño",
                        puede && a.puedeSerPagadoPor(p.getEnergias()),
                        () -> ejecutar(() -> juego.usarAtaquePokemon(a.getNombre(), Collections.emptyList())));
                texto("Cuesta " + costo(a) + ". " + a.getDescripcion());
            }
        } else {
            detalleAtaques(carta);
            CartaEnJuego activo = actual.getActivo();
            int retirada = activo == null ? 0 : activo.getPokemon().getCostoRetirada();
            boton("Poner como activo", true, () -> ejecutar(() -> {
                juego.cambiarPokemonActivo(p);
                return carta.getNombre() + " es ahora el activo de " + actual.getNombre() + ".";
            }));
            if (retirada > 0) {
                texto("Retirar a " + activo.getPokemon().getNombre() + " cuesta " + retirada
                        + (retirada == 1 ? " energía." : " energías."));
            }
        }

        Ataque habilidad = carta.getHabilidad();
        if (habilidad != null) {
            boton("Habilidad: " + habilidad.getNombre(), true, () -> ejecutar(() -> {
                juego.usarHabilidadPokemon(p, Collections.emptyList());
                return carta.getNombre() + " usó " + habilidad.getNombre() + ".";
            }));
            texto(habilidad.getDescripcion());
        }
    }

    private void detalleAtaques(CartaPokemon carta) {
        for (Ataque a : carta.getAtaques()) {
            texto(a.getNombre() + ": " + a.getDano() + " de daño, cuesta " + costo(a) + ".");
        }
    }

    /** Accion sobre la partida que devuelve el texto para el historial. */
    private interface Accion {
        String aplicar();
    }

    /**
     * Ejecuta una accion sobre el juego, anota el resultado y actualiza la
     * ventana. Si la accion no es valida, muestra el motivo.
     *
     * @param accion accion a ejecutar
     */
    private void ejecutar(Accion accion) {
        Jugador antes = juego.getTurno();
        try {
            anotar(accion.aplicar());
        } catch (IllegalArgumentException | IllegalStateException e) {
            anotar("No se puede: " + e.getMessage());
        }
        limpiarSeleccion();
        if (juego.getTurno() != antes) {
            manoVisible = false;
        }
        refrescar();
    }

    private void pedirSemilla() {
        String valor = JOptionPane.showInputDialog(this,
                "Número para barajar (el mismo número repite la partida):", "11111");
        if (valor == null) {
            return;
        }
        try {
            long semilla = Long.parseLong(valor.trim());
            if (semilla < 0) {
                throw new NumberFormatException();
            }
            nuevaPartida(semilla);
        } catch (NumberFormatException e) {
            JOptionPane.showMessageDialog(this, "Escribe un número entero, sin signo.");
        }
    }

    // ---------------------------------------------------------- Utilidades

    private static String costo(Ataque a) {
        return a.getCosto().entrySet().stream()
                .map((Map.Entry<String, Integer> e) -> e.getValue() + " " + e.getKey())
                .collect(Collectors.joining(" + "));
    }

    private static String nombreEnMesa(Jugador j, CartaEnJuego p) {
        String lugar = p == j.getActivo() ? "activo" : "banca " + (j.getBanca().indexOf(p) + 1);
        return p.getPokemon().getNombre() + " (" + lugar + ")";
    }

    private void anotar(String mensaje) {
        historial.insert(mensaje + (historial.getText().isEmpty() ? "" : "\n"), 0);
        historial.setCaretPosition(0);
    }

    private void titulo(String t) {
        JLabel l = etiqueta(t, Font.BOLD, 17, TINTA);
        l.setAlignmentX(Component.LEFT_ALIGNMENT);
        acciones.add(l);
        acciones.add(Box.createVerticalStrut(8));
    }

    private void texto(String t) {
        JTextArea a = new JTextArea(t.trim());
        a.setLineWrap(true);
        a.setWrapStyleWord(true);
        a.setEditable(false);
        a.setFocusable(false);
        a.setOpaque(false);
        a.setFont(new Font(Font.SANS_SERIF, Font.PLAIN, 13));
        a.setForeground(new Color(0x4C5560));
        a.setAlignmentX(Component.LEFT_ALIGNMENT);
        a.setSize(ANCHO_PANEL - 50, Short.MAX_VALUE);
        a.setMaximumSize(new Dimension(ANCHO_PANEL - 50, a.getPreferredSize().height));
        acciones.add(a);
        acciones.add(Box.createVerticalStrut(8));
    }

    private void boton(String t, boolean activo, Runnable accion) {
        JButton b = new JButton(t);
        b.setEnabled(activo);
        b.setFont(new Font(Font.SANS_SERIF, Font.PLAIN, 13));
        b.setAlignmentX(Component.LEFT_ALIGNMENT);
        b.setMaximumSize(new Dimension(ANCHO_PANEL - 40, 34));
        b.setPreferredSize(new Dimension(ANCHO_PANEL - 40, 34));
        b.addActionListener(e -> accion.run());
        acciones.add(b);
        acciones.add(Box.createVerticalStrut(6));
    }

    private static JLabel etiqueta(String t, int estilo, int tamano, Color color) {
        JLabel l = new JLabel(t);
        l.setFont(new Font(Font.SANS_SERIF, estilo, tamano));
        l.setForeground(color);
        // Margen para que el texto no se corte en pantallas con escala.
        l.setBorder(BorderFactory.createEmptyBorder(0, 0, 0, 10));
        return l;
    }

    private static JPanel fila(int alineacion) {
        JPanel p = new JPanel(new FlowLayout(alineacion, 6, 3));
        p.setOpaque(false);
        return p;
    }

    private static JPanel columna(Color fondo) {
        JPanel p = new JPanel();
        p.setLayout(new BoxLayout(p, BoxLayout.Y_AXIS));
        p.setBackground(fondo);
        return p;
    }

    /**
     * Abre la ventana.
     *
     * @param args opcional: semilla de la primera partida
     */
    public static void main(String[] args) {
        long semilla;
        try {
            semilla = args.length > 0 ? Long.parseLong(args[0]) : System.currentTimeMillis() % 100000;
        } catch (NumberFormatException e) {
            System.out.println("La semilla debe ser un numero entero.");
            return;
        }
        SwingUtilities.invokeLater(() -> {
            try {
                UIManager.setLookAndFeel(UIManager.getSystemLookAndFeelClassName());
            } catch (ReflectiveOperationException | javax.swing.UnsupportedLookAndFeelException e) {
                // Si no esta disponible, Swing usa su apariencia por defecto.
            }
            new VentanaJuego(semilla).setVisible(true);
        });
    }
}
