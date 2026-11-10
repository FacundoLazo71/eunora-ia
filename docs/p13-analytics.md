# P-13 — Analítica de fuentes reales

Depende del backend P-13, `GET /analytics/report`, migración `20261110_0020`.
El PR se dirige a `main`, sin merge automático.

En modo API, Resumen, Tiempos, Progreso y Perfil consumen datos propios. Tiempos
permite Hoy/Semana/Mes y hasta 31 fechas. Usa la zona IANA de preferencias, periodos
devueltos por el servidor y horas con offset en días de cambio horario. El periodo
comparativo es anterior de igual duración transcurrida; no se llama semana pasada.

Los valores desconocidos se presentan como ausencia, sin asumir cero. Se informan
ventanas parciales, ambiguas y de frontera. No se distribuyen uniformemente agregados
de uso entre días u horas. Foco efectivo, pausas realizadas, respuestas y eventos
de completitud/reapertura conservan sus fuentes separadas. Progreso no cuenta todo
el listado actual como objetivos terminados esta semana; Perfil deja de mostrar
sus cifras fijas en modo API. Las cifras demo quedan en su recorrido de demostración.

Bienestar combina localmente los registros del dispositivo, historia propia remota
y datos descriptivos de los últimos 31 días. `timezone` 0.11.2 convierte los instantes
locales en la zona elegida sin enviar ánimo/energía no autorizados ni notas. Si falla
la red, se conserva la vista local y se avisa que falta la analítica remota.

Las asociaciones requieren días independientes y no prueban causalidad. No se
presentan porcentajes de energía sobre una escala ordinal ni se infiere bienestar
desde el uso. La ausencia de cobertura no es un día sin redes. Exportación, borrado
y autorización durable de P-12 se conservan.

Validación focal y resultados finales en el PR. CI final completo pendiente para
revisión posterior, sin polling ni dispatch manual. Sin pruebas físicas, APK antiguos
ni modificaciones especiales de Gradle. No se certifica el 90 % de la release.
