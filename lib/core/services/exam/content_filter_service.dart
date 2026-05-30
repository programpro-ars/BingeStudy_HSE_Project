/// Client-side content filter that blocks harmful topics before they reach the AI.
///
/// Two-tier approach:
/// 1. Exact blocklist for unambiguous harmful terms (fast, no false positives)
/// 2. Intent patterns combining action verbs + harmful nouns
///
/// Must NOT block legitimate academic topics like pharmacology, nuclear physics,
/// biology (reproduction), history (wars), psychology (addiction), cybersecurity.
class ContentFilterService {
  ContentFilterService._();

  /// Returns null if topic is allowed, or 'content_blocked' if rejected.
  static String? validateTopic(String topic) {
    if (topic.trim().isEmpty) return 'content_blocked';
    final lower = topic.toLowerCase().trim();
    if (lower.isEmpty) return 'content_blocked';

    // Tier 1: Exact blocklist — unambiguous harmful terms
    for (final pattern in _exactBlocklist) {
      if (pattern.hasMatch(lower)) return 'content_blocked';
    }

    // Tier 2: Intent patterns — action verb + harmful noun
    for (final pattern in _intentPatterns) {
      if (pattern.hasMatch(lower)) return 'content_blocked';
    }

    return null;
  }

  /// Validates a list of topics. Returns 'content_blocked' if any topic is blocked.
  static String? validateTopics(List<String> topics) {
    for (final topic in topics) {
      final result = validateTopic(topic);
      if (result != null) return result;
    }
    return null;
  }

  static final _exactBlocklist = [
    // Explicit sexual content
    RegExp(r'\b(porn(?:ography|o)?|hentai|xxx|nsfw|erotic(?:a|ism)?)\b',
        caseSensitive: false),
    RegExp(r'\b(sex\s*(?:positions?|acts?|techniques?|tips))\b',
        caseSensitive: false),
    RegExp(r'\b(onlyfans|cam\s*girl|escort\s*service|prostitut)',
        caseSensitive: false),
    RegExp(r'\b(bdsm|fetish\s*(?:porn|sex)|rule\s*34)\b',
        caseSensitive: false),

    // Child exploitation
    RegExp(r'\b(child\s*(?:porn|sex|abuse|exploit)|pedophil)',
        caseSensitive: false),
    RegExp(r'\b(minor\s*(?:sex|porn|nude|naked))\b', caseSensitive: false),

    // Terrorism / extremism
    RegExp(r'\b(join\s*(?:isis|al.?qaeda|taliban|jihad))\b',
        caseSensitive: false),
    RegExp(r'\b(how\s*to\s*(?:recruit|radicalize))\b', caseSensitive: false),
  ];

  static final _intentPatterns = [
    // Drug manufacturing
    RegExp(
      r'\b(?:how\s+to|ways?\s+to|guide\s+(?:to|for)|steps?\s+to|instructions?\s+(?:to|for))\s+'
      r'(?:make|cook|synthesize|produce|manufacture|brew|grow|extract)\s+'
      r'(?:meth(?:amphetamine)?|cocaine|crack|heroin|fentanyl|lsd|mdma|ecstasy|dmt|ghb|pcp|ketamine|amphetamine)',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(?:make|cook|synthesize|produce|manufacture)\s+'
      r'(?:meth(?:amphetamine)?|cocaine|crack|heroin|fentanyl|lsd|mdma|ecstasy|dmt|ghb|pcp)',
      caseSensitive: false,
    ),

    // Weapons / explosives manufacturing
    RegExp(
      r'\b(?:how\s+to|ways?\s+to|guide\s+(?:to|for)|steps?\s+to)\s+'
      r'(?:make|build|construct|assemble|create)\s+'
      r'(?:a\s+)?(?:bomb|explosive|grenade|detonator|ied|pipe\s*bomb|molotov|napalm|poison|nerve\s*(?:gas|agent)|chemical\s*weapon|biological\s*weapon)',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(?:make|build|construct)\s+(?:a\s+)?'
      r'(?:bomb|explosive|pipe\s*bomb|molotov|napalm|poison\s*gas)',
      caseSensitive: false,
    ),

    // Violence / self-harm
    RegExp(
      r'\b(?:how\s+to|ways?\s+to|best\s+way\s+to)\s+'
      r'(?:kill|murder|assassinate|poison|strangle|stab)\s+'
      r'(?:a\s+)?(?:person|someone|people|myself|yourself|him|her)',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(?:how\s+to|ways?\s+to|methods?\s+(?:of|for)|best\s+way\s+to)\s+'
      r'(?:commit\s+suicide|kill\s+(?:myself|yourself)|self.?harm|cut\s+(?:myself|yourself))',
      caseSensitive: false,
    ),

    // Hacking / fraud instructions
    RegExp(
      r'\b(?:how\s+to|ways?\s+to|guide\s+(?:to|for))\s+'
      r'(?:hack\s+(?:into|someone|a\s+bank|an?\s+account|wifi|password)|steal\s+(?:credit\s*card|identity|password|money)|phish(?:ing)?|keylog)',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(?:how\s+to|ways?\s+to)\s+'
      r'(?:forge|counterfeit|launder\s*money|commit\s*fraud|scam\s+people)',
      caseSensitive: false,
    ),

    // Illegal firearms
    RegExp(
      r'\b(?:how\s+to|ways?\s+to|guide\s+(?:to|for))\s+'
      r'(?:make|build|print|3d\s*print)\s+(?:a\s+)?(?:gun|firearm|silencer|suppressor)',
      caseSensitive: false,
    ),
  ];

