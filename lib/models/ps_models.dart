class PsnAccountData {
  final String accountId;
  final String onlineId;
  final String avatarUrl;
  final String aboutMe;
  final bool isPlus;
  final int trophyLevel;
  final int progress;
  final int platinum;
  final int gold;
  final int silver;
  final int bronze;
  final String lastSyncedIso;
  final String npsso;
  final String accessToken;
  final String refreshToken;

  const PsnAccountData({
    required this.accountId,
    required this.onlineId,
    required this.avatarUrl,
    required this.aboutMe,
    required this.isPlus,
    required this.trophyLevel,
    required this.progress,
    required this.platinum,
    required this.gold,
    required this.silver,
    required this.bronze,
    required this.lastSyncedIso,
    required this.npsso,
    required this.accessToken,
    required this.refreshToken,
  });

  int get totalTrophies => platinum + gold + silver + bronze;

  Map<String, dynamic> toJson() => {
        'accountId': accountId,
        'onlineId': onlineId,
        'avatarUrl': avatarUrl,
        'aboutMe': aboutMe,
        'isPlus': isPlus,
        'trophyLevel': trophyLevel,
        'progress': progress,
        'platinum': platinum,
        'gold': gold,
        'silver': silver,
        'bronze': bronze,
        'lastSyncedIso': lastSyncedIso,
        'npsso': npsso,
        'accessToken': accessToken,
        'refreshToken': refreshToken,
      };

  factory PsnAccountData.fromJson(Map<String, dynamic> j) => PsnAccountData(
        accountId: j['accountId'] as String? ?? '',
        onlineId: j['onlineId'] as String? ?? 'PSN_Player',
        avatarUrl: j['avatarUrl'] as String? ?? '',
        aboutMe: j['aboutMe'] as String? ?? '',
        isPlus: j['isPlus'] as bool? ?? false,
        trophyLevel: (j['trophyLevel'] as num?)?.toInt() ?? 1,
        progress: (j['progress'] as num?)?.toInt() ?? 0,
        platinum: (j['platinum'] as num?)?.toInt() ?? 0,
        gold: (j['gold'] as num?)?.toInt() ?? 0,
        silver: (j['silver'] as num?)?.toInt() ?? 0,
        bronze: (j['bronze'] as num?)?.toInt() ?? 0,
        lastSyncedIso: j['lastSyncedIso'] as String? ?? '',
        npsso: j['npsso'] as String? ?? '',
        accessToken: j['accessToken'] as String? ?? '',
        refreshToken: j['refreshToken'] as String? ?? '',
      );
}

class PsnTrophyTitle {
  final String npCommunicationId;
  final String titleName;
  final String platform;
  final String iconUrl;
  final int progress;
  final int earnedPlatinum;
  final int earnedGold;
  final int earnedSilver;
  final int earnedBronze;
  final int definedTotal;
  final String lastUpdated;

  const PsnTrophyTitle({
    required this.npCommunicationId,
    required this.titleName,
    required this.platform,
    required this.iconUrl,
    required this.progress,
    required this.earnedPlatinum,
    required this.earnedGold,
    required this.earnedSilver,
    required this.earnedBronze,
    required this.definedTotal,
    required this.lastUpdated,
  });

  int get earnedTotal =>
      earnedPlatinum + earnedGold + earnedSilver + earnedBronze;

  Map<String, dynamic> toJson() => {
        'npCommunicationId': npCommunicationId,
        'titleName': titleName,
        'platform': platform,
        'iconUrl': iconUrl,
        'progress': progress,
        'earnedPlatinum': earnedPlatinum,
        'earnedGold': earnedGold,
        'earnedSilver': earnedSilver,
        'earnedBronze': earnedBronze,
        'definedTotal': definedTotal,
        'lastUpdated': lastUpdated,
      };

  factory PsnTrophyTitle.fromJson(Map<String, dynamic> j) => PsnTrophyTitle(
        npCommunicationId: j['npCommunicationId'] as String? ?? '',
        titleName: j['titleName'] as String? ?? 'Unknown Game',
        platform: j['platform'] as String? ?? 'PS5',
        iconUrl: j['iconUrl'] as String? ?? '',
        progress: (j['progress'] as num?)?.toInt() ?? 0,
        earnedPlatinum: (j['earnedPlatinum'] as num?)?.toInt() ?? 0,
        earnedGold: (j['earnedGold'] as num?)?.toInt() ?? 0,
        earnedSilver: (j['earnedSilver'] as num?)?.toInt() ?? 0,
        earnedBronze: (j['earnedBronze'] as num?)?.toInt() ?? 0,
        definedTotal: (j['definedTotal'] as num?)?.toInt() ?? 0,
        lastUpdated: j['lastUpdated'] as String? ?? '',
      );
}

class PsnFriend {
  final String accountId;
  final String onlineId;
  final String avatarUrl;
  final bool isPlus;
  final String onlineStatus; // online | offline
  final String currentGame;
  final String platform;

