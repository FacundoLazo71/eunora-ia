import 'package:flutter/material.dart';

import 'api_focus_sessions.dart';

class FocusSyncNotice extends StatelessWidget {
  const FocusSyncNotice({super.key, required this.sessions});
  final ApiFocusSessions sessions;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: sessions,
    builder: (context, _) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!sessions.timingKnown)
            Text(
              sessions.startConfirmed
                  ? 'Esta sesión anterior no tiene una duración efectiva conocida.'
                  : 'Inicio pendiente de confirmar. Sincroniza para comenzar el conteo.',
            ),
          if (sessions.error != null || sessions.pending)
            Text(sessions.error ?? 'Pendiente de sincronizar.'),
          if (sessions.busy) const LinearProgressIndicator(),
          if (!sessions.busy && (sessions.error != null || sessions.pending))
            TextButton(
              onPressed: () async {
                try {
                  await sessions.retry();
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'No pudimos recuperar la sesión. Reintenta.',
                        ),
                      ),
                    );
                  }
                }
              },
              child: const Text('Reintentar sincronización'),
            ),
          if (sessions.blocked && !sessions.busy)
            TextButton(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('¿Recuperar el estado confirmado?'),
                    content: const Text(
                      'Se descartarán los cambios de foco pendientes de este dispositivo y se recuperará el estado del servidor. Los datos confirmados se conservan.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: const Text('Cancelar'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: const Text('Recuperar'),
                      ),
                    ],
                  ),
                );
                if (confirmed != true) return;
                try {
                  await sessions.recoverServerState();
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'No pudimos recuperar el estado. Conservamos los cambios pendientes.',
                        ),
                      ),
                    );
                  }
                }
              },
              child: const Text('Recuperar estado del servidor'),
            ),
        ],
      ),
    ),
  );
}
