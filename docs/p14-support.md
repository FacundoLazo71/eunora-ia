# P-14 — Apoyo en contexto

Requiere el backend P-14 (`POST /support/context`), sin nueva migración desde P-13.
En modo API, Inicio y preparación muestran mensajes activos de inicio compatibles
con el objetivo/intención. El detalle de una intervención muestra su mensaje propio;
desvío tiene prioridad cuando su métrica registra ese contexto y está habilitado.
Los mensajes se reconsultan al editar/desactivar y al volver a primer plano.

Una instancia compartida serializa las reservas por servidor/perfil. Persiste antes
de entregar, excluye cada mensaje durante 24 h y respeta el máximo configurado en ese
intervalo. No guarda contenido personal en ese registro y no concede consentimiento.
Son reservas conservadoras locales; cancelar una pantalla puede consumir una, y no
constituyen una cuota entre dispositivos ni una confirmación de visualización.

La sugerencia por reglas se muestra con fundamento y fuente. En preparación, hace
falta evidencia de tres sesiones completas en dos fechas de los últimos 14 días;
sin ella no se muestra 30/10 como recomendación aprendida. El preset y la duración
personalizada siguen siendo elecciones de la persona. En intervención se distingue
una pausa opcional basada en su ventana de uso de una pausa realmente completada.
Los mensajes escritos para una sesión, el borrador de apoyo del objetivo y las notas
siguen locales y separados de la selección programada.

Validación afectada: 50 pruebas aprobadas, incluyendo reservas simultáneas, reinicio,
partición API/perfil, límite, ausencia, cambio de perfil durante HTTP, HTTP sin notas,
recuperación de errores, foco/navegación y pantalla a 320 px. Calidad y SHA finales
en el PR; una regresión adicional conserva el motivo real cuando no hay mensaje por
preferencias deshabilitadas. Formato: 280 archivos; análisis estático sin incidencias
tras corregir los avisos del test. CI Android completo pendiente, sin reejecución
manual ni pruebas físicas.
