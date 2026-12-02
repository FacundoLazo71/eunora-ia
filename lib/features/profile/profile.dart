import '../../core/demo/local_support_preferences.dart';
import '../../core/demo/ai_mockup.dart';
import 'package:flutter/material.dart';

import '../../core/theme/eunora_typography.dart';
import '../../core/theme/eunora_tokens.dart';
import '../../core/demo/demo_story.dart';
import '../../core/demo/demo_personas.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_settings.dart';
import '../analytics/domain/analytics_report.dart';
import '../../core/usage/usage_capture_controller.dart';
import 'pages/api_settings_page.dart';
import '../auth/auth.dart';
import '../../shared/widgets/eunora_bottom_nav.dart';

// Configuración visual y valores temporales.
part 'constants/profile_assets.dart';
part 'data/profile_defaults.dart';

// Páginas.
part 'pages/profile_page.dart';
part 'pages/demo_health_page.dart';
part 'pages/account_page.dart';
part 'pages/anonymous_session_page.dart';
part 'pages/privacy_page.dart';
part 'pages/data_page.dart';
part 'pages/notifications_page.dart';
part 'pages/focus_reminders_page.dart';
part 'pages/interventions_page.dart';

// Componentes compartidos.
part 'widgets/common/profile_layout.dart';
part 'widgets/common/profile_common_widgets.dart';

// Componentes exclusivos de cada área.
part 'widgets/account/profile_account_widgets.dart';
part 'widgets/overview/profile_overview_widgets.dart';
part 'widgets/privacy/profile_privacy_widgets.dart';
part 'widgets/preferences/profile_preference_widgets.dart';
part 'widgets/data/profile_data_widgets.dart';
part 'widgets/notifications/profile_notification_widgets.dart';
part 'widgets/focus_reminders/profile_focus_reminder_widgets.dart';
