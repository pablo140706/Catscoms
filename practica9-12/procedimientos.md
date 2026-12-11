# Parte 4 · Procedimientos almacenados y permisos (`procedimientos.md`)

Prácticas 9, 10, 11 y 12 · Bases de Datos · ESCOM-IPN · Equipo **Catscoms** · Proyecto propio: **Gestorix**

---

## Ejercicio 4.3 · Procedimientos almacenados ([`006-procedimientos-y-permisos.sql`](migraciones/006-procedimientos-y-permisos.sql))

### 1. `sp_registrar_oferta_con_cupo` (con parámetros, 2 tablas y atomicidad)

- **Firma:** `sp_registrar_oferta_con_cupo(p_periodo, p_grupo, p_materia, p_profesor, p_edificio, p_salon, p_cupo)`
- **Seguridad:** `SECURITY DEFINER`, `SET search_path = public, pg_temp`.
- **Operación:** Valida `p_cupo > 0`, formato oficial de grupo (`^[1-8][ABC][MVX][1-9][0-9]?$`) y existencia de `p_periodo`, `p_materia` y `p_profesor`. Inserta la oferta en `oferta` (disparando `tg_mantener_total_ofertas`) y registra el cupo inicial en `cupo` (`ON CONFLICT DO NOTHING` si el grupo/materia comparte cupo, disparando `tg_auditoria_cupo`). Si cualquier validación falla, PostgreSQL revierte atómicamente ambas tablas.

### 2. `sp_actualizar_cupo_seguro`

- **Firma:** `sp_actualizar_cupo_seguro(p_periodo, p_grupo, p_materia, p_nuevo_cupo, p_nuevo_inscritos)`
- **Seguridad:** `SECURITY DEFINER`, `SET search_path = public, pg_temp`.
- **Operación:** Valida que `p_nuevo_cupo >= 0`, `p_nuevo_inscritos >= 0`, que `p_nuevo_inscritos <= p_nuevo_cupo + 5` (regla de tolerancia institucional de sobrecupo) y que exista el registro en `cupo`.

### Pruebas reales: llamada exitosa y llamadas rechazadas ([`pruebas/05-procedimientos-y-permisos.sql`](pruebas/05-procedimientos-y-permisos.sql))

| Momento | `ofertas` | `cupos` | Resultado / Mensaje |
|---|---:|---:|---|
| **Antes de llamar (`ANTES_SP`)** | 30 | 14 | Estado base tras pruebas previas |
| **Llamada exitosa `sp_registrar_oferta_con_cupo('27/1','2CM2','C201',17,'1','008',35)` + `sp_actualizar_cupo_seguro`** | **31** | **15** | `CALL` exitoso; insertó en ambas tablas y actualizó inscritos a `34` auditado en `auditoria_cupo` |
| **Llamada rechazada 1 (`p_profesor = 99999`)** | **31** | **15** | `OK SP1 rechazada: El profesor con id 99999 no existe.` (base intacta) |
| **Llamada rechazada 2 (`p_nuevo_inscritos = 50` con cupo `35`)** | **31** | **15** | `OK SP2 rechazada: Sobrecupo excesivo: 50 inscritos excede la tolerancia maxima de cupo+5 (40).` (base intacta) |

### Qué tendría que reescribirse al portar estos procedimientos a MariaDB 11

El cuerpo procedural **no es portable** directamente entre PL/pgSQL y SQL/PSM (MariaDB/MySQL):
1. `CREATE OR REPLACE PROCEDURE ... LANGUAGE plpgsql SECURITY DEFINER AS $$ BEGIN ... END; $$;` cambia a `DELIMITER // CREATE PROCEDURE ... SQL SECURITY DEFINER BEGIN ... END // DELIMITER ;`.
2. Los errores con `RAISE EXCEPTION '...'` se reescriben como `SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '...';`.
3. En lugar de `IF NOT FOUND THEN ...`, en MariaDB se usa `IF ROW_COUNT() = 0 THEN ...`.
4. Las transacciones y atomicidad ante errores requieren `DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;` + `START TRANSACTION; ... COMMIT;`.
5. El operador regex `!~` pasa a `NOT REGEXP`.

---

## Ejercicio 4.4 · Permisos sobre procedimientos y matriz actualizada

En `006-procedimientos-y-permisos.sql`:
- Se revocó `INSERT, UPDATE, DELETE` directo sobre `oferta`, `cupo` y `v_cupo_matutino` al rol `gestorix_app`.
- Se otorgó `EXECUTE` sobre `sp_registrar_oferta_con_cupo` y `sp_actualizar_cupo_seguro` a `gestorix_app` (ejecutados con `SECURITY DEFINER` del dueño).
- Comprobación ejecutada como `SET ROLE gestorix_app`:
  - `INSERT INTO oferta ...` $\rightarrow$ `OK Permisos oferta: escritura directa bloqueada (permission denied for table oferta).`
  - `UPDATE cupo ...` $\rightarrow$ `OK Permisos cupo: escritura directa bloqueada (permission denied for table cupo).`
  - `CALL sp_registrar_oferta_con_cupo(...)` y `CALL sp_actualizar_cupo_seguro(...)` $\rightarrow$ **ejecutados correctamente**.

### Matriz de permisos actualizada (Práctica 4 $\rightarrow$ Práctica 12)

| Objeto | `practica` (dueño) | `gestorix_app` (Práctica 4) | `gestorix_app` (**Actualizada P12**) | `gestorix_consulta` |
|---|---|---|---|---|
| `carrera`, `periodo`, `materia`, `seriacion`, `bloque`, `sesion` | `ALL` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` |
| `profesor` *(contiene `mp_*`)* | `ALL` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT, INSERT, UPDATE, DELETE` | **Sin acceso** *(bloqueado)* |
| `oferta` | `ALL` | `SELECT, INSERT, UPDATE, DELETE` | **Solo `SELECT`** *(escritura vía SP)* | `SELECT` |
| `cupo` | `ALL` | `SELECT, INSERT, UPDATE, DELETE` | **Solo `SELECT`** *(escritura vía SP)* | `SELECT` |
| `cupo_historico` | `ALL` | — | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` |
| `auditoria_cupo` | `ALL` | — | `SELECT` *(solo trigger)* | `SELECT` |
| `registro_solicitud_100k` | `ALL` | — | `SELECT` | `SELECT` |
| `v_oferta_detalle` | `ALL` | — | `SELECT` | `SELECT` |
| `v_profesor_publico` | `ALL` | — | `SELECT` | `SELECT` |
| `v_cupo_matutino` | `ALL` | — | `SELECT` *(UPDATE revocado)* | `SELECT` |
| `sp_registrar_oferta_con_cupo(...)` | `EXECUTE` | — | **`EXECUTE`** (`SECURITY DEFINER`) | Sin acceso |
| `sp_actualizar_cupo_seguro(...)` | `EXECUTE` | — | **`EXECUTE`** (`SECURITY DEFINER`) | Sin acceso |
