# Pokémon TCG en tres paradigmas

El mismo juego de cartas, resuelto tres veces: con programación **funcional** (Racket), **lógica** (Prolog) y **orientada a objetos** (Java).

Las tres versiones modelan una partida entre dos jugadores: mazos de 60 cartas, mano inicial, premios, banca, energías, evoluciones, cartas de entrenador, habilidades y ataques. Lo interesante es comparar cómo cambia la solución cuando cambia la forma de pensar el problema.

![Partida en la interfaz gráfica de la versión en Java](docs/capturas/ventana.png)

## Cómo resuelve cada paradigma el mismo problema

| Problema | Funcional · Racket | Lógico · Prolog | Objetos · Java |
|---|---|---|---|
| **Estado de la partida** | Cada jugada recibe un juego y devuelve otro nuevo, sin mutación | Relación entre el juego de entrada y el de salida | Objeto `Juego` que cambia con cada acción |
| **Tipos de carta** | Listas con constructores y predicados | Listas con constructores y selectores | Clase abstracta `Carta` y tres subclases |
| **Efectos de cartas y ataques** | Funciones que se pasan como argumento | Predicados que se invocan con `call/1` | Interfaz `Efecto`, con una clase por efecto |
| **Jugada inválida** | Lanza un error | El predicado falla | Lanza una excepción que el menú informa |
| **Azar** | La semilla viaja dentro del juego | La semilla viaja dentro del juego | La semilla es un atributo de `Juego` |

En las tres, el azar sale de un generador congruencial con semilla: **la misma semilla siempre produce la misma partida**, lo que permite repetir cualquier prueba.

## Probarlo

Cada carpeta es independiente.

```bash
# Racket 9.1
cd 1-funcional-racket
racket pruebas.rkt

# SWI-Prolog 10
cd 2-logico-prolog
swipl pruebas1.pl

# Java 11
cd 3-objetos-java
javac -encoding UTF-8 -d out src/*.java
java -cp out VentanaJuego   # interfaz gráfica
java -cp out Main           # menú de consola
```

La interfaz gráfica es para dos personas en el mismo computador. El [manual](docs/MANUAL.md) explica cómo jugar y cómo usar las otras versiones.

Así se ve una partida en Prolog, turno a turno:

![Partida en Prolog](docs/capturas/prolog.png)

## Diseño de la versión en Java

```mermaid
classDiagram
    class Carta { <<abstract>> }
    class Efecto { <<interface>> }
    Carta <|-- CartaEnergia
    Carta <|-- CartaPokemon
    Carta <|-- CartaEntrenador
    Efecto <|.. EfectoCurar
    Efecto <|.. EfectoRobarCartas
    Efecto <|.. EfectoCambiarActivo
    Efecto <|.. EfectoAplicarEstado
    Efecto <|.. EfectoDanoMoneda
    Efecto <|.. EfectoMonedaEstado
    Efecto <|.. EfectoSinEfecto
    Juego *-- "2" Jugador
    Jugador *-- "1" Mazo
    Jugador *-- "0..6" CartaEnJuego
    Mazo o-- "60" Carta
    CartaEnJuego o-- CartaPokemon
    CartaEnJuego --> EstadoPokemon
    CartaPokemon --> "0..3" Ataque
    CartaEntrenador --> Efecto
    Ataque --> Efecto
```

Hay dos formas de usar el juego, `VentanaJuego` (Swing) y `Main` (consola). Ambas llaman a los mismos métodos de `Juego`, que es donde están las reglas.

La clase `RecomendadorIA` es opcional y se usa desde la consola: envía el estado de la partida a Google Gemini y muestra sugerencias de juego. La clave se lee de una variable de entorno y el resto del programa funciona sin ella.

## Limitaciones

- Es un modelo de las reglas principales, no una implementación completa del juego oficial.
- Las versiones en Racket y Prolog se usan desde scripts; solo la de Java es interactiva.
- En Java, una habilidad se puede usar más de una vez por turno, aunque su texto diga lo contrario.
- Las cartas de ejemplo cambian entre versiones, así que las partidas no son comparables jugada a jugada.

## Contexto

La lógica de las tres versiones la desarrollé en 2026 como laboratorios del ramo Paradigmas de Programación, en la Universidad de Santiago de Chile. El curso entregó las reglas, las enumeraciones de `base.rkt`, el generador pseudoaleatorio y parte de las cartas y del guion de pruebas. La interfaz gráfica es posterior al curso.

## Licencia

El código propio está bajo licencia [MIT](LICENSE). Pokémon y los nombres de sus cartas pertenecen a sus dueños; este es un proyecto académico sin relación con ellos.
