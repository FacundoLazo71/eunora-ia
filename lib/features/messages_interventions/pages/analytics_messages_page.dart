import 'package:flutter/material.dart';

import '../../../shared/widgets/eunora_bottom_nav.dart';
import '../../home/domain/home_repository.dart';
import 'analytics_message_editor_page.dart';
import '../../goals/domain/goals_data.dart';
import '../domain/messages_interventions.dart';

/// Figma 03.12 · Estadísticas · Mis mensajes.
class EunoraAnalyticsMessagesPage extends StatefulWidget {
  const EunoraAnalyticsMessagesPage({
    super.key,
    required this.repository,
    required this.homeRepository,
    required this.goalsRepository,
    required this.onTabSelected,
  });
  final MessagesInterventionsRepository repository;
  final HomeRepository homeRepository;
  final GoalsRepository goalsRepository;
  final ValueChanged<int> onTabSelected;
  @override
  State<EunoraAnalyticsMessagesPage> createState() =>
      _EunoraAnalyticsMessagesPageState();
}

class _EunoraAnalyticsMessagesPageState
    extends State<EunoraAnalyticsMessagesPage> {
  static const ink = Color(0xFF102A31),
      muted = Color(0xFF5F708F),
      pink = Color(0xFFB6538F),
      purple = Color(0xFF7165BE);
  List<EunoraMessage> items = [];
  bool loading = true, failed = false;
  @override
  void initState() {
    super.initState();
    widget.repository.addListener(_reload);
    _load();
  }

  @override
  void dispose() {
    widget.repository.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    if (mounted) _load();
  }

  Future<void> _load() async {
    try {
      final value = await widget.repository.loadMessages();
      if (!mounted) return;
      setState(() {
        items = value;
        loading = false;
        failed = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          failed = true;
        });
      }
    }
  }

  Future<void> _edit([EunoraMessage? message]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EunoraAnalyticsMessageEditorPage(
          repository: widget.repository,
          homeRepository: widget.homeRepository,
          goalsRepository: widget.goalsRepository,
          onTabSelected: widget.onTabSelected,
          message: message,
        ),
      ),
    );
    if (saved == true && mounted) await _load();
  }

  Future<void> _toggle(EunoraMessage m, bool v) async {
    try {
      await widget.repository.setMessageActive(messageId: m.id, active: v);
      await _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No pudimos actualizar el mensaje.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFCFA),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: Color(0xFFFBFCFA)),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: .2,
                        child: Image.asset(
                          'assets/images/analitica/resumen_fondo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      _header(),
                      Expanded(
                        child: loading
                            ? const Center(child: CircularProgressIndicator())
                            : failed
                            ? _empty('No pudimos cargar tus mensajes.', _load)
                            : SingleChildScrollView(
                                key: const ValueKey('messages_scroll'),
                                padding: const EdgeInsets.fromLTRB(
                                  18,
                                  0,
                                  18,
                                  18,
                                ),
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 440,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        _summary(),
                                        const SizedBox(height: 12),
                                        _createButton(),
                                        const SizedBox(height: 18),
                                        if (items.isEmpty)
                                          _empty(
                                            'Todavía no tienes mensajes. '
                                            'Crea uno para elegir qué '
                                            'palabras quieres recibir.',
                                          )
                                        else
                                          for (final message in items) ...[
                                            _card(message),
                                            const SizedBox(height: 10),
                                          ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 56,
              child: EunoraBottomNav(
                selectedIndex: 2,
                onDestinationSelected: widget.onTabSelected,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 22, 18, 14),
    child: Row(
      children: [
        InkWell(
          key: const ValueKey('messages_back'),
          onTap: () => Navigator.maybePop(context),
          child: const SizedBox(
            width: 28,
            height: 28,
            child: Icon(Icons.arrow_back, size: 22, color: ink),
          ),
        ),
        const SizedBox(width: 17),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Mis mensajes',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Palabras que elegiste para acompañarte.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  color: muted,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _createButton() => SizedBox(
    height: 46,
    child: FilledButton.icon(
      key: const ValueKey('messages_create'),
      onPressed: () => _edit(),
      icon: const Icon(Icons.add_rounded, size: 18),
      label: const Text('Crear mensaje'),
      style: FilledButton.styleFrom(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    ),
  );

  Widget _summary() {
    final n = items.where((m) => m.active).length;
    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7FC),
        border: Border.all(color: const Color(0xFFF8D5EA)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: Color(0xFFF8E4F0),
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              'assets/images/analitica/focus_detail_sprout.png',
              width: 30,
              height: 30,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.spa_outlined, size: 30, color: pink),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            '$n',
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: pink,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'mensajes activos',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, color: muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(EunoraMessage m) => Container(
    constraints: const BoxConstraints(minHeight: 86),
    padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF7FC),
      border: Border.all(color: const Color(0xFFF8D5EA)),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: Color(0xFFF8E4F0),
            shape: BoxShape.circle,
          ),
          child: Image.asset(
            'assets/images/analitica/focus_detail_sprout.png',
            width: 20,
            height: 20,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) =>
                const Icon(Icons.favorite_border, size: 19, color: pink),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            m.text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2E446B),
            ),
          ),
        ),
        SizedBox(
          width: 60,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Switch(
                key: ValueKey('message_active_${m.id}'),
                value: m.active,
                activeTrackColor: const Color(0xFF8A78C7),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onChanged: (v) => _toggle(m, v),
              ),
              Text(
                m.active ? 'Activo' : 'Inactivo',
                style: TextStyle(fontSize: 9, color: muted),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 36,
          height: 40,
          child: IconButton(
            key: ValueKey('message_edit_${m.id}'),
            tooltip: 'Editar mensaje',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => _edit(m),
            icon: const Icon(Icons.edit_outlined, size: 19, color: purple),
          ),
        ),
      ],
    ),
  );

  Widget _empty(String t, [VoidCallback? action]) => Padding(
    padding: const EdgeInsets.all(22),
    child: Column(
      children: [
        Text(
          t,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: muted),
        ),
        if (action != null)
          TextButton(onPressed: action, child: const Text('Reintentar')),
      ],
    ),
  );
}
