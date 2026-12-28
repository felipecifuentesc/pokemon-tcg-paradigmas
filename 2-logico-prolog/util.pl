% ============================================================================
% Predicados de apoyo compartido: aleatoriedad determinista.
% Se mantienen aparte porque los usan varios TDA (Baraja, Juego, ataques).
% ============================================================================

:- module(util, [
    randomPuro/2,       % randomPuro(Xn, Xn1)
    lanzarMoneda/3      % lanzarMoneda(SeedIn, Resultado, SeedOut)
]).

% ----------------------------------------------------------------------------
% randomPuro(+Xn, -Xn1)
% Descripcion: genera el siguiente numero de una secuencia pseudoaleatoria a
%              partir de un numero dado. Funcion determinista exigida por el
%              enunciado para mantener transparencia referencial.
% Tipo: aritmetico.
% Dominio: Xn (int) X Xn1 (int)
% ----------------------------------------------------------------------------
randomPuro(Xn, Xn1) :-
    Xn1 is (1103515245 * Xn + 12345) mod 2147483648.

% ----------------------------------------------------------------------------
% lanzarMoneda(+SeedIn, -Resultado, -SeedOut)
% Descripcion: simula el lanzamiento de una moneda usando la semilla. Avanza la
%              semilla con randomPuro y decide "cara"/"cruz" segun la paridad
%              del nuevo numero. Devuelve la semilla actualizada para encadenar.
% Tipo: determinista.
% Dominio: SeedIn (int) X Resultado (string) X SeedOut (int)
% ----------------------------------------------------------------------------
lanzarMoneda(SeedIn, Resultado, SeedOut) :-
    randomPuro(SeedIn, SeedOut),
    ( 0 =:= SeedOut mod 2 -> Resultado = "cara" ; Resultado = "cruz" ).
