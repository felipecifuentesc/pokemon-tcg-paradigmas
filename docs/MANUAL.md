# Manual de uso

## Qué necesitas

| Versión | Programa | Probado con |
|---|---|---|
| Racket | [Racket](https://racket-lang.org/) | 9.1 |
| Prolog | [SWI-Prolog](https://www.swi-prolog.org/) | 10.0.2 |
| Java | JDK 11 o superior | OpenJDK 11.0.2 |

## Racket

```bash
cd 1-funcional-racket
racket pruebas.rkt
```

También puedes abrir `pruebas.rkt` en DrRacket y presionar **Run**. El script crea cartas y mazos, inicia partidas con distintas semillas y simula 16 turnos. Los mensajes `ERROR` son esperados: comprueban que las jugadas inválidas se rechacen.

La carpeta `pruebas/` tiene scripts más cortos, uno por etapa:

```bash
racket pruebas/test_paso1.rkt
```

![Pruebas en Racket](capturas/racket.png)

## Prolog

```bash
cd 2-logico-prolog
swipl pruebas1.pl
swipl pruebas2.pl
```

Cada script juega una partida hasta derrotar a un Pokémon, muestra el estado después de cada turno y termina solo.

## Java

```bash
cd 3-objetos-java
javac -encoding UTF-8 -d out src/*.java
java -cp out Main
```

| Opciones | Para qué sirven |
|---|---|
| 1 a 4 | Crear cartas de energía, ataques, Pokémon y cartas de entrenador |
| 5 a 7 | Crear un mazo, barajarlo e iniciar una partida |
| 8 | Cargar la partida de demostración |
| 9 | Ver el estado desde la perspectiva de un jugador |
| 10 a 16 | Jugar: banca, Pokémon activo, robar, energías, evoluciones, entrenadores y habilidades |
| 17 | Atacar, o ingresar `-1` para pasar el turno |
| 18 y 19 | Pedir y ver recomendaciones de IA (opcional) |

### Primera partida

1. Elige `8` y escribe una semilla, por ejemplo `11111`.
2. Elige `9` para ver la mesa desde la perspectiva del jugador 1 o 2.
3. Elige `10` para jugar un Pokémon básico a la banca.
4. Elige `17` y luego `-1` para pasar el turno.

![Partida de demostración en Java](capturas/java.png)

### Recomendaciones de IA

Necesitas internet y una clave de Google Gemini. En PowerShell:

```powershell
$env:GEMINI_API_KEY = "tu_clave"
java -cp out Main
```

Al usar la opción 18, el estado de la partida se envía a Google.

## Problemas frecuentes

| Problema | Solución |
|---|---|
| `javac` no se reconoce | Instala un JDK (el JRE no compila) y agrega su carpeta `bin` al `PATH` |
| Prolog queda abierto en `?-` | Cargaste `main.pl` en vez de un script de pruebas; escribe `halt.` para salir |
| "Robar solo puede ser la primera acción del turno" | Es una regla: pasa el turno y roba al comenzar el siguiente |
