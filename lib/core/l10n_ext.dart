import 'package:flutter/material.dart';

import '../data/languages.dart';
import '../data/models.dart';
import '../l10n/generated/app_localizations.dart';

export '../l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  Locale get locale => Localizations.localeOf(this);
}

extension L10nLabels on AppLocalizations {
  String interest(String key) {
    switch (key) {
      case 'travel':
        return interestTravel;
      case 'music':
        return interestMusic;
      case 'movies':
        return interestMovies;
      case 'food':
        return interestFood;
      case 'sports':
        return interestSports;
      case 'books':
        return interestBooks;
      case 'gaming':
        return interestGaming;
      case 'art':
        return interestArt;
      case 'tech':
        return interestTech;
      case 'nature':
        return interestNature;
      case 'fashion':
        return interestFashion;
      case 'fitness':
        return interestFitness;
      case 'photography':
        return interestPhotography;
      case 'cooking':
        return interestCooking;
      case 'history':
        return interestHistory;
      case 'science':
        return interestScience;
      default:
        return key;
    }
  }

  String goal(String key) {
    switch (key) {
      case 'friends':
        return goalFriends;
      case 'travel':
        return goalTravel;
      case 'work':
        return goalWork;
      case 'culture':
        return goalCulture;
      case 'family':
        return goalFamily;
      default:
        return key;
    }
  }

  String level(CefrLevel level) {
    switch (level) {
      case CefrLevel.a1:
        return levelA1;
      case CefrLevel.a2:
        return levelA2;
      case CefrLevel.b1:
        return levelB1;
      case CefrLevel.b2:
        return levelB2;
      case CefrLevel.c1:
        return levelC1;
      case CefrLevel.c2:
        return levelC2;
    }
  }

}

/// The app's active [Locale] from the widget tree, for content that is not
/// part of the ARB files (demo profiles, topic cards, lessons).
Locale localeOf(BuildContext context) => Localizations.localeOf(context);

String langLabel(String code) => languageByCode(code).label;
