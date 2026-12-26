import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/app_info.dart';
import '../services/rate_prompt.dart';
import 'settings_screen.dart';

class _F {
  final String n, d, pkg;
  final IconData ic;
  final Color col;
  final String? badge;
  const _F(this.n, this.d, this.pkg, this.ic, this.col, {this.badge});
  String get url => 'https://play.google.com/store/apps/details?id=$pkg';
}

const _all = [
  _F('Calendário 2027', 'Feriados e datas do novo ano',
    'com.calendarioferiados.calendario', Icons.calendar_month_rounded, Color(0xFF0D9488), badge: '2027'),
  _F('Versículo do Dia', 'Palavras da Bíblia todo dia',
    'com.frasesbiblicas.frases_biblicas', Icons.menu_book_rounded, Color(0xFF7C3AED)),
  _F('Frases do Dia', 'Uma frase inspiradora a cada dia',
    'com.frasesdiarias.frases_diarias', Icons.format_quote_rounded, Color(0xFFF59E0B)),
  _F('Salmo do Dia', 'Salmos para fortalecer o espírito',
    'com.salmododia.salmo', Icons.spa_rounded, Color(0xFF059669)),
  _F('Bom Dia, Boa Tarde e Boa Noite', 'Mensagens para todo momento',
    'com.mensagens.mensagens', Icons.wb_sunny_rounded, Color(0xFFEA580C)),
];

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final featured = _all.where((a) => a.pkg != AppInfo.packageId).toList();
    final hero = featured[0];
    final cards = featured.sublist(1);
    return Scaffold(
      appBar: AppBar(title: const Text('Mais')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _Hero(app: hero, onTap: () => _open(hero.url)),
          ),
          if (cards.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: Row(children: [
                Icon(Icons.local_fire_department_rounded, size: 15, color: Color(0xFFF59E0B)),
                SizedBox(width: 6),
                Text('Em destaque', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              ]),
            ),
            SizedBox(
              height: 152,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemCount: cards.length,
                itemBuilder: (_, i) => _Card(app: cards[i], onTap: () => _open(cards[i].url)),
              ),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Divider(height: 1),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_active_rounded, color: Color(0xFF7C3AED)),
            title: const Text('Lembrete diário'),
            subtitle: const Text('Receba uma frase no seu horário'),
            trailing: const Icon(Icons.chevron_right_rounded, size: 18),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.star_rounded, color: Color(0xFFFBBF24)),
            title: const Text('Avaliar na Play Store'),
            subtitle: const Text('Sua nota ajuda muito o app'),
            onTap: () => RatePrompt.openReview(),
          ),
          ListTile(
            leading: const Icon(Icons.share_rounded),
            title: const Text('Compartilhar o app'),
            subtitle: const Text('Indique para os amigos'),
            onTap: () => SharePlus.instance.share(ShareParams(text: 'Conheça o ${AppInfo.appName}! ${AppInfo.playUrl}')),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: GestureDetector(
              onTap: () => _open(AppInfo.devUrl),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.store_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Beggins Apps', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                          SizedBox(height: 2),
                          Text('Veja nossa coleção completa de apps', style: TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                    const Icon(Icons.open_in_new_rounded, color: Colors.white, size: 18),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text('By: ${AppInfo.developer}',
              style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final _F app;
  final VoidCallback onTap;
  const _Hero({required this.app, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [app.col, app.col.withValues(alpha: 0.75)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: app.col.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 6)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(app.ic, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (app.badge != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(app.badge!, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                    ),
                  Text(app.n, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, height: 1.2)),
                  const SizedBox(height: 4),
                  Text(app.d, style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12, height: 1.3)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Text('Ver', style: TextStyle(color: app.col, fontWeight: FontWeight.w700, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final _F app;
  final VoidCallback onTap;
  const _Card({required this.app, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 128,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: app.col.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(app.ic, color: app.col, size: 20),
            ),
            const SizedBox(height: 10),
            Text(app.n, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, height: 1.25)),
            const SizedBox(height: 4),
            Text(app.d, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10.5, color: scheme.onSurface.withValues(alpha: 0.55), height: 1.3)),
            const Spacer(),
            Row(
              children: [
                Text('Baixar', style: TextStyle(fontSize: 11, color: app.col, fontWeight: FontWeight.w600)),
                const SizedBox(width: 2),
                Icon(Icons.open_in_new_rounded, size: 11, color: app.col),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