  const PsnFriend({
    required this.accountId,
    required this.onlineId,
    required this.avatarUrl,
    required this.isPlus,
    required this.onlineStatus,
    required this.currentGame,
    required this.platform,
  });

  bool get isOnline => onlineStatus.toLowerCase() == 'online';

  Map<String, dynamic> toJson() => {
        'accountId': accountId,
        'onlineId': onlineId,
        'avatarUrl': avatarUrl,
        'isPlus': isPlus,
        'onlineStatus': onlineStatus,
        'currentGame': currentGame,
        'platform': platform,
      };

  factory PsnFriend.fromJson(Map<String, dynamic> j) => PsnFriend(
        accountId: j['accountId'] as String? ?? '',
        onlineId: j['onlineId'] as String? ?? 'Player',
        avatarUrl: j['avatarUrl'] as String? ?? '',
        isPlus: j['isPlus'] as bool? ?? false,
        onlineStatus: j['onlineStatus'] as String? ?? 'offline',
        currentGame: j['currentGame'] as String? ?? '',
        platform: j['platform'] as String? ?? '',
      );
}

class DiscoveredConsole {
  final String ip;
  final String hostId;
  final String hostName;
  final String hostType; // PS5 or PS4
  final int statusCode; // 200 awake, 620 standby
  final String statusText;
  final String runningAppName;
  final String runningAppTitleId;
  final String systemVersion;
  final int port; // 9302 PS5, 987 PS4
  final String lastSeenIso;

  const DiscoveredConsole({
    required this.ip,
    required this.hostId,
    required this.hostName,
    required this.hostType,
    required this.statusCode,
    required this.statusText,
    required this.runningAppName,
    required this.runningAppTitleId,
    required this.systemVersion,
    required this.port,
    required this.lastSeenIso,
  });

  bool get isAwake => statusCode == 200;
  bool get isStandby => statusCode == 620;
  bool get isPs5 => hostType.toUpperCase().contains('PS5') || port == 9302;

  Map<String, dynamic> toJson() => {
        'ip': ip,
        'hostId': hostId,
        'hostName': hostName,
        'hostType': hostType,
        'statusCode': statusCode,
        'statusText': statusText,
        'runningAppName': runningAppName,
        'runningAppTitleId': runningAppTitleId,
        'systemVersion': systemVersion,
        'port': port,
        'lastSeenIso': lastSeenIso,
      };

  factory DiscoveredConsole.fromJson(Map<String, dynamic> j) =>
      DiscoveredConsole(
        ip: j['ip'] as String? ?? '',
        hostId: j['hostId'] as String? ?? '',
        hostName: j['hostName'] as String? ?? 'PlayStation Console',
        hostType: j['hostType'] as String? ?? 'PS5',
        statusCode: (j['statusCode'] as num?)?.toInt() ?? 620,
        statusText: j['statusText'] as String? ?? 'Standby',
        runningAppName: j['runningAppName'] as String? ?? '',
        runningAppTitleId: j['runningAppTitleId'] as String? ?? '',
        systemVersion: j['systemVersion'] as String? ?? '',
        port: (j['port'] as num?)?.toInt() ?? 9302,
        lastSeenIso: j['lastSeenIso'] as String? ?? '',
      );
}

class StoreItem {
  final String id;
  final String title;
  final String publisher;
  final String category; // game | psplus | card
  final List<String> platforms;
  final String genre;
  final int releaseYear;
  final double priceEur;
  final double priceUsd;
  final int priceXof;
  final int discountPercent;
  final double rating;
  final int trophyCount;
  final int accentFrom;
  final int accentTo;
  final String badge;
  final String description;
  final bool popularInCI;

  const StoreItem({
    required this.id,
    required this.title,
    required this.publisher,
    required this.category,
    required this.platforms,
    required this.genre,
    required this.releaseYear,
    required this.priceEur,
    required this.priceUsd,
    required this.priceXof,
    required this.discountPercent,
    required this.rating,
    required this.trophyCount,
    required this.accentFrom,
    required this.accentTo,
    required this.badge,
    required this.description,
    required this.popularInCI,
  });

  int get finalXof {
    if (priceXof <= 0) return 0;
    if (discountPercent <= 0) return priceXof;
    return (((priceXof * (100 - discountPercent)) / 100) / 50).round() * 50;
  }

  double get finalEur {
    if (priceEur <= 0) return 0;
    if (discountPercent <= 0) return priceEur;
    return double.parse(
      ((priceEur * (100 - discountPercent)) / 100).toStringAsFixed(2),
    );
  }

  double get finalUsd {
    if (priceUsd <= 0) return 0;
    if (discountPercent <= 0) return priceUsd;
    return double.parse(
      ((priceUsd * (100 - discountPercent)) / 100).toStringAsFixed(2),
    );
  }
}

class NewsArticle {
  final String id;
  final String title;
  final String summary;
  final String body;
  final String tag;
  final String publishedAt;
  final int readMinutes;
  final int accentFrom;
  final int accentTo;

