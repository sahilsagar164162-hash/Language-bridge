import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config.dart';
import '../../core/l10n_ext.dart';
import '../../core/screen.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';
import '../../data/demo_data.dart';
import '../../data/languages.dart';
import '../../data/models.dart';
import 'safety_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.profile!;
    final l = context.l10n;
    final p = Palette.of(context);
    final locale = context.locale;
    final earned = state.earnedBadges.length;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.profileTitle,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontSize: 25),
                ),
              ),
              RoundIconButton(
                icon: Icons.edit_outlined,
                tooltip: l.editProfile,
                onPressed: () => _editSheet(context, state),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Row(
                  children: [
                    AvatarBubble(
                      emoji: me.avatar,
                      seed: me.name,
                      size: 66,
                      ring: true,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            me.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                              letterSpacing: -0.3,
                            ),
                          ),
                          if (me.bio.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              me.bio,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.muted,
                                fontSize: 11.5,
                                height: 1.4,
                              ),
                            ),
                          ],
                          const SizedBox(height: 7),
                          Wrap(
                            spacing: 6,
                            runSpacing: 5,
                            children: [
                              Pill(
                                text: me.level.code,
                                icon: Icons.school_rounded,
                                dense: true,
                              ),
                              Pill(
                                text: l.ageVerified,
                                icon: Icons.verified_user_rounded,
                                color: Brand.teal.withValues(alpha: 0.12),
                                textColor: Brand.teal,
                                dense: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.surfaceAlt,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.line),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _LanguageSide(
                          label: l.nativeLabel,
                          code: me.nativeLang,
                        ),
                      ),
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: p.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: p.line),
                        ),
                        child: Icon(
                          Icons.swap_horiz_rounded,
                          size: 16,
                          color: p.primary,
                        ),
                      ),
                      Expanded(
                        child: _LanguageSide(
                          label: l.learningLabel,
                          code: me.learningLang,
                          alignEnd: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MiniCard(
                  icon: Icons.local_fire_department_rounded,
                  color: Brand.coral,
                  value: '${state.streak}',
                  label: l.streakLabel,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _MiniCard(
                  icon: Icons.bolt_rounded,
                  color: Brand.amber,
                  value: '${state.xp}',
                  label: l.xpLabel,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _MiniCard(
                  icon: Icons.military_tech_rounded,
                  color: Brand.violet,
                  value: '$earned/${kBadges.length}',
                  label: l.badgesTitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SettingsGroup(
            title: l.interestsLabel.toUpperCase(),
            children: [
              SettingsTile(
                icon: Icons.interests_rounded,
                title: me.interests.map((i) => l.interest(i)).join(' · '),
                subtitle: l.goal(me.goal),
                trailing: const SizedBox.shrink(),
              ),
              SettingsTile(
                icon: Icons.public_rounded,
                title: me.timezone,
                subtitle: l.timezoneLabel,
                trailing: const SizedBox.shrink(),
                color: Brand.teal,
              ),
            ],
          ),
          const SizedBox(height: 18),
          SettingsGroup(
            title: l.aboutTitle.toUpperCase(),
            children: [
              SettingsTile(
                icon: Icons.translate_rounded,
                title: l.interfaceLanguage,
                subtitle: state.localeCode == 'system'
                    ? l.languageSystem
                    : languageByCode(state.localeCode).nativeName,
                onTap: () => _languageSheet(context, state),
              ),
              SettingsTile(
                icon: Icons.brightness_6_outlined,
                title: l.themeLabel,
                subtitle: switch (state.themeMode) {
                  ThemeMode.system => l.themeSystem,
                  ThemeMode.light => l.themeLight,
                  ThemeMode.dark => l.themeDark,
                },
                onTap: () => _themeSheet(context, state),
              ),
              SettingsTile(
                icon: Icons.shield_outlined,
                title: l.safetyCenter,
                color: Brand.teal,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SafetyScreen()),
                ),
              ),
              SettingsTile(
                icon: Icons.block_rounded,
                title: l.blockedUsers,
                subtitle: state.blocked.isEmpty
                    ? l.noBlockedUsers
                    : '${state.blocked.length}',
                onTap: () => _blockedSheet(context, state),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SettingsGroup(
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
              SettingsTile(
                icon: Icons.info_outline_rounded,
                title: l.aboutTitle,
                subtitle: l.versionLabel(AppConfig.appVersion),
                onTap: () => _aboutSheet(context),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SettingsGroup(
            children: [
              SettingsTile(
                icon: Icons.restart_alt_rounded,
                title: l.resetDemo,
                subtitle: l.resetDemoBody,
                onTap: () async {
                  final ok = await confirmDialog(
                    context,
                    title: l.resetDemo,
                    body: l.resetDemoBody,
                    confirmLabel: l.resetDemoButton,
                    danger: true,
                  );
                  if (!ok) return;
                  await state.resetDemo();
                  if (context.mounted) showToast(context, l.saved);
                },
              ),
              SettingsTile(
                icon: Icons.delete_forever_rounded,
                title: l.deleteAccount,
                subtitle: l.deleteAccountBody,
                danger: true,
                onTap: () => _deleteAccount(context, state),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l.aiCredits,
            textAlign: TextAlign.center,
            style: TextStyle(color: p.muted, fontSize: 9.8, height: 1.5),
          ),
          const SizedBox(height: 4),
          Text(
            'Made with 💛 for language lovers · ${locale.languageCode.toUpperCase()}',
            textAlign: TextAlign.center,
            style: TextStyle(color: p.muted, fontSize: 9),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------

  void _languageSheet(BuildContext context, AppState state) {
    final l = context.l10n;
    showAppSheet(
      context,
      (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetTitle(
            title: l.interfaceLanguage,
            subtitle: l.languageSystem,
            emoji: '🌐',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
            child: Column(
              children: [
                _ChoiceTile(
                  title: l.languageSystem,
                  subtitle: 'Follows your phone language',
                  selected: state.localeCode == 'system',
                  onTap: () {
                    state.setLocale('system');
                    Navigator.pop(ctx);
                  },
                ),
                for (final code in ['en', 'hi'])
                  _ChoiceTile(
                    title: languageByCode(code).nativeName,
                    subtitle: languageByCode(code).englishName,
                    leading: languageByCode(code).flag,
                    selected: state.localeCode == code,
                    onTap: () {
                      state.setLocale(code);
                      Navigator.pop(ctx);
                    },
                  ),
                const SizedBox(height: 6),
                Text(
                  'Interface translations: English + हिन्दी. Add an .arb file to translate more.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Palette.of(ctx).muted,
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _themeSheet(BuildContext context, AppState state) {
    final l = context.l10n;
    showAppSheet(
      context,
      (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetTitle(title: l.themeLabel, emoji: '🎨'),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
            child: Column(
              children: [
                _ChoiceTile(
                  title: l.themeSystem,
                  subtitle: l.themeLabel,
                  leadingIcon: Icons.brightness_auto_rounded,
                  selected: state.themeMode == ThemeMode.system,
                  onTap: () {
                    state.setTheme(ThemeMode.system);
                    Navigator.pop(ctx);
                  },
                ),
                _ChoiceTile(
                  title: l.themeLight,
                  leadingIcon: Icons.light_mode_rounded,
                  selected: state.themeMode == ThemeMode.light,
                  onTap: () {
                    state.setTheme(ThemeMode.light);
                    Navigator.pop(ctx);
                  },
                ),
                _ChoiceTile(
                  title: l.themeDark,
                  leadingIcon: Icons.dark_mode_rounded,
                  selected: state.themeMode == ThemeMode.dark,
                  onTap: () {
                    state.setTheme(ThemeMode.dark);
                    Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _blockedSheet(BuildContext context, AppState state) {
    final l = context.l10n;
    showAppSheet(
      context,
      (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetTitle(title: l.blockedUsers, emoji: '🚫'),
          Flexible(
            child: state.blocked.isEmpty
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 30),
                    child: Text(
                      l.noBlockedUsers,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Palette.of(ctx).muted,
                        fontSize: 13,
                      ),
                    ),
                  )
                : ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
                    children: [
                      for (final id in state.blocked.toList())
                        _ChoiceTile(
                          title: state.partnerById(id)?.name ?? id,
                          subtitle: l.userBlocked,
                          leading: state.partnerById(id)?.avatar,
                          selected: false,
                          trailing: TextButton(
                            onPressed: () {
                              state.unblockPartner(id);
                              Navigator.pop(ctx);
                            },
                            child: Text(
                              l.cancel,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          onTap: () {},
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _aboutSheet(BuildContext context) {
    final l = context.l10n;
    showAppSheet(
      context,
      (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                gradient: Brand.gradientWarm,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('🌉', style: TextStyle(fontSize: 34)),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l.appName,
              style: Theme.of(ctx)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontSize: 22),
            ),
            Text(
              l.appTagline,
              style: TextStyle(
                color: Palette.of(ctx).muted,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l.versionLabel(AppConfig.appVersion),
              style: TextStyle(
                color: Palette.of(ctx).muted,
                fontSize: 10.5,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Palette.of(ctx).surfaceAlt,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Palette.of(ctx).line),
              ),
              child: Text(
                l.aiCredits,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Palette.of(ctx).muted,
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l.demoModeBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Palette.of(ctx).muted,
                fontSize: 10.5,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
            GradientButton(
              label: l.close,
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editSheet(BuildContext context, AppState state) async {
    final l = context.l10n;
    final me = state.profile!;
    final avatars = ['🦊', '🐼', '🦋', '🌻', '🐙', '🦉', '🐳', '🦜', '🐨', '🦁'];
    var avatar = me.avatar;
    var level = me.level;
    var nativeLang = me.nativeLang;
    var learningLang = me.learningLang;
    final name = TextEditingController(text: me.name);
    final bio = TextEditingController(text: me.bio);

    await showAppSheet(
      context,
      (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final p = Palette.of(ctx);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetTitle(
                title: l.editProfile,
                subtitle: l.profileSetupSubtitle,
                emoji: avatar,
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 10),
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final a in avatars)
                          GestureDetector(
                            onTap: () => setSheet(() => avatar = a),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: a == avatar
                                    ? p.surfaceAlt
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: a == avatar
                                      ? Brand.coral
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  a,
                                  style: const TextStyle(fontSize: 23),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: name,
                      textCapitalization: TextCapitalization.words,
                      decoration: _inputDeco(p, l.nameLabel, l.nameHint),
                    ),
                    const SizedBox(height: 11),
                    TextField(
                      controller: bio,
                      maxLength: 90,
                      decoration: _inputDeco(p, l.bioLabel, l.bioHint),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l.levelTitle(languageName(learningLang)),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        for (final lv in CefrLevel.values)
                          ChoicePill(
                            label: lv.code,
                            selected: lv == level,
                            onTap: () => setSheet(() => level = lv),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _LanguageRow(
                      label: l.nativeLabel,
                      code: nativeLang,
                      onTap: () async {
                        final picked = await _pickLanguage(ctx, nativeLang);
                        if (picked != null) {
                          setSheet(() {
                            nativeLang = picked;
                            if (learningLang == picked) {
                              learningLang = picked == 'hi' ? 'en' : 'hi';
                            }
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    _LanguageRow(
                      label: l.learningLabel,
                      code: learningLang,
                      onTap: () async {
                        final picked = await _pickLanguage(ctx, learningLang);
                        if (picked != null) {
                          setSheet(() {
                            learningLang = picked;
                            if (nativeLang == picked) {
                              nativeLang = picked == 'hi' ? 'en' : 'hi';
                            }
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
                child: GradientButton(
                  label: l.save,
                  onPressed: () async {
                    await state.updateProfile(
                      name: name.text.trim().isEmpty ? me.name : name.text,
                      bio: bio.text,
                      avatar: avatar,
                      level: level,
                      nativeLang: nativeLang,
                      learningLang: learningLang,
                    );
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    if (context.mounted) showToast(context, l.profileSaved);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
    name.dispose();
    bio.dispose();
  }

  Future<String?> _pickLanguage(BuildContext context, String current) {
    return showAppSheet<String>(
      context,
      (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetTitle(
            title: context.l10n.nativeTitle,
            emoji: '🌐',
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
              itemCount: kLanguages.length,
              itemBuilder: (context, i) {
                final lang = kLanguages[i];
                return _ChoiceTile(
                  title: lang.nativeName,
                  subtitle: lang.englishName,
                  leading: lang.flag,
                  selected: lang.code == current,
                  onTap: () => Navigator.pop(ctx, lang.code),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDeco(Palette p, String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: p.surfaceAlt,
      counterStyle: TextStyle(color: p.muted, fontSize: 10),
      labelStyle: TextStyle(color: p.muted, fontSize: 12.5),
      hintStyle: TextStyle(color: p.muted.withValues(alpha: 0.8), fontSize: 12.5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: p.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: p.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Brand.coral, width: 1.5),
      ),
    );
  }

  Future<void> _deleteAccount(BuildContext context, AppState state) async {
    final l = context.l10n;
    final ok = await confirmDialog(
      context,
      title: l.deleteAccountConfirm,
      body: l.deleteAccountBody,
      confirmLabel: l.deleteAccountButton,
      danger: true,
    );
    if (!ok) return;
    await state.deleteAccount();
  }
}

// ---------------------------------------------------------------------------

class _LanguageSide extends StatelessWidget {
  const _LanguageSide({
    required this.label,
    required this.code,
    this.alignEnd = false,
  });

  final String label;
  final String code;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final lang = languageByCode(code);
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: p.muted,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 3),
        Row(
          mainAxisAlignment:
              alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!alignEnd) ...[
              Text(lang.flag, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                lang.nativeName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
            if (alignEnd) ...[
              const SizedBox(width: 6),
              Text(lang.flag, style: const TextStyle(fontSize: 16)),
            ],
          ],
        ),
      ],
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.label,
    required this.code,
    required this.onTap,
  });
  final String label;
  final String code;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final lang = languageByCode(code);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: p.surfaceAlt,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: p.line),
        ),
        child: Row(
          children: [
            Text(lang.flag, style: const TextStyle(fontSize: 19)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(color: p.muted, fontSize: 9.5),
                  ),
                  Text(
                    '${lang.nativeName} · ${lang.englishName}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.unfold_more_rounded, size: 17, color: p.muted),
          ],
        ),
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 7),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              height: 1.1,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.muted,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.leading,
    this.leadingIcon,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final String? leading;
  final IconData? leadingIcon;
  final bool selected;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 7),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? p.surfaceAlt : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? Brand.coral.withValues(alpha: 0.5) : p.line,
          ),
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              Text(leading!, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
            ] else if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 19, color: p.muted),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: TextStyle(color: p.muted, fontSize: 10.5),
                    ),
                ],
              ),
            ),
            trailing ??
                (selected
                    ? const Icon(
                        Icons.check_circle_rounded,
                        size: 19,
                        color: Brand.coral,
                      )
                    : const SizedBox(width: 19)),
          ],
        ),
      ),
    );
  }
}
