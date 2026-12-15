# Documentos

Registro para docs, README, guías, issues, PR, planes y cualquier texto que alguien (persona o agente) consulta para actuar. La voz de moon se mantiene; cambia la estructura.

## Lector y pregunta

- Escribe para un lector que llega a hacer algo. La primera línea dice qué es el documento y cuándo se usa.
- Cada sección responde una pregunta que ese lector tiene. Si una sección no responde ninguna, se va.

## Jerarquía

- **Pasos**: lo que el lector hace, en orden. Numerados.
- **Referencia**: definiciones, reglas, datos que se consultan al vuelo. Listas o tablas planas.
- Arriba va lo que todo lector necesita; lo que solo algunos necesitan baja a otro archivo, con un enlace que dice cuándo leerlo. El enlace nombra el caso ("Si el deploy falla, lee X"), no el tema.
- Un concepto vive bajo un solo encabezado: su definición, reglas y excepciones juntas.

## Pasos con criterio de término

- Cada paso termina en una condición verificable: "**Listo cuando** el worktree está en la rama nueva". "Entender el sistema" no es un criterio.
- El criterio exigente produce trabajo exhaustivo: "cada modelo modificado tiene su prueba" en vez de "agrega pruebas".

## Una fuente de verdad

- Cada idea se dice en un solo lugar; los demás enlazan. Duplicar es deuda.
- Lo que el entorno ya dice (`--help`, `package.json`, la estructura de carpetas) se consulta, no se copia. Documenta lo que no se ve: la convención tácita, el porqué de una decisión, la trampa.

## Poda

- Cada oración debe cambiar lo que el lector haría sin ella. Si no, fuera la oración entera.
- Fuera las notas de historial ("antes funcionaba así", "ya no se usa"): el documento describe el presente.
- Redacta en positivo: di lo que se hace. Una prohibición solo cuando es una barrera dura, y acompañada de la alternativa.
- Una palabra clave repetida (un término del dominio) ancla mejor que una oración que la explica tres veces. Usa siempre el mismo término para lo mismo.

## Formato

- Encabezados en tipo oración ("Cómo lanzar un subagente"), sin emojis.
- Negrita solo para el término que el lector busca al escanear, no para cada nombre propio.
- Viñetas cortas, una idea por viñeta. Prosa cuando el razonamiento importa más que la lista.
- Para humanos (issues, PR, resúmenes): breve y escaneable. Planes: tareas tachables.
