# Telegram para OpenCode

Plugin de servidor V2, probado con OpenCode 2.4.1. Comparte `channel.ts` con
Claude: acceso, claim por repo, líder único, relevo, spool, temas, `reply` y log.
El adaptador usa MCP en memoria para reutilizar la herramienta `reply`; no inicia
otro proceso ni otro protocolo de polling.

## Instalación local

Desde `telegram-plugin/`, ejecuta `bun install` y luego `bun install --cwd opencode`.
Agrega el directorio absoluto del plugin a la configuración de OpenCode:

```json
{
  "plugins": [{
    "package": "/ruta/skills/skills/mission-control-center/telegram-plugin/opencode",
    "options": {"stateDir": "/ruta/privada/al/estado-compartido"}
  }]
}
```

Claude y OpenCode deben usar el mismo directorio de estado, el mismo bot y el
mismo `topics.tsv`. El token se lee desde `<stateDir>/.env` o
`TELEGRAM_BOT_TOKEN`; no se agrega a la configuración de OpenCode.

En la sesión raíz que recibirá los mensajes, ejecuta `/telegram-bind`. El comando
puede volver a vincular otra sesión raíz del mismo repo. Una sesión sin vínculo
conserva sus mensajes en el spool. Las sesiones duplicadas de un repo no reciben
mensajes ni pueden vincularse. Los worktrees comparten la clave de su repo
principal mediante `git-common-dir`.

Los mensajes admitidos llegan con `delivery: "steer"`. `reply` conserva los
parámetros de Claude: `chat_id`, `text`, `message_thread_id`, `reply_to`, `files`.
Solo la sesión vinculada puede usar esa herramienta. Se mantienen las reglas de
acceso, división de textos, límite de archivos y bloqueo del estado privado.

El spool se borra después de admitir el mensaje. Un ID de OpenCode derivado del
chat y el mensaje evita volver a ejecutar un turno si se reintenta la admisión
después de una caída. El transporte MCP de Claude confirma el envío de la
notificación, no la ejecución del turno; no promete ejecución exactamente una
vez ante una caída de Claude después de recibirla.

## Verificación sin Telegram real

```sh
cd skills/mission-control-center/telegram-plugin
bun test
python3 opencode/verify.py
```

La integración inicia un servidor MCP de Claude con cliente simulado, OpenCode
real, Bot API falso y proveedor de modelo local. Usa repos y configuración XDG
temporales, token ficticio y ninguna credencial de producción. Comprueba ambos
sentidos del routing, relevo, remitentes rechazados, respuesta en tema, archivos,
retención sin vínculo, reintentos, `steer` mientras está ocupado y varias
ubicaciones en un mismo proceso. Imprime la ruta temporal de la evidencia y los
logs. No requiere `ps`.

`TELEGRAM_API_ROOT` (Claude) y `options.apiRoot` (OpenCode) permiten apuntar al
Bot API falso. En producción se omiten para usar el endpoint de Telegram.

## Pendiente

- Permisos de OpenCode mediante botones de Telegram.
- Adjuntos entrantes para OpenCode: quedan en el spool y requieren intervención;
  pueden bloquear los mensajes posteriores de esa clave. Claude conserva su soporte.
- Integración con `fleet cm`.
