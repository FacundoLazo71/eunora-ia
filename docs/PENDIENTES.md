# Pendientes identificados

- **02.3 Temporizador:** implementar inicio, pausa, reanudación y finalización de sesión, con reglas acordadas y manejo de estados.
- **Backend:** incorporar adaptadores HTTP a los contratos `HomeRepository`, `FocusRepository` y `FocusPreparationRepository`; verificar contratos API reales, autenticación/autorización y persistencia de mensajes/tareas.
- **Tiempo recomendado:** la sugerencia 30/10 del repositorio demo no representa aún una recomendación calculada. Definir algoritmo, personalización y límites con el equipo.
- **Notificaciones:** decidir qué permisos/políticas Android permiten gestionar avisos y solicitar consentimiento explícito cuando corresponda; el interruptor actual no silencia nada.
- **Crear objetivo:** pendiente el flujo referido en 02.1, independiente de la sesión de enfoque.
- **Pruebas visuales:** comprobar 02.2 frente a Figma en 360 × 800 y distintos tamaños Android, validando textos largos y accesibilidad.
- **Datos vacíos y errores:** probar modo `EUNORA_DATA_MODE=empty` y reintentos de carga.
- **Persistencia offline:** por definir; los repositorios demo reinician sus datos al reiniciar la app.
