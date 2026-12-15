# Mensaje a colegas o clientes

Registro para Slack, correo o comentarios dirigidos a personas del trabajo (jefe de proyecto, compañeros, cliente). Difiere del registro con agentes (`chat-es.md`) en lo siguiente.

## Rasgos

- **Saludo breve y contexto propio** cuando entra a un hilo después de un rato: "Hola equipo! Poniéndome al día." Sin despedida.
- **Se alinea antes de seguir** si el otro corrigió algo: "Vale X, no hay problema. Asumí que… era el esquema a seguir." Explica su supuesto en una línea, sin disculparse de más.
- **Menciona al destinatario** (`@Nombre`) al inicio del mensaje que le responde.
- **Pide en impersonal**, sin "necesito": "faltan los parámetros del servidor", "lo ideal sería poder consultarlo en una sesión con el DBA".
- **Propone, no se autoasigna**: "si les parece, lo tomo yo, ya que…".
- **Matiza lo no confirmado**: "algunas", "al parecer", "parece". Lo verificado va sin matiz.
- **Registro profesional chileno**, sin jerga de chat: "reportado" en vez de "sacado"; "le pondría ojo a" en vez de "ojo con".
- **Viñetas** para enumerar entregables o hallazgos; prosa para el pedido y el cierre.
- **Minúsculas en Slack y chats**: todo en minúscula, también al inicio de oración, salvo nombres propios (personas, empresas, productos, servicios) y siglas (AWS, DMS, RDS). En correos y documentos, mayúscula normal.
- Ortografía completa (tildes, ¿), aunque acepta "!" sin "¡" en el saludo.

## Ejemplo (Slack; nombres y datos genéricos)

> hola equipo! poniéndome al día.
>
> vale Ana, no hay problema. asumí que como los demás informes estaban en carpetas aparte era el esquema a seguir. lo subo a Base de datos.

> @Carlos ya está en el Drive, en Documentación cliente → Base de datos (proyecto-mysql-levantamiento.md). el informe coincide en lo grueso con lo que Ana ya había reportado en su informe de repos, así que me enfoqué en lo que faltaba:
>
> - la lista de tablas que pidió el cliente, con una propuesta de remediación por tabla
> - un par de cosas nuevas, como la aclaración de la versión
> - el plan del piloto; si les parece, lo tomo yo, ya que Ana cubrió repos y cuentas
>
> para ponerle fecha al piloto faltan los parámetros del servidor y la tasa de escritura. lo ideal sería poder consultarlo en una sesión con el DBA, dejé algunas preguntas al final del doc.
>
> le pondría ojo a un hallazgo de seguridad: hay algunas tablas que al parecer guardan tokens sin cifrar (lo reporto en la sección 5 del doc).
