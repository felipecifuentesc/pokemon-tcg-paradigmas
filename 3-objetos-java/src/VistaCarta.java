import java.awt.BasicStroke;
import java.awt.Color;
import java.awt.Cursor;
import java.awt.Dimension;
import java.awt.Font;
import java.awt.FontMetrics;
import java.awt.Graphics;
import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.Shape;
import java.awt.event.MouseAdapter;
import java.awt.event.MouseEvent;
import java.awt.geom.RoundRectangle2D;
import java.util.List;
import javax.swing.JComponent;

/**
 * Dibuja una carta: de la mano, en juego, boca abajo o un espacio vacio. Solo
 * se encarga de mostrarla; las reglas estan en Juego y Jugador.
 */
public class VistaCarta extends JComponent {

    /** Ancho de una carta, en pixeles. */
    public static final int ANCHO = 108;
    /** Alto de una carta, en pixeles. */
    public static final int ALTO = 142;

    private static final Color PAPEL = new Color(0xFBF9F3);
    private static final Color TINTA = new Color(0x22282F);
    private static final Color SUAVE = new Color(0x67707B);
    private static final Color SELECCION = new Color(0xF2B705);

    /** Carta a dibujar; null si es un espacio vacio o esta boca abajo. */
    private final Carta carta;
    /** Pokemon en juego; null si la carta esta en la mano. */
    private final CartaEnJuego enJuego;
    /** true si se muestra el reverso. */
    private final boolean reverso;
    /** Texto del espacio vacio. */
    private final String textoVacio;
    /** true si la carta esta elegida. */
    private boolean seleccionada;

    private VistaCarta(Carta carta, CartaEnJuego enJuego, boolean reverso, String textoVacio) {
        this.carta = carta;
        this.enJuego = enJuego;
        this.reverso = reverso;
        this.textoVacio = textoVacio;
        Dimension d = new Dimension(ANCHO, ALTO);
        setPreferredSize(d);
        setMinimumSize(d);
        setMaximumSize(d);
    }

    /**
     * @param carta carta de la mano
     * @return vista de la carta boca arriba
     */
    public static VistaCarta deMano(Carta carta) {
        return new VistaCarta(carta, null, false, null);
    }

    /**
     * @param pokemon Pokemon en juego
     * @return vista con sus PS restantes, energias y estado
     */
    public static VistaCarta enJuego(CartaEnJuego pokemon) {
        return new VistaCarta(pokemon.getPokemon(), pokemon, false, null);
    }

    /** @return vista de una carta boca abajo */
    public static VistaCarta reverso() {
        return new VistaCarta(null, null, true, null);
    }

    /**
     * @param texto texto que identifica el espacio
     * @return vista de un espacio vacio
     */
    public static VistaCarta vacia(String texto) {
        return new VistaCarta(null, null, false, texto);
    }

    /**
     * Define que hacer al presionar la carta y si se dibuja como elegida.
     *
     * @param elegida true si es la carta elegida
     * @param accion  accion al presionarla
     * @return esta misma vista
     */
    public VistaCarta alPresionar(boolean elegida, Runnable accion) {
        seleccionada = elegida;
        setCursor(Cursor.getPredefinedCursor(Cursor.HAND_CURSOR));
        addMouseListener(new MouseAdapter() {
            @Override
            public void mousePressed(MouseEvent e) {
                accion.run();
            }
        });
        return this;
    }

    /**
     * @param tipo tipo de energia o de Pokemon
     * @return color con que se representa
     */
    public static Color colorDeTipo(String tipo) {
        switch (tipo) {
            case "Rayo": return new Color(0xE0A400);
            case "Lucha": return new Color(0xB4532A);
            case "Fuego": return new Color(0xD8432F);
            case "Agua": return new Color(0x2F7FC1);
            case "Planta": return new Color(0x3E8E4A);
            case "Psiquico": return new Color(0x8A4FA3);
            case "Metal": return new Color(0x6F7F8C);
            default: return new Color(0x8C8577);
        }
    }

