import 'models.dart';

class MatchFilters {
  const MatchFilters({
    this.onlineOnly = false,
    this.level,
    this.interest,
  });

  final bool onlineOnly;
  final CefrLevel? level;
  final String? interest;

  MatchFilters copyWith({
    bool? onlineOnly,
    CefrLevel? level,
    String? interest,
    bool clearLevel = false,
    bool clearInterest = false,
  }) {
    return MatchFilters(
      onlineOnly: onlineOnly ?? this.onlineOnly,
      level: clearLevel ? null : (level ?? this.level),
      interest: clearInterest ? null : (interest ?? this.interest),
    );
  }

  bool get isActive => onlineOnly || level != null || interest != null;
}

/// Ranks partners by language pair, level, shared interests, time zone and
/// whether they are online. This is deliberately simple and explainable.
List<MatchResult> rankPartners(
  UserProfile me,
  List<Partner> partners, {
  MatchFilters filters = const MatchFilters(),
}) {
  final myOffset = DateTime.now().timeZoneOffset.inMinutes;
  final results = <MatchResult>[];

  for (final p in partners) {
    if (filters.onlineOnly && !p.online) continue;
    if (filters.interest != null && !p.interests.contains(filters.interest)) {
      continue;
    }
    if (filters.level != null && (p.level.index - filters.level!.index).abs() > 1) {
      continue;
    }

    var score = 0;
    final reasons = <MatchReason>[];

    final perfectPair =
        p.nativeLang == me.learningLang && p.learningLang == me.nativeLang;
    if (perfectPair) {
      score += 45;
      reasons.add(MatchReason.pair);
    } else {
      if (p.nativeLang == me.learningLang) score += 26;
      if (p.learningLang == me.nativeLang) score += 14;
    }

    final overlap = p.interests.where(me.interests.contains).length;
    if (overlap > 0) {
      score += (overlap * 9).clamp(0, 27);
      reasons.add(MatchReason.interests);
    }

    final levelGap = (p.level.index - me.level.index).abs();
    if (levelGap == 0) {
      score += 18;
      reasons.add(MatchReason.level);
    } else if (levelGap == 1) {
      score += 11;
      reasons.add(MatchReason.level);
    } else {
      score += 3;
    }

    final tzGap = (p.utcOffsetMinutes - myOffset).abs();
    if (tzGap <= 180) {
      score += 12;
      reasons.add(MatchReason.timezone);
    } else if (tzGap <= 360) {
      score += 6;
    }

    if (p.online) score += 8;

    results.add(
      MatchResult(
        partner: p,
        score: score.clamp(0, 99),
        reasons: reasons,
      ),
    );
  }

  results.sort((a, b) {
    if (a.partner.online != b.partner.online) {
      return a.partner.online ? -1 : 1;
    }
    return b.score.compareTo(a.score);
  });
  return results;
}
