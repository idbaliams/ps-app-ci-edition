// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'IvoryPlay CI';

  @override
  String get unofficialTag => 'Application communautaire non officielle';

  @override
  String get unofficialDisclaimer =>
      'IvoryPlay CI est une application compagnon indépendante et non officielle conçue pour les joueurs console en Côte d\'Ivoire. Elle n\'est ni affiliée, ni approuvée par Sony Interactive Entertainment ou PlayStation.';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabGuides => 'Guides';

  @override
  String get tabStore => 'Prix CI';

  @override
  String get tabLibrary => 'Biblio';

  @override
  String get tabSearch => 'Chercher';

  @override
  String get consoleControlHub => 'Contrôle PS5';

  @override
  String get remotePlayNoticeTitle => 'Manette complète et diffusion d\'écran';

  @override
  String get remotePlayNoticeBody =>
      'Le contrôle complet et le streaming d\'écran PS5/PS4 utilisent une application dédiée (PS Remote Play, Chiaki-ng ou PXPlay) lancée en 1 clic depuis IvoryPlay CI.';

  @override
  String get wakeConsole => 'Allumer (Wake)';

  @override
  String get wakingConsole => 'Réveil...';

  @override
  String get scanWifi => 'Scanner Wi-Fi';

  @override
  String get scanning => 'Scan...';

  @override
  String get downloadToConsole => 'Télécharger sur console';

  @override
  String get officialWebLibrary => 'Bibliothèque Web officielle';

  @override
  String get remoteControlSub => 'Réveil Wi-Fi & Remote Play';

  @override
  String get trophiesTitle => 'Suivi des Trophées';

  @override
  String get localTrackerBadge => 'SUIVI LOCAL';

  @override
  String get myTrackedGames => 'Mes jeux récents';

  @override
  String get popularInCi => 'Populaires en Côte d\'Ivoire';

  @override
  String get viewAll => 'Voir tout';

  @override
  String get editProfile => 'Modifier le profil joueur';

  @override
  String get gamerTag => 'Pseudo joueur / Online ID';

  @override
  String get consoleModel => 'Modèle de console';

  @override
  String get storeRegion => 'Région du Store';

  @override
  String get cityCi => 'Ville (Côte d\'Ivoire)';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get language => 'Langue';

  @override
  String get pricesTitle => 'Prix Store · CI';

  @override
  String get pricesSubtitle => 'Prix estimés FR & US convertis en FCFA (XOF)';

  @override
  String lastUpdated(String date) {
    return 'Catalogue mis à jour : $date';
  }

  @override
  String get refreshCatalog => 'Actualiser';

  @override
  String get catAll => 'Tout';

  @override
  String get catGames => 'Jeux';

  @override
  String get catSubscriptions => 'Abonnements';

  @override
  String get catCards => 'Cartes Cadeaux';

  @override
  String get searchHint => 'Chercher jeux, cartes, guides...';

  @override
  String openOfficialStore(String region) {
    return 'Ouvrir le Store officiel ($region)';
  }

  @override
  String get statusPlaying => 'En cours';

  @override
  String get statusOwned => 'Possédé';

  @override
  String get statusCompleted => 'Terminé';

  @override
  String get statusWishlist => 'Souhaits';

  @override
  String get libraryTitle => 'Ma Bibliothèque';

  @override
  String get libraryEmpty =>
      'Aucun jeu dans cette section. Ajoutez des titres depuis Prix CI pour suivre vos heures et trophées.';

  @override
  String get browsePrices => 'Explorer Prix CI';

  @override
  String get guidesTitle => 'Guides & Actus Officielles';

  @override
  String get guidesSubtitle =>
      'Guides vérifiés pour les joueurs en Côte d\'Ivoire — sans fausses annonces.';

  @override
  String get officialPsBlog => 'Ouvrir le PlayStation Blog officiel';

  @override
  String get officialPsBlogSub =>
      'Lire les vraies annonces officielles et sorties du mois';

  @override
  String get readGuide => 'Lire le guide';

  @override
  String get done => 'Fermer';

  @override
  String get noConsoleFound => 'Aucune console détectée';

  @override
  String get scanPrompt =>
      'Connectez votre téléphone et votre PS5/PS4 au même Wi-Fi, puis appuyez sur Scanner Wi-Fi.';

  @override
  String get advancedSettingsTitle => 'Paramètres avancés (Optionnel)';

  @override
  String get advancedSettingsSub => 'IP manuelle & clé Wake chiffrée';

  @override
  String get advancedHexExplain =>
      'Certaines consoles demandent une clé Wake (16 caractères hex) pour sortir du mode repos en LAN. Les utilisateurs normaux peuvent laisser ce champ vide ; s\'il est saisi, il est chiffré localement via Android Keystore.';

  @override
  String get consoleIpLabel => 'Adresse IP console (ex : 192.168.1.45)';

  @override
  String get consoleNameLabel => 'Nom de la console (optionnel)';

  @override
  String get wakeCredLabel => 'Clé Wake chiffrée (hex optionnel)';

  @override
  String get saveConsole => 'Enregistrer';

  @override
  String get probeIp => 'Tester l\'IP';

  @override
  String get installedBadge => 'Installée';

  @override
  String get launchBtn => 'Ouvrir';

  @override
  String get getAppBtn => 'Installer';

  @override
  String get chiakiHelperTitle => 'Convertisseur Account ID Chiaki-ng (Base64)';

  @override
  String get chiakiHelperSub =>
      'Saisissez votre Account ID numérique pour obtenir le format Base64 demandé lors de l\'association PS5 dans Chiaki-ng.';

  @override
  String get numericIdLabel => 'Account ID numérique (optionnel)';

  @override
  String get copyBtn => 'Copier';

  @override
  String get copiedMsg => 'Copié dans le presse-papiers';

  @override
  String get setupChecklistTitle => 'Configuration PS5 (une seule fois)';

  @override
  String get step1 =>
      'Sur PS5 : Paramètres > Système > Lecture à distance > Activer la Lecture à distance.';

  @override
  String get step2 =>
      'Sur PS5 : Paramètres > Système > Gestion de l\'alimentation > Mode repos > Activer « Rester connecté à Internet » et « Autoriser l\'allumage de la PS5 depuis le réseau ».';

  @override
  String get step3 =>
      'Installez PS Remote Play (ou Chiaki-ng gratuit et open-source), puis appuyez sur Ouvrir ci-dessus pour le contrôle complet et l\'écran.';

  @override
  String get squadsTitle => 'Mes sessions & escouades';

  @override
  String get squadsEmpty =>
      'Créez votre propre note de session (jeu, ville, heure) et partagez-la avec vos amis en Côte d\'Ivoire.';

  @override
  String get newSquad => 'Nouvelle session';

  @override
  String get aboutTitle => 'À propos d\'IvoryPlay CI';

  @override
  String get securityNote =>
      'Confidentialité et sécurité : IvoryPlay CI ne demande jamais votre mot de passe PlayStation ni votre cookie NPSSO. Les paramètres sensibles sont chiffrés via Android Keystore et la sauvegarde cloud Android est désactivée.';
}
