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
        hostName: j['hostName'] as String? ?? 'Console',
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

  factory StoreItem.fromJson(Map<String, dynamic> j) => StoreItem(
        id: j['id'] as String? ?? '',
        title: j['title'] as String? ?? '',
        publisher: j['publisher'] as String? ?? '',
        category: j['category'] as String? ?? 'game',
        platforms: List<String>.from(j['platforms'] as List? ?? const ['PS5']),
        genre: j['genre'] as String? ?? '',
        releaseYear: (j['releaseYear'] as num?)?.toInt() ?? 2025,
        priceEur: (j['priceEur'] as num?)?.toDouble() ?? 0,
        priceUsd: (j['priceUsd'] as num?)?.toDouble() ?? 0,
        priceXof: (j['priceXof'] as num?)?.toInt() ?? 0,
        discountPercent: (j['discountPercent'] as num?)?.toInt() ?? 0,
        rating: (j['rating'] as num?)?.toDouble() ?? 4.5,
        trophyCount: (j['trophyCount'] as num?)?.toInt() ?? 0,
        accentFrom: (j['accentFrom'] as num?)?.toInt() ?? 0xFFFF8200,
        accentTo: (j['accentTo'] as num?)?.toInt() ?? 0xFF009E60,
        badge: j['badge'] as String? ?? '',
        description: j['description'] as String? ?? '',
        popularInCI: j['popularInCI'] as bool? ?? false,
      );
}

class GuideArticle {
  final String id;
  final String tag;
  final String publishedAt;
  final int readMinutes;
  final int accentFrom;
  final int accentTo;
  final String titleEn;
  final String summaryEn;
  final String bodyEn;
  final String titleFr;
  final String summaryFr;
  final String bodyFr;

  const GuideArticle({
    required this.id,
    required this.tag,
    required this.publishedAt,
    required this.readMinutes,
    required this.accentFrom,
    required this.accentTo,
    required this.titleEn,
    required this.summaryEn,
    required this.bodyEn,
    required this.titleFr,
    required this.summaryFr,
    required this.bodyFr,
  });

  String titleFor(String langCode) => langCode == 'fr' ? titleFr : titleEn;
  String summaryFor(String langCode) => langCode == 'fr' ? summaryFr : summaryEn;
  String bodyFor(String langCode) => langCode == 'fr' ? bodyFr : bodyEn;

  factory GuideArticle.fromJson(Map<String, dynamic> j) => GuideArticle(
        id: j['id'] as String? ?? '',
        tag: j['tag'] as String? ?? 'Guide',
        publishedAt: j['publishedAt'] as String? ?? '',
        readMinutes: (j['readMinutes'] as num?)?.toInt() ?? 2,
        accentFrom: (j['accentFrom'] as num?)?.toInt() ?? 0xFFFF8200,
        accentTo: (j['accentTo'] as num?)?.toInt() ?? 0xFF009E60,
        titleEn: j['titleEn'] as String? ?? '',
        summaryEn: j['summaryEn'] as String? ?? '',
        bodyEn: j['bodyEn'] as String? ?? '',
        titleFr: j['titleFr'] as String? ?? (j['titleEn'] as String? ?? ''),
        summaryFr: j['summaryFr'] as String? ?? (j['summaryEn'] as String? ?? ''),
        bodyFr: j['bodyFr'] as String? ?? (j['bodyEn'] as String? ?? ''),
      );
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
        accentFrom: (j['accentFrom'] as num?)?.toInt() ?? 0xFFFF8200,
        accentTo: (j['accentTo'] as num?)?.toInt() ?? 0xFF009E60,
        updatedAt: j['updatedAt'] as String? ?? '',
      );
}

class SquadNote {
  final String id;
  final String title;
  final String gameTitle;
  final String platform;
  final String city;
  final String schedule;
  final String createdAt;

  const SquadNote({
    required this.id,
    required this.title,
    required this.gameTitle,
    required this.platform,
    required this.city,
    required this.schedule,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'gameTitle': gameTitle,
        'platform': platform,
        'city': city,
        'schedule': schedule,
        'createdAt': createdAt,
      };

  factory SquadNote.fromJson(Map<String, dynamic> j) => SquadNote(
        id: j['id'] as String? ?? '',
        title: j['title'] as String? ?? '',
        gameTitle: j['gameTitle'] as String? ?? '',
        platform: j['platform'] as String? ?? 'PS5',
        city: j['city'] as String? ?? 'Abidjan',
        schedule: j['schedule'] as String? ?? '',
        createdAt: j['createdAt'] as String? ?? '',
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
