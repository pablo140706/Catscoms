# Parte 1. Cálculo relacional

## Ejercicio 1.1. Consultas en cálculo de tuplas

### Consulta 1
**Pregunta:** ¿Cuáles son la clave y el nombre de las materias de la carrera `'ISC'` de primer semestre?

**TRC (RelaX):**
```text
{ m.clave, m.nombre | materia(m) and m.carrera = 'ISC' and m.semestre = 1 }