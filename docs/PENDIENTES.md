# Pendientes identificados

- **03.12–03.15 Backend:** implementar adaptador HTTP para `MessagesInterventionsRepository` cuando estén definidos endpoints y esquemas reales de mensajes e intervenciones.
- **03.15 Repetir actividad:** conectar con el flujo de pausa correspondiente cuando se integre el módulo 06. Actualmente solo actualiza el registro a aceptado nuevamente.
- **Persistencia offline:** los repositorios demo son en memoria y reinician al cerrar la app.
- **Privacidad:** validar que la información mostrada en 03.15 corresponda a los campos y permisos reales que entregue backend.
- **Perfil:** implementar la pantalla correspondiente; el ítem de la barra inferior todavía muestra un aviso.
- **03.2 Tiempos:** implementar selección de fechas personalizadas y pantallas de detalle por categoría si se mantienen en el alcance de Figma.
- **02.3 Temporizador:** implementar inicio, pausa, reanudación y finalización de sesión, con reglas acordadas y manejo de estados.
- **Backend:** incorporar adaptadores HTTP a los contratos `HomeRepository`, `FocusRepository`, `FocusPreparationRepository`, `GoalsRepository` y `HabitRepository`; verificar contratos API reales, autenticación/autorización y persistencia.
- **Tiempo recomendado:** la sugerencia 30/10 del repositorio demo no representa aún una recomendación calculada. Definir algoritmo, personalización y límites con el equipo.
- **Notificaciones:** decidir qué permisos/políticas Android permiten gestionar avisos y solicitar consentimiento explícito cuando corresponda; el interruptor actual no silencia nada.
- **Crear objetivo:** pendiente el flujo referido en 02.1, independiente de la sesión de enfoque.
- **Pruebas visuales:** comprobar 02.2 y 03.10–03.15 frente a Figma en 360 × 800 y distintos tamaños Android, validando textos largos y accesibilidad.
- **Datos vacíos y errores:** probar modo `EUNORA_DATA_MODE=empty` y reintentos de carga.