    @Override
    protected void paintComponent(Graphics g) {
        Graphics2D g2 = (Graphics2D) g.create();
        g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        g2.setRenderingHint(RenderingHints.KEY_TEXT_ANTIALIASING, RenderingHints.VALUE_TEXT_ANTIALIAS_ON);
        if (reverso) {
            dibujarReverso(g2);
        } else if (carta == null) {
            dibujarVacia(g2);
        } else {
            dibujarCarta(g2);
        }
        g2.dispose();
    }

    private void dibujarVacia(Graphics2D g2) {
        g2.setColor(new Color(255, 255, 255, 22));
        g2.fillRoundRect(3, 3, ANCHO - 7, ALTO - 7, 14, 14);
        g2.setColor(new Color(255, 255, 255, 75));
        g2.setStroke(new BasicStroke(1.2f, BasicStroke.CAP_ROUND, BasicStroke.JOIN_ROUND, 1,
                new float[] {5, 5}, 0));
        g2.drawRoundRect(3, 3, ANCHO - 7, ALTO - 7, 14, 14);
        g2.setColor(new Color(255, 255, 255, 150));
        centrado(g2, textoVacio, ALTO / 2 + 4, fuente(Font.PLAIN, 12));
    }

    private void dibujarReverso(Graphics2D g2) {
        g2.setColor(new Color(0x2C4A6E));
        g2.fillRoundRect(3, 3, ANCHO - 7, ALTO - 7, 14, 14);
        g2.setColor(new Color(0x5F83AD));
        g2.setStroke(new BasicStroke(2));
        g2.drawRoundRect(9, 9, ANCHO - 19, ALTO - 19, 10, 10);
        g2.drawOval(ANCHO / 2 - 20, ALTO / 2 - 20, 40, 40);
        g2.fillOval(ANCHO / 2 - 7, ALTO / 2 - 7, 14, 14);
    }

    private void dibujarCarta(Graphics2D g2) {
        Color color = colorDeCarta();
        g2.setColor(PAPEL);
        g2.fillRoundRect(3, 3, ANCHO - 7, ALTO - 7, 14, 14);
        Shape recorte = g2.getClip();
        g2.clip(new RoundRectangle2D.Float(3, 3, ANCHO - 7, ALTO - 7, 14, 14));
        g2.setColor(color);
        g2.fillRect(3, 3, ANCHO - 7, 29);
        g2.setClip(recorte);
        g2.setColor(Color.WHITE);
        centrado(g2, carta.getNombre(), 23, fuente(Font.BOLD, 13));

        if (carta instanceof CartaPokemon) {
            dibujarPokemon(g2, (CartaPokemon) carta, color);
        } else if (carta instanceof CartaEnergia) {
            g2.setColor(color);
            g2.fillOval(ANCHO / 2 - 24, 52, 48, 48);
            g2.setColor(Color.WHITE);
            centrado(g2, carta.getNombre().substring(0, 1), 85, fuente(Font.BOLD, 26));
            g2.setColor(SUAVE);
            centrado(g2, "Energía", 124, fuente(Font.PLAIN, 12));
        } else {
            CartaEntrenador e = (CartaEntrenador) carta;
            g2.setColor(TINTA);
            parrafo(g2, e.getTexto(), 58);
            g2.setColor(SUAVE);
            centrado(g2, e.esPartidario() ? "Partidario" : "Objeto", 124, fuente(Font.PLAIN, 12));
        }

        g2.setStroke(new BasicStroke(seleccionada ? 4 : 1.2f));
        g2.setColor(seleccionada ? SELECCION : color.darker());
        g2.drawRoundRect(3, 3, ANCHO - 7, ALTO - 7, 14, 14);
    }