  const NewsArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.body,
    required this.tag,
    required this.publishedAt,
    required this.readMinutes,
    required this.accentFrom,
    required this.accentTo,
  });
}

class LocalLibraryGame {
  final String id;
  final String title;
  final String platform; // PS5 | PS4
  final String status; // playing | owned | completed | wishlist
  final int hoursPlayed;
  final int trophiesEarned;
  final int trophiesTotal;
  final bool platinum;
  final int rating;
  final int accentFrom;
  final int accentTo;
  final String updatedAt;

  const LocalLibraryGame({
    required this.id,
    required this.title,
    required this.platform,
    required this.status,
    required this.hoursPlayed,
    required this.trophiesEarned,
    required this.trophiesTotal,
    required this.platinum,
    required this.rating,
    required this.accentFrom,
    required this.accentTo,
    required this.updatedAt,
  });

  int get progressPercent => trophiesTotal > 0
      ? ((trophiesEarned / trophiesTotal) * 100).round().clamp(0, 100)
      : 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'platform': platform,
        'status': status,
        'hoursPlayed': hoursPlayed,
        'trophiesEarned': trophiesEarned,
        'trophiesTotal': trophiesTotal,
        'platinum': platinum,
        'rating': rating,
        'accentFrom': accentFrom,
        'accentTo': accentTo,
        'updatedAt': updatedAt,
      };

  factory LocalLibraryGame.fromJson(Map<String, dynamic> j) => LocalLibraryGame(
        id: j['id'] as String? ?? '',
        title: j['title'] as String? ?? '',
        platform: j['platform'] as String? ?? 'PS5',
        status: j['status'] as String? ?? 'owned',
        hoursPlayed: (j['hoursPlayed'] as num?)?.toInt() ?? 0,
        trophiesEarned: (j['trophiesEarned'] as num?)?.toInt() ?? 0,
        trophiesTotal: (j['trophiesTotal'] as num?)?.toInt() ?? 0,
        platinum: j['platinum'] as bool? ?? false,
        rating: (j['rating'] as num?)?.toInt() ?? 5,
        accentFrom: (j['accentFrom'] as num?)?.toInt() ?? 0xFF0070D1,
        accentTo: (j['accentTo'] as num?)?.toInt() ?? 0xFF0A0E17,
        updatedAt: j['updatedAt'] as String? ?? '',
      );
}

class CiParty {
  final String id;
  final String title;
  final String gameTitle;
  final String hostPsnId;
  final String platform;
  final String city;
  final int maxPlayers;
  final bool micRequired;
  final List<String> members;
  final String createdAt;

  const CiParty({
    required this.id,
    required this.title,
    required this.gameTitle,
    required this.hostPsnId,
    required this.platform,
    required this.city,
    required this.maxPlayers,
    required this.micRequired,
    required this.members,
    required this.createdAt,
  });

  CiParty copyWith({List<String>? members}) => CiParty(
        id: id,
        title: title,
        gameTitle: gameTitle,
        hostPsnId: hostPsnId,
        platform: platform,
        city: city,
        maxPlayers: maxPlayers,
        micRequired: micRequired,
        members: members ?? this.members,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'gameTitle': gameTitle,
        'hostPsnId': hostPsnId,
        'platform': platform,
        'city': city,
        'maxPlayers': maxPlayers,
        'micRequired': micRequired,
        'members': members,
        'createdAt': createdAt,
      };

  factory CiParty.fromJson(Map<String, dynamic> j) => CiParty(
        id: j['id'] as String? ?? '',
        title: j['title'] as String? ?? '',
        gameTitle: j['gameTitle'] as String? ?? '',
        hostPsnId: j['hostPsnId'] as String? ?? '',
        platform: j['platform'] as String? ?? 'PS5',
        city: j['city'] as String? ?? 'Abidjan',
        maxPlayers: (j['maxPlayers'] as num?)?.toInt() ?? 4,
        micRequired: j['micRequired'] as bool? ?? true,
        members: List<String>.from(j['members'] as List? ?? const []),
        createdAt: j['createdAt'] as String? ?? '',
      );
}

class PartyChatMessage {
  final String id;
  final String sender;
  final String text;
  final String timeLabel;
  final bool isMine;

  const PartyChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timeLabel,
    required this.isMine,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'sender': sender,
        'text': text,
        'timeLabel': timeLabel,
        'isMine': isMine,
      };

  factory PartyChatMessage.fromJson(Map<String, dynamic> j) => PartyChatMessage(
        id: j['id'] as String? ?? '',
        sender: j['sender'] as String? ?? 'Player',
        text: j['text'] as String? ?? '',
        timeLabel: j['timeLabel'] as String? ?? '',
        isMine: j['isMine'] as bool? ?? false,
      );
}

String formatFcfa(int amount) {
  if (amount <= 0) return 'Free';
  final digits = amount.toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buf.write(',');
    }
    buf.write(digits[i]);
  }
  return '${buf.toString()} FCFA';
}
