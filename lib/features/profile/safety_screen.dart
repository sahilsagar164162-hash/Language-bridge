import 'package:flutter/material.dart';

import '../../core/l10n_ext.dart';
import '../../core/screen.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';

class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = Palette.of(context);

    final tips = [
      (l.safetyTip1Title, l.safetyTip1Body, Icons.lock_outline_rounded, Brand.coral),
      (l.safetyTip2Title, l.safetyTip2Body, Icons.mic_none_rounded, Brand.violet),
      (l.safetyTip3Title, l.safetyTip3Body, Icons.flag_outlined, Brand.amber),
      (l.safetyTip4Title, l.safetyTip4Body, Icons.escalator_warning_rounded, Brand.indigo),
      (l.safetyTip5Title, l.safetyTip5Body, Icons.place_outlined, Brand.teal),
    ];

    return AppScaffold(
      title: l.safetyTitle,
      emoji: '🛡️',
      showBack: true,
      padding: EdgeInsets.zero,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
        children: [
          SoftCard(
            gradient: LinearGradient(
              colors: [
                Brand.teal.withValues(alpha: p.isDark ? 0.35 : 0.14),
                Brand.indigo.withValues(alpha: p.isDark ? 0.28 : 0.10),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('🛡️', style: TextStyle(fontSize: 30)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.safetyIntro,
                    style: TextStyle(
                      color: p.ink.withValues(alpha: 0.86),
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          for (final t in tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SoftCard(
                padding: const EdgeInsets.all(15),
                radius: 20,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: t.$4.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(t.$3, size: 20, color: t.$4),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.$1,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            t.$2,
                            style: TextStyle(
                              color: p.muted,
                              fontSize: 11.8,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          SoftCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: Brand.gradientCool,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Center(
                    child: Text('✨', style: TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.aiSafetyTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l.aiSafetyBody,
                        style: TextStyle(
                          color: p.muted,
                          fontSize: 11.8,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SettingsGroup(
            title: l.aboutTitle.toUpperCase(),
            children: [
              SettingsTile(
                icon: Icons.privacy_tip_outlined,
                title: l.privacyPolicy,
                onTap: () => showPolicySheet(
                  context,
                  title: l.privacyPolicy,
                  body: l.privacyBody,
                ),
              ),
              SettingsTile(
                icon: Icons.description_outlined,
                title: l.termsOfUse,
                onTap: () => showPolicySheet(
                  context,
                  title: l.termsOfUse,
                  body: l.termsBody,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            l.reportBlockNote,
            style: TextStyle(color: p.muted, fontSize: 10.5, height: 1.5),
          ),
        ],
      ),
    );
  }
}