    private void dibujarPokemon(Graphics2D g2, CartaPokemon p, Color color) {
        int restantes = enJuego == null ? p.getPs() : enJuego.getPsRestantes();
        g2.setColor(TINTA);
        centrado(g2, enJuego == null ? "PS " + p.getPs() : "PS " + restantes + " / " + p.getPs(),
                54, fuente(Font.BOLD, 14));

        if (enJuego == null) {
            g2.setColor(SUAVE);
            centrado(g2, p.esBasico() ? "Básico" : "Evoluciona de", 80, fuente(Font.PLAIN, 12));
            if (!p.esBasico()) {
                centrado(g2, p.getEvolucionaDe(), 96, fuente(Font.PLAIN, 12));
            }
            centrado(g2, p.getTipo(), 124, fuente(Font.PLAIN, 12));
            return;
        }

        int ancho = ANCHO - 28;
        double parte = restantes / (double) p.getPs();
        g2.setColor(new Color(0xDDD8CC));
        g2.fillRoundRect(14, 62, ancho, 8, 8, 8);
        g2.setColor(parte > 0.5 ? new Color(0x3E9B57) : parte > 0.25 ? new Color(0xD99A1C) : new Color(0xC9403A));
        g2.fillRoundRect(14, 62, (int) Math.round(ancho * parte), 8, 8, 8);

        List<CartaEnergia> energias = enJuego.getEnergias();
        if (energias.isEmpty()) {
            g2.setColor(SUAVE);
            centrado(g2, "Sin energías", 95, fuente(Font.PLAIN, 11));
        } else {
            int visibles = Math.min(energias.size(), 5);
            int x = (ANCHO - visibles * 17 + 1) / 2;
            for (int i = 0; i < visibles; i++) {
                String tipo = energias.get(i).getNombre();
                g2.setColor(colorDeTipo(tipo));
                g2.fillOval(x + i * 17, 83, 16, 16);
                g2.setColor(Color.WHITE);
                g2.setFont(fuente(Font.BOLD, 10));
                String letra = (i == 4 && energias.size() > 5) ? "+" : tipo.substring(0, 1);
                int w = g2.getFontMetrics().stringWidth(letra);
                g2.drawString(letra, x + i * 17 + 8 - w / 2, 95);
            }
        }

        if (enJuego.getEstado() == EstadoPokemon.NORMAL) {
            g2.setColor(SUAVE);
            centrado(g2, p.getTipo(), 124, fuente(Font.PLAIN, 12));
        } else {
            g2.setColor(new Color(0x8A2F6B));
            g2.fillRoundRect(12, 109, ANCHO - 25, 21, 10, 10);
            g2.setColor(Color.WHITE);
            String estado = enJuego.getEstado().name();
            centrado(g2, estado.charAt(0) + estado.substring(1).toLowerCase(), 124, fuente(Font.BOLD, 11));
        }
    }

    private Color colorDeCarta() {
        if (carta instanceof CartaPokemon) {
            return colorDeTipo(((CartaPokemon) carta).getTipo());
        }
        if (carta instanceof CartaEnergia) {
            return colorDeTipo(carta.getNombre());
        }
        return new Color(0x3F6FA0);
    }

    private static Font fuente(int estilo, int tamano) {
        return new Font(Font.SANS_SERIF, estilo, tamano);
    }

    /** Dibuja un texto centrado, reduciendo la letra si no cabe. */
    private static void centrado(Graphics2D g2, String texto, int y, Font fuente) {
        Font f = fuente;
        FontMetrics m = g2.getFontMetrics(f);
        while (m.stringWidth(texto) > ANCHO - 16 && f.getSize() > 8) {
            f = f.deriveFont(f.getSize() - 1f);
            m = g2.getFontMetrics(f);
        }
        g2.setFont(f);
        g2.drawString(texto, (ANCHO - m.stringWidth(texto)) / 2, y);
    }

    /** Dibuja un texto en varias lineas centradas. */
    private static void parrafo(Graphics2D g2, String texto, int y) {
        Font f = fuente(Font.PLAIN, 12);
        FontMetrics m = g2.getFontMetrics(f);
        StringBuilder linea = new StringBuilder();
        int alto = y;
        for (String palabra : texto.split(" ")) {
            if (linea.length() > 0 && m.stringWidth(linea + " " + palabra) > ANCHO - 20) {
                centrado(g2, linea.toString(), alto, f);
                linea.setLength(0);
                alto += 16;
            }
            linea.append(linea.length() == 0 ? "" : " ").append(palabra);
        }
        centrado(g2, linea.toString(), alto, f);
    }
}
