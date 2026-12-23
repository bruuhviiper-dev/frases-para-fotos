import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RatePrompt {
  RatePrompt._();

  static final InAppReview _review = InAppReview.instance;

  static const _kCount = 'rate_positive_actions';
  static const _kOpens = 'rate_app_opens';
  static const _doneKeys = [
    'rate_done_w1',
    'rate_done_w2',
    'rate_done_w3',
    'rate_done_opens',
  ];
  static const _windows = [2, 10, 20];

  /// Registra uma ação positiva (compartilhar/favoritar/salvar).
  /// [context] opcional — quando fornecido, exibe overlay de aquecimento antes
  /// do pedido nativo, aumentando a taxa de conversão.
  static Future<void> registerPositiveAction({BuildContext? context}) async {
    final prefs = await SharedPreferences.getInstance();
    final n = (prefs.getInt(_kCount) ?? 0) + 1;
    await prefs.setInt(_kCount, n);
    for (var i = 0; i < _windows.length; i++) {
      if (n >= _windows[i] && !(prefs.getBool(_doneKeys[i]) ?? false)) {
        await prefs.setBool(_doneKeys[i], true);
        if (context != null && context.mounted) {
          final ok = await _showWarmUp(context);
          if (ok == true) await _request();
        } else {
          await _request();
        }
        return;
      }
    }
  }

  /// Verificar ao abrir o app — dispara na 7ª sessão (captura usuários passivos).
  static Future<void> checkOnOpen({BuildContext? context}) async {
    final prefs = await SharedPreferences.getInstance();
    final opens = (prefs.getInt(_kOpens) ?? 0) + 1;
    await prefs.setInt(_kOpens, opens);
    if (opens == 7 && !(prefs.getBool('rate_done_opens') ?? false)) {
      await prefs.setBool('rate_done_opens', true);
      if (context != null && context.mounted) {
        final ok = await _showWarmUp(context);
        if (ok == true) await _request();
      } else {
        await _request();
      }
    }
  }

  /// Botão manual "Avaliar" (aba Mais).
  static Future<void> openReview() => _request();

  static Future<bool?> _showWarmUp(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => const _WarmUpSheet(),
    );
  }

  static Future<void> _request() async {
    try {
      if (await _review.isAvailable()) {
        await _review.requestReview();
        return;
      }
    } catch (_) {}
    try {
      await _review.openStoreListing();
    } catch (_) {}
  }
}

class _WarmUpSheet extends StatelessWidget {
  const _WarmUpSheet();

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final scheme = Theme.of(context).colorScheme;

    final title = lang == 'en'
        ? 'Enjoying the app?'
        : lang == 'es'
            ? '\u00bfTe gusta la app?'
            : 'Voc\u00ea est\u00e1 gostando?';
    final body = lang == 'en'
        ? 'Your rating helps others discover the app. Takes only 5 seconds!'
        : lang == 'es'
            ? '\u00a1Tu calificaci\u00f3n ayuda a otros a descubrir la app. Solo 5 segundos!'
            : 'Sua avalia\u00e7\u00e3o ajuda outras pessoas a descobrir o app. Leva s\u00f3 5 segundos!';
    final later = lang == 'en' ? 'Not now' : lang == 'es' ? 'Ahora no' : 'Agora n\u00e3o';
    final rate = lang == 'en' ? 'Rate app' : lang == 'es' ? 'Calificar' : 'Avaliar';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, -4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: scheme.onSurface.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Icon(Icons.star_rounded, size: 40, color: Color(0xFFD97706)),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            body,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: scheme.onSurface.withValues(alpha: 0.65),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(later),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  icon: const Icon(Icons.star_rounded, size: 16),
                  label: Text(rate),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
