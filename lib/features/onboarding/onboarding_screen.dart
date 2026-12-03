import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n_ext.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_state.dart';
import '../../data/languages.dart';
import '../../data/models.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pageCount = 6;
  final _controller = PageController();
  int _page = 0;

  bool _age = false;
  bool _terms = false;
  String _native = 'en';
  String _learning = 'hi';
  CefrLevel _level = CefrLevel.a2;
  final Set<String> _interests = {};
  String _goal = 'friends';
  String _avatar = '🦊';
  final _name = TextEditingController();
  final _bio = TextEditingController();
  String _error = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final device = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    _native = kLanguages.any((l) => l.code == device) ? device : 'en';
    _learning = _native == 'hi' ? 'en' : 'hi';
  }

  @override
  void dispose() {
    _controller.dispose();
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  String get _timezone {
    final name = DateTime.now().timeZoneName;
    return name.isEmpty ? 'UTC' : name;
  }

  void _next() {
    final l = context.l10n;
    setState(() => _error = '');
    if (_page == 0) {
      if (!_age) {
        setState(() => _error = l.ageError);
        return;
      }
      if (!_terms) {
        setState(() => _error = l.termsError);
        return;
      }
    }
    if (_page == 2 && _learning == _native) {
      setState(() => _error = l.languageSameError);
      return;
    }
    if (_page == 4 && _interests.length < 2) {
      setState(() => _error = l.interestsHint);
      return;
    }
    if (_page == 5) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    if (_page == 0) return;
    setState(() => _error = '');
    _controller.previousPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finish() async {
    final l = context.l10n;
    if (_name.text.trim().length < 2) {
      setState(() => _error = l.nameError);
      return;
    }
    setState(() => _saving = true);
    await context.read<AppState>().completeOnboarding(
          name: _name.text,
          avatar: _avatar,
          nativeLang: _native,
          learningLang: _learning,
          level: _level,
          interests: _interests.toList(),
          goal: _goal,
          timezone: _timezone,
          bio: _bio.text,
        );
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = Palette.of(context);
    final isLast = _page == _pageCount - 1;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              _Header(
                page: _page,
                total: _pageCount - 1,
                onBack: _page == 0 ? null : _back,
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (i) => setState(() {
                    _page = i;
                    _error = '';
                  }),
                  children: [
                    _welcome(l, p),
                    _languagePage(
                      l,
                      p,
                      title: l.nativeTitle,
                      subtitle: l.nativeSubtitle,
                      selected: _native,
                      onPick: (code) => setState(() {
                        _native = code;
                        if (_learning == code) {
                          _learning = code == 'hi' ? 'en' : 'hi';
                        }
                      }),
                    ),
                    _languagePage(
                      l,
                      p,
                      title: l.learningTitle,
                      subtitle: l.learningSubtitle,
                      selected: _learning,
                      onPick: (code) => setState(() => _learning = code),
                    ),
                    _levelPage(l, p),
                    _interestsPage(l, p),
                    _profilePage(l, p),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 6, 22, 16),
                child: Column(
                  children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      child: _error.isEmpty
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    size: 16,
                                    color: Brand.coral,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      _error,
                                      style: const TextStyle(
                                        color: Brand.coral,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                    GradientButton(
                      label: _page == 0
                          ? l.getStarted
                          : isLast
                              ? l.finishSetup
                              : l.continueLabel,
                      icon: isLast ? Icons.auto_awesome_rounded : null,
                      loading: _saving,
                      onPressed: _saving ? null : _next,
                    ),
                    if (_page == 0) ...[
                      const SizedBox(height: 10),
                      Text(
                        l.aiSafetyBody,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: p.muted,
                          fontSize: 10.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Pages
  // -------------------------------------------------------------------------

  Widget _welcome(AppLocalizations l, Palette p) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _HeroOrbit(),
          const SizedBox(height: 26),
          Text(
            l.welcomeTitle,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontSize: 34,
                  height: 1.05,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            l.welcomeSubtitle,
            style: TextStyle(
              color: p.muted,
              fontSize: 14.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          _benefit(
            Icons.swap_horiz_rounded,
            l.matchReasonPair,
            l.matchSubtitle,
            Brand.coral,
          ),
          const SizedBox(height: 12),
          _benefit(
            Icons.auto_awesome_rounded,
            l.aiTutorTitle,
            l.aiTutorSubtitle,
            Brand.violet,
          ),
          const SizedBox(height: 12),
          _benefit(
            Icons.shield_outlined,
            l.safetyTip2Title,
            l.safetyTip2Body,
            Brand.teal,
          ),
          const SizedBox(height: 26),
          _CheckRow(
            checked: _age,
            text: l.ageCheckbox,
            onTap: () => setState(() {
              _age = !_age;
              _error = '';
            }),
          ),
          const SizedBox(height: 10),
          _CheckRow(
            checked: _terms,
            text: l.termsCheckbox,
            onTap: () => setState(() {
              _terms = !_terms;
              _error = '';
            }),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              TextButton(
                onPressed: () => _showPolicy(l.privacyPolicy, l.privacyBody),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l.privacyPolicy,
                  style: TextStyle(
                    color: p.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text('  ·  ', style: TextStyle(color: p.muted)),
              TextButton(
                onPressed: () => _showPolicy(l.termsOfUse, l.termsBody),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l.termsOfUse,
                  style: TextStyle(
                    color: p.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _benefit(IconData icon, String title, String body, Color color) {
    final p = Palette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: TextStyle(color: p.muted, fontSize: 12, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _languagePage(
    AppLocalizations l,
    Palette p, {
    required String title,
    required String subtitle,
    required String selected,
    required ValueChanged<String> onPick,
  }) {
    return _LanguagePicker(
      title: title,
      subtitle: subtitle,
      selected: selected,
      onPick: onPick,
      suggested: selected == _native ? _learning : _native,
    );
  }

  Widget _levelPage(AppLocalizations l, Palette p) {
    final lang = languageByCode(_learning).englishName;
    final descriptions = {
      CefrLevel.a1: LocalizedText(
        en: 'I know a few words.',
        hi: 'मुझे कुछ शब्द आते हैं।',
      ),
      CefrLevel.a2: LocalizedText(
        en: 'I can handle simple sentences.',
        hi: 'मैं आसान वाक्य समझ सकता/सकती हूँ।',
      ),
      CefrLevel.b1: LocalizedText(
        en: 'I can chat about familiar things.',
        hi: 'मैं जानी-पहचानी बातों पर बात कर सकता/सकती हूँ।',
      ),
      CefrLevel.b2: LocalizedText(
        en: 'I can discuss most topics.',
        hi: 'मैं ज़्यादातर विषयों पर चर्चा कर सकता/सकती हूँ।',
      ),
      CefrLevel.c1: LocalizedText(
        en: 'I speak fluently, with small gaps.',
        hi: 'मैं धाराप्रवाह बोलता/बोलती हूँ, कभी-कभी शब्द भूलता/भूलती हूँ।',
      ),
      CefrLevel.c2: LocalizedText(
        en: 'I am essentially fluent.',
        hi: 'मैं लगभग पूरी तरह धाराप्रवाह हूँ।',
      ),
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 20),
      children: [
        Text(
          l.levelTitle(lang),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 25,
                height: 1.15,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          l.levelSubtitle,
          style: TextStyle(color: p.muted, fontSize: 13.5, height: 1.45),
        ),
        const SizedBox(height: 20),
        ...CefrLevel.values.map((level) {
          final selected = level == _level;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: () => setState(() => _level = level),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                decoration: BoxDecoration(
                  color: selected ? p.surface : p.surface.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected ? Brand.coral : p.line,
                    width: selected ? 1.6 : 1,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Brand.coral.withValues(alpha: 0.16),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: selected ? p.heroGradient : null,
                        color: selected ? null : p.surfaceAlt,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Center(
                        child: Text(
                          level.code,
                          style: TextStyle(
                            color: selected ? Colors.white : p.muted,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.level(level),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            descriptions[level]!.resolve(context.locale),
                            style: TextStyle(
                              color: p.muted,
                              fontSize: 11.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Brand.coral,
                        size: 22,
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _interestsPage(AppLocalizations l, Palette p) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 20),
      children: [
        Text(
          l.interestsTitle,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 25,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          l.interestsSubtitle,
          style: TextStyle(color: p.muted, fontSize: 13.5, height: 1.45),
        ),
        const SizedBox(height: 6),
        Text(
          l.interestsHint,
          style: TextStyle(
            color: p.primary,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: kInterests.map((key) {
            return ChoicePill(
              label: l.interest(key),
              emoji: kInterestEmoji[key],
              selected: _interests.contains(key),
              onTap: () {
                setState(() {
                  if (!_interests.remove(key)) _interests.add(key);
                  _error = '';
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 30),
        Text(
          l.goalTitle,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 6),
        Text(
          l.goalSubtitle,
          style: TextStyle(color: p.muted, fontSize: 13, height: 1.4),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: kGoals.map((key) {
            return ChoicePill(
              label: l.goal(key),
              emoji: kGoalEmoji[key],
              selected: _goal == key,
              onTap: () => setState(() => _goal = key),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _profilePage(AppLocalizations l, Palette p) {
    const avatars = ['🦊', '🐼', '🦋', '🌻', '🐙', '🦉', '🐳', '🦜'];
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 20),
      children: [
        Text(
          l.profileSetupTitle,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 25,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          l.profileSetupSubtitle,
          style: TextStyle(color: p.muted, fontSize: 13.5, height: 1.45),
        ),
        const SizedBox(height: 22),
        Center(
          child: AvatarBubble(emoji: _avatar, seed: _name.text, size: 92, ring: true),
        ),
        const SizedBox(height: 16),
        Text(
          l.chooseAvatar,
          style: TextStyle(
            color: p.muted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: avatars.map((a) {
            final selected = a == _avatar;
            return GestureDetector(
              onTap: () => setState(() => _avatar = a),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: selected ? p.surface : p.surfaceAlt,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? Brand.coral : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(a, style: const TextStyle(fontSize: 24)),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
          decoration: _decoration(p, l.nameLabel, l.nameHint),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _bio,
          maxLength: 90,
          decoration: _decoration(p, l.bioLabel, l.bioHint),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.line),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Brand.teal.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.public_rounded,
                  color: Brand.teal,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.timezoneAuto,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                    Text(
                      _timezone,
                      style: TextStyle(color: p.muted, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.verified_rounded, size: 18, color: Brand.teal),
            ],
          ),
        ),
      ],
    );
  }

  InputDecoration _decoration(Palette p, String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: p.surface,
      counterStyle: TextStyle(color: p.muted, fontSize: 10),
      labelStyle: TextStyle(color: p.muted, fontSize: 13),
      hintStyle: TextStyle(color: p.muted.withValues(alpha: 0.8), fontSize: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: p.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: p.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Brand.coral, width: 1.6),
      ),
    );
  }

  void _showPolicy(String title, String body) {
    showAppSheet(
      context,
      (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 6, 22, 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontSize: 21),
              ),
              const SizedBox(height: 12),
              Text(
                body,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.55,
                  color: Palette.of(ctx).ink.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 18),
              GradientButton(
                label: context.l10n.close,
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small pieces
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({required this.page, required this.total, this.onBack});
  final int page;
  final int total;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 20, 10),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: onBack == null
                    ? const Center(child: Text('🌉', style: TextStyle(fontSize: 22)))
                    : IconButton(
                        onPressed: onBack,
                        icon: const Icon(Icons.arrow_back_rounded, size: 20),
                        padding: EdgeInsets.zero,
                      ),
              ),
              const SizedBox(width: 4),
              Text(
                l.appName,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  letterSpacing: -0.2,
                ),
              ),
              const Spacer(),
              if (page > 0)
                Text(
                  l.stepOf(page, total),
                  style: TextStyle(
                    color: p.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: Stack(
              children: [
                Container(height: 4, color: p.line),
                AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  widthFactor: (page + 0.2) / 5.6,
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      gradient: p.heroGradient,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroOrbit extends StatelessWidget {
  const _HeroOrbit();

  @override
  Widget build(BuildContext context) {
    final words = [
      ('नमस्ते', -0.05, 0.0, Alignment.topLeft),
      ('Hello', 0.04, 0.0, Alignment.topRight),
      ('¡Hola!', -0.03, 0.0, Alignment.bottomLeft),
      ('こんにちは', 0.05, 0.0, Alignment.bottomRight),
    ];
    return SizedBox(
      height: 218,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 168,
            height: 168,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: Brand.gradientWarm,
              boxShadow: [
                BoxShadow(
                  color: Brand.coral.withValues(alpha: 0.32),
                  blurRadius: 40,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: const Center(
              child: Text('🌍', style: TextStyle(fontSize: 72)),
            ),
          ),
          for (final w in words)
            Align(
              alignment: w.$4,
              child: FractionalTranslation(
                translation: Offset(w.$2 * 6, w.$3),
                child: Transform.rotate(
                  angle: w.$2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Palette.of(context).surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Palette.of(context).line),
                      boxShadow: Palette.of(context).cardShadow,
                    ),
                    child: Text(
                      w.$1,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Palette.of(context).surface,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Palette.of(context).line),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.verified_user_rounded,
                      size: 13, color: Brand.teal),
                  const SizedBox(width: 5),
                  Text(
                    '18+ · 24 languages',
                    style: TextStyle(
                      color: Palette.of(context).muted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.checked,
    required this.text,
    required this.onTap,
  });
  final bool checked;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              gradient: checked ? p.heroGradient : null,
              color: checked ? null : p.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: checked ? Colors.transparent : p.muted.withValues(alpha: 0.5),
              ),
            ),
            child: checked
                ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                text,
                style: const TextStyle(fontSize: 12.8, height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguagePicker extends StatefulWidget {
  const _LanguagePicker({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onPick,
    required this.suggested,
  });

  final String title;
  final String subtitle;
  final String selected;
  final ValueChanged<String> onPick;
  final String suggested;

  @override
  State<_LanguagePicker> createState() => _LanguagePickerState();
}

class _LanguagePickerState extends State<_LanguagePicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = context.l10n;
    final list = kLanguages.where((lang) {
      if (_q.isEmpty) return true;
      final q = _q.toLowerCase();
      return lang.englishName.toLowerCase().contains(q) ||
          lang.nativeName.toLowerCase().contains(q) ||
          lang.code.contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 6, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontSize: 25,
                      height: 1.15,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.subtitle,
                style: TextStyle(color: p.muted, fontSize: 13.5, height: 1.45),
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (v) => setState(() => _q = v),
                decoration: InputDecoration(
                  hintText: l.search,
                  hintStyle: TextStyle(color: p.muted, fontSize: 13),
                  prefixIcon: Icon(Icons.search_rounded, size: 20, color: p.muted),
                  filled: true,
                  fillColor: p.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: p.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: p.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Brand.coral, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 7),
            itemBuilder: (context, i) {
              final lang = list[i];
              final selected = lang.code == widget.selected;
              return GestureDetector(
                onTap: () => widget.onPick(lang.code),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? p.surface : p.surface.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected ? Brand.coral : p.line,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(lang.flag, style: const TextStyle(fontSize: 23)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lang.nativeName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                            Text(
                              lang.englishName,
                              style: TextStyle(
                                color: p.muted,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (lang.rtl)
                        Pill(text: 'RTL', dense: true)
                      else if (selected)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: Brand.coral,
                          size: 21,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