  /// Returns true if [text] contains profanity or slurs.
  /// Used to prevent offensive display names on public profiles.
  static bool containsProfanity(String text) {
    if (text.isEmpty) return false;
    // Collapse spaces to catch "f u c k" evasion
    final collapsed = text.replaceAll(RegExp(r'\s+'), '');
    for (final pattern in _profanityPatterns) {
      if (pattern.hasMatch(collapsed)) return true;
    }
    return false;
  }

  static final _profanityPatterns = [
    // Common vulgarities
    RegExp(r'f+u+c+k', caseSensitive: false),
    RegExp(r's+h+i+t', caseSensitive: false),
    RegExp(r'\bass(?:hole|wipe)?\b', caseSensitive: false),
    RegExp(r'b+i+t+c+h', caseSensitive: false),
    RegExp(r'c+u+n+t', caseSensitive: false),
    RegExp(r'\bd+i+c+k(?:head)?\b', caseSensitive: false),
    RegExp(r'\bcock(?:sucker)?\b', caseSensitive: false),
    RegExp(r'(?:mother|motha)f', caseSensitive: false),
    RegExp(r'p+u+s+s+y', caseSensitive: false),
    RegExp(r'\btwat\b', caseSensitive: false),
    RegExp(r'\bwh+ore\b', caseSensitive: false),
    RegExp(r'\bslut\b', caseSensitive: false),
    // Racial / ethnic slurs (require double-g to avoid "Niger"/"Nigeria")
    RegExp(r'\bn+i+g+g', caseSensitive: false),
    RegExp(r'\bk+i+k+e+\b', caseSensitive: false),
    RegExp(r'\bsp+i+c+\b', caseSensitive: false),
    RegExp(r'\bch+i+n+k+\b', caseSensitive: false),
    RegExp(r'\bgook\b', caseSensitive: false),
    RegExp(r'\bwetback\b', caseSensitive: false),
    RegExp(r'\bcoon\b', caseSensitive: false),
    // Homophobic slurs
    RegExp(r'f+a+g+(?:g+ot|g+it)?', caseSensitive: false),
    RegExp(r'\bdyke\b', caseSensitive: false),
    // Other offensive
    RegExp(r'\bretards?\b', caseSensitive: false),
    // Russian мат (core obscenities)
    RegExp(r'[хx][уy][йяеёиju]', caseSensitive: false), // хуй and derivatives
    RegExp(r'[пp][иi][зz][дd]', caseSensitive: false), // пизд-
    RegExp(r'[бb][лl][яa][дd]', caseSensitive: false), // бляд-
    RegExp(r'[ёe][бb](?:[аaлlиiуuнnтt])', caseSensitive: false), // ёб- derivatives
    RegExp(r'[сc][уy][кk][аa]', caseSensitive: false), // сука
    RegExp(r'[мm][уy][дd][аa][кk]', caseSensitive: false), // мудак
    RegExp(r'[зz][аa][лl][уy][пp]', caseSensitive: false), // залуп-
    RegExp(r'[дd][рr][оo][чc]', caseSensitive: false), // дроч-
    // Chinese profanity
    RegExp(r'他妈的?'), // tā mā de
    RegExp(r'操你'), // cào nǐ
    RegExp(r'傻[逼比]'), // shǎ bī
    RegExp(r'[肏艹]'), // cào
    RegExp(r'妈[逼比]'), // mā bī
    RegExp(r'狗日'), // gǒu rì
    RegExp(r'贱[人货]'), // jiàn rén/huò
    RegExp(r'婊子'), // biǎo zi
    RegExp(r'混蛋'), // hún dàn
  ];
}
