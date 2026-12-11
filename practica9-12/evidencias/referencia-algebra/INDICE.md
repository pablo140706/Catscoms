# Capturas de referencia (Álgebra Relacional en RelaX y pgAdmin)

Capturas tomadas el 2 de diciembre de 2026 sobre la pestaña **Álgebra Relacional** de RelaX y el esquema `relax.*` en pgAdmin (referencia individual de los tres integrantes).

> **Nota para el Ejercicio 1.1 de la Práctica 9:** Estas imágenes corresponden a **Álgebra Relacional** ($\pi, \rho, \bowtie, \div, \gamma, -$). Las capturas de la **pestaña TRC** (Cálculo Relacional de Tuplas) de [`calculo.md`](../../calculo.md) van en [`evidencias/`](../) como `trc-01.png` a `trc-05.png` y `trc-division.png`.

| Integrante | RelaX (Álgebra) | pgAdmin (SQL) | Qué consulta muestra |
|---|---|---|---|
| **Pablo** | `pablo-01-relax-algebra.png` | `pablo-01-pgadmin.png` | Reunión externa izquierda `profesor ⟕ oferta` |
| **Pablo** | `pablo-02-relax-algebra-division.png` | `pablo-02-pgadmin-division.png` | División: profesores que imparten todas las materias de `'IA'` |
| **Pablo** | `pablo-03-relax-algebra-diferencia.png` | `pablo-03-pgadmin-except.png` | Diferencia (`EXCEPT`): materias que no son requisito previo en `seriacion` *(coincide con TRC-4 de `calculo.md`)* |
| **David** | `david-01-relax-algebra-externa.png` | `david-01-pgadmin.png` | Reunión externa `materia ⟕ cupo` por periodo |
| **David** | `david-02-relax-algebra-interseccion.png` | `david-02-pgadmin.png` | Intersección (`INTERSECT`) entre `seriacion.materia` y `seriacion.requisito` |
| **David** | `david-03-relax-algebra-agrupacion.png` | `david-03-pgadmin.png` | Agrupación `γ materia; COUNT(id)->total_ofertas (oferta)` |
| **Emiliano** | `emiliano-01-relax-algebra-division.png` | `emiliano-01-pgadmin-division.png` | División: materias presentes en todos los periodos de `cupo` |
| **Emiliano** | `emiliano-02-relax-algebra-externa.png` | `emiliano-02-pgadmin.png` | Reunión externa `materia ⟕ seriacion` |
| **Emiliano** | `emiliano-03-relax-algebra-diferencia.png` | `emiliano-03-pgadmin.png` | Diferencia (`EXCEPT`): materias sin oferta registrada |
