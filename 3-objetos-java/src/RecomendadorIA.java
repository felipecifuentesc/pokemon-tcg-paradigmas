import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;

/**
 * Integracion con Google Gemini (RF-Opcional). Envia informacion de la partida
 * o del mazo y obtiene una lista de hasta 10 recomendaciones. Usa unicamente el
 * cliente HTTP del core de Java 11 (java.net.http), sin librerias externas. La
 * API KEY se lee de la variable de entorno GEMINI_API_KEY (no se guarda en el
 * codigo ni en el repositorio).
 */
public class RecomendadorIA {

    /** Modelo de Gemini a utilizar (configurable). */
    private static final String MODELO = "gemini-3.1-flash-lite";
    /** Endpoint REST de generacion de contenido. */
    private static final String URL =
            "https://generativelanguage.googleapis.com/v1beta/models/" + MODELO + ":generateContent";
    /** Maximo de recomendaciones a devolver. */
    private static final int MAX_RECOMENDACIONES = 10;

    /**
     * Consulta a Gemini y devuelve una lista de recomendaciones.
     *
     * @param contexto informacion (estado de la partida o mazo) a analizar
     * @return lista de hasta 10 recomendaciones
     */
    public static List<String> obtenerRecomendaciones(String contexto) {
        String apiKey = System.getenv("GEMINI_API_KEY");
        if (apiKey == null || apiKey.trim().isEmpty()) {
            throw new IllegalStateException("No se encontro la variable de entorno GEMINI_API_KEY. "
                    + "Definela con tu clave de Google Gemini.");
        }

        String cuerpo = "{\"contents\":[{\"parts\":[{\"text\":\""
                + escaparJson(construirPrompt(contexto)) + "\"}]}]}";

        HttpClient cliente = HttpClient.newBuilder()
                .connectTimeout(Duration.ofSeconds(20))
                .build();
        HttpRequest solicitud = HttpRequest.newBuilder()
                .uri(URI.create(URL))
                .timeout(Duration.ofSeconds(30))
                .header("Content-Type", "application/json")
                .header("x-goog-api-key", apiKey)
                .POST(HttpRequest.BodyPublishers.ofString(cuerpo))
                .build();

        try {
            HttpResponse<String> respuesta = cliente.send(solicitud, HttpResponse.BodyHandlers.ofString());
            if (respuesta.statusCode() == 429) {
                throw new IllegalStateException("Limite de uso de la capa gratuita de Gemini alcanzado "
                        + "(codigo 429). Espere alrededor de 1 minuto y reintente, o cambie la constante "
                        + "MODELO por otro con cupo disponible (por ejemplo gemini-2.0-flash-lite).");
            }
            if (respuesta.statusCode() != 200) {
                throw new IllegalStateException("La API de Gemini respondio con codigo "
                        + respuesta.statusCode() + ". Detalle: " + recortar(respuesta.body()));
            }
            String texto = extraerTexto(respuesta.body());
            if (texto == null) {
                throw new IllegalStateException("No se pudo interpretar la respuesta de Gemini.");
            }
            return parsearLineas(texto);
        } catch (IOException e) {
            throw new IllegalStateException("Error de conexion con Gemini: " + e.getMessage());
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException("La consulta a Gemini fue interrumpida.");
        }
    }

    /**
     * @param contexto informacion a analizar
     * @return prompt para la IA
     */
    private static String construirPrompt(String contexto) {
        return "Eres un asistente experto en el juego de cartas Pokemon TCG. En base a la "
                + "siguiente informacion, entrega una lista de hasta " + MAX_RECOMENDACIONES
                + " recomendaciones concretas y breves (estrategia, que cartas jugar o que conviene). "
                + "Responde solo con la lista, una recomendacion por linea, sin encabezados.\n\n"
                + "Informacion:\n" + contexto;
    }

    /**
     * Convierte el texto en una lista de recomendaciones (una por linea),
     * quitando vinetas o numeracion y limitando la cantidad.
     *
     * @param texto texto devuelto por la IA
     * @return lista de recomendaciones
     */
    private static List<String> parsearLineas(String texto) {
        List<String> recomendaciones = new ArrayList<>();
        for (String linea : texto.split("\\r?\\n")) {
            String limpia = linea.trim().replaceFirst("^[-*\\d\\.\\)\\s]+", "").trim();
            if (!limpia.isEmpty()) {
                recomendaciones.add(limpia);
                if (recomendaciones.size() >= MAX_RECOMENDACIONES) {
                    break;
                }
            }
        }
        return recomendaciones;
    }

    /**
     * Escapa un texto para insertarlo en una cadena JSON.
     *
     * @param s texto original
     * @return texto escapado
     */
    private static String escaparJson(String s) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '"':  sb.append("\\\""); break;
                case '\\': sb.append("\\\\"); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                default:
                    if (c < 0x20) {
                        sb.append(String.format("\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        return sb.toString();
    }

    /**
     * Extrae el primer valor del campo "text" del JSON de respuesta.
     *
     * @param json cuerpo JSON de la respuesta
     * @return el texto generado, o null si no se encuentra
     */
    private static String extraerTexto(String json) {
        int marca = json.indexOf("\"text\"");
        if (marca < 0) {
            return null;
        }
        int dosPuntos = json.indexOf(':', marca);
        int inicio = json.indexOf('"', dosPuntos + 1);
        if (inicio < 0) {
            return null;
        }
        StringBuilder sb = new StringBuilder();
        for (int p = inicio + 1; p < json.length(); p++) {
            char c = json.charAt(p);
            if (c == '\\' && p + 1 < json.length()) {
                char n = json.charAt(++p);
                switch (n) {
                    case 'n':  sb.append('\n'); break;
                    case 't':  sb.append('\t'); break;
                    case 'r':  sb.append('\r'); break;
                    case '"':  sb.append('"'); break;
                    case '\\': sb.append('\\'); break;
                    case '/':  sb.append('/'); break;
                    case 'u':
                        if (p + 4 < json.length()) {
                            sb.append((char) Integer.parseInt(json.substring(p + 1, p + 5), 16));
                            p += 4;
                        }
                        break;
                    default:   sb.append(n);
                }
            } else if (c == '"') {
                break;
            } else {
                sb.append(c);
            }
        }
        return sb.toString();
    }

    /**
     * @param s texto
     * @return el texto recortado a 300 caracteres
     */
    private static String recortar(String s) {
        if (s == null) {
            return "";
        }
        return s.length() > 300 ? s.substring(0, 300) + "..." : s;
    }
}
