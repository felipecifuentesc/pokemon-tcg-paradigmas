% ============================================================================
% TDA Attack: Este TDA se usa para representar ataques y habilidades de
% Pokemon, ya que estructuralmente son iguales
%
% Estructura del TDA: Representacion / Pertenencia / Selectores.
%
% REPRESENTACION (lista etiquetada):
%   [attack, Cost, Nombre, Descripcion, Dagno, PredAsociado]
%     - Cost        : lista de pares [Cantidad, "Tipo"]
%     - Nombre      : string
%     - Descripcion : string
%     - Dagno       : int
%     - PredAsociado: nombre de predicado con la accion adicional del ataque
% ============================================================================

:- module(tdaAttack, [
    createAttack/6,
    isAttack/1,
    attackGetCost/2,
    attackGetName/2,
    attackGetDescription/2,
    attackGetDamage/2,
    attackGetEffect/2
]).

% --- Constructor -----

% ----------------------------------------------------------------------------
% createAttack(+Cost, +Nombre, +Descripcion, +Dagno, +Pred, -A)
% Descripcion: crea un ataque con su coste en energias, nombre, descripcion,
%              dano base y el predicado asociado que ejecuta acciones extra
%              (ej: lanzar moneda y dejar dormido al rival).
% Tipo: constructor.
% Dominio: Cost (lista de [int,string]) X Nombre (string) X Descripcion (string)
%          X Dagno (int) X Pred (predicado) X A (Attack)
% ----------------------------------------------------------------------------
createAttack(Cost, Nombre, Descripcion, Dagno, Pred,
             [attack, Cost, Nombre, Descripcion, Dagno, Pred]).

% --- Pertenencia --------

% isAttack(+A): verdadero si A tiene la forma de un TDA Attack.
isAttack([attack, _Cost, _Nombre, _Desc, _Dagno, _Pred]).

% --- Selectores --------

% attackGetCost(+A, -Cost): obtiene el coste en energias del ataque.
attackGetCost([attack, Cost, _, _, _, _], Cost).

% attackGetName(+A, -Nombre): obtiene el nombre del ataque.
attackGetName([attack, _, Nombre, _, _, _], Nombre).

% attackGetDescription(+A, -Desc): obtiene la descripcion del ataque.
attackGetDescription([attack, _, _, Desc, _, _], Desc).

% attackGetDamage(+A, -Dagno): obtiene el dano base del ataque.
attackGetDamage([attack, _, _, _, Dagno, _], Dagno).

% attackGetEffect(+A, -Pred): obtiene el predicado de accion asociado.
attackGetEffect([attack, _, _, _, _, Pred], Pred).
