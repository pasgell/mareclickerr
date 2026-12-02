import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maré de Pérolas Clicker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const GameScreen(),
    );
  }
}

// ───────────────────────── MODELOS ─────────────────────────

class Upgrade {
  final String name;
  final String description;
  final String emoji;
  final int baseCost;
  final double growth;
  final int clickBonus;
  final int autoBonus;
  final int critBonus;
  final double critPower;
  final int bubbleBonus;
  final int? maxLevel;
  int level;

  Upgrade({
    required this.name,
    required this.description,
    required this.emoji,
    required this.baseCost,
    this.growth = 1.15,
    this.clickBonus = 0,
    this.autoBonus = 0,
    this.critBonus = 0,
    this.critPower = 0,
    this.bubbleBonus = 0,
    this.maxLevel,
    this.level = 0,
  });

  int get currentCost => (baseCost * math.pow(growth, level)).round();
  bool get isMaxed => maxLevel != null && level >= maxLevel!;
}

class _Plan {
  final int qty;
  final int cost;
  const _Plan(this.qty, this.cost);
}

class Stage {
  final String name;
  final String emoji;
  final int threshold;
  const Stage(this.name, this.emoji, this.threshold);
}

const List<Stage> kStages = [
  Stage('Concha com Pérola', '🐚', 0),
  Stage('Camarão Esperto', '🦐', 200),
  Stage('Caranguejo Valente', '🦀', 800),
  Stage('Lagosta Guerreira', '🦞', 3000),
  Stage('Peixinho Curioso', '🐟', 10000),
  Stage('Peixe Tropical', '🐠', 30000),
  Stage('Baiacu Inflado', '🐡', 90000),
  Stage('Tartaruga Sábia', '🐢', 270000),
  Stage('Polvo Estrategista', '🐙', 800000),
  Stage('Lula Gigante', '🦑', 2400000),
  Stage('Foca Brincalhona', '🦭', 7000000),
  Stage('Pinguim Mergulhador', '🐧', 20000000),
  Stage('Golfinho Sábio', '🐬', 60000000),
  Stage('Tubarão Veloz', '🦈', 180000000),
  Stage('Crocodilo-Marinho', '🐊', 500000000),
  Stage('Baleia Azul', '🐳', 1500000000),
  Stage('Baleia Colossal', '🐋', 4500000000),
  Stage('Sereia Encantada', '🧜', 13000000000),
  Stage('Rei Poseidon', '🔱', 40000000000),
  Stage('Leviatã Ancestral', '🐉', 120000000000),
  Stage('Espírito da Maré', '🌊', 360000000000),
  Stage('Dragão Abissal', '🐲', 1000000000000),
  Stage('Entidade do Abismo', '🌌', 5000000000000),
  Stage('Deus dos Oceanos', '👑', 25000000000000),
];

class BoostItem {
  final String name;
  final String emoji;
  final int baseCost;
  final int multiplier;
  final int seconds;
  const BoostItem({
    required this.name,
    required this.emoji,
    required this.baseCost,
    required this.multiplier,
    required this.seconds,
  });
  String get description => 'Pérolas x$multiplier por ${seconds}s';
}

const List<BoostItem> kBoosts = [
  BoostItem(
      name: 'Bolha Sortuda',
      emoji: '🫧',
      baseCost: 300,
      multiplier: 2,
      seconds: 30),
  BoostItem(
      name: 'Maré Dourada',
      emoji: '🌊',
      baseCost: 1200,
      multiplier: 3,
      seconds: 30),
  BoostItem(
      name: 'Super Maré',
      emoji: '🌀',
      baseCost: 2500,
      multiplier: 5,
      seconds: 20),
  BoostItem(
      name: 'Tsunami',
      emoji: '🌪️',
      baseCost: 10000,
      multiplier: 10,
      seconds: 15),
];

class ChestItem {
  final String name;
  final String emoji;
  final int baseCost;
  final int flat;
  final int autoSeconds;
  const ChestItem({
    required this.name,
    required this.emoji,
    required this.baseCost,
    required this.flat,
    required this.autoSeconds,
  });
}

const List<ChestItem> kChests = [
  ChestItem(
      name: 'Baú de Madeira',
      emoji: '🧰',
      baseCost: 500,
      flat: 800,
      autoSeconds: 30),
  ChestItem(
      name: 'Baú Dourado',
      emoji: '👑',
      baseCost: 5000,
      flat: 9000,
      autoSeconds: 120),
  ChestItem(
      name: 'Baú Abissal',
      emoji: '🏴‍☠️',
      baseCost: 50000,
      flat: 90000,
      autoSeconds: 600),
];

class OceanTheme {
  final String name;
  final String emoji;
  final int cost;
  final Color bgTop;
  final Color bgBottom;
  final Color header;
  final Color accent;
  final Color accentDark;
  final List<String> decor;
  const OceanTheme({
    required this.name,
    required this.emoji,
    required this.cost,
    required this.bgTop,
    required this.bgBottom,
    required this.header,
    required this.accent,
    required this.accentDark,
    required this.decor,
  });
}

const List<OceanTheme> kThemes = [
  OceanTheme(
    name: 'Oceano Raso',
    emoji: '🏖️',
    cost: 0,
    bgTop: Color(0xFFE1F5FE),
    bgBottom: Color(0xFF81D4FA),
    header: Color(0xFFB3E5FC),
    accent: Color(0xFF0288D1),
    accentDark: Color(0xFF01579B),
    decor: ['🫧', '🐚', '🌊', '🫧', '🐟'],
  ),
  OceanTheme(
    name: 'Recife de Coral',
    emoji: '🪸',
    cost: 800,
    bgTop: Color(0xFFFFEBEE),
    bgBottom: Color(0xFFFFAB91),
    header: Color(0xFFFFCDD2),
    accent: Color(0xFFF4511E),
    accentDark: Color(0xFFBF360C),
    decor: ['🪸', '🐠', '🫧', '🦀', '🐡'],
  ),
  OceanTheme(
    name: 'Lagoa Esmeralda',
    emoji: '🌴',
    cost: 1500,
    bgTop: Color(0xFFE0F7FA),
    bgBottom: Color(0xFF80CBC4),
    header: Color(0xFFB2DFDB),
    accent: Color(0xFF00897B),
    accentDark: Color(0xFF004D40),
    decor: ['🌴', '🐢', '🌿', '🫧', '🦜'],
  ),
  OceanTheme(
    name: 'Pôr do Sol',
    emoji: '🌅',
    cost: 3000,
    bgTop: Color(0xFFFFE0B2),
    bgBottom: Color(0xFFF48FB1),
    header: Color(0xFFFFCCBC),
    accent: Color(0xFFEF6C00),
    accentDark: Color(0xFF8D3B00),
    decor: ['🌅', '⛵', '🦀', '🐚', '🕊️'],
  ),
  OceanTheme(
    name: 'Selva de Algas',
    emoji: '🌿',
    cost: 4500,
    bgTop: Color(0xFFF1F8E9),
    bgBottom: Color(0xFFAED581),
    header: Color(0xFFC5E1A5),
    accent: Color(0xFF558B2F),
    accentDark: Color(0xFF1B5E20),
    decor: ['🌿', '🐸', '🐢', '🫧', '🪷'],
  ),
  OceanTheme(
    name: 'Fundo do Abismo',
    emoji: '🌌',
    cost: 7000,
    bgTop: Color(0xFFB39DDB),
    bgBottom: Color(0xFF5E35B1),
    header: Color(0xFFD1C4E9),
    accent: Color(0xFF5E35B1),
    accentDark: Color(0xFF311B92),
    decor: ['🦑', '🐙', '✨', '🫧', '🦈'],
  ),
  OceanTheme(
    name: 'Mundo Gelado',
    emoji: '🧊',
    cost: 12000,
    bgTop: Color(0xFFECEFF1),
    bgBottom: Color(0xFF90A4AE),
    header: Color(0xFFCFD8DC),
    accent: Color(0xFF455A64),
    accentDark: Color(0xFF263238),
    decor: ['🧊', '🐧', '❄️', '🐋', '🦭'],
  ),
  OceanTheme(
    name: 'Atlântida',
    emoji: '🔱',
    cost: 25000,
    bgTop: Color(0xFFFFF8E1),
    bgBottom: Color(0xFFFFD54F),
    header: Color(0xFFFFECB3),
    accent: Color(0xFFE65100),
    accentDark: Color(0xFF6D3000),
    decor: ['🔱', '🏛️', '🐬', '✨', '👑'],
  ),
  OceanTheme(
    name: 'Tempestade',
    emoji: '⛈️',
    cost: 80000,
    bgTop: Color(0xFF90A4AE),
    bgBottom: Color(0xFF37474F),
    header: Color(0xFFB0BEC5),
    accent: Color(0xFF37474F),
    accentDark: Color(0xFF102027),
    decor: ['⛈️', '🌊', '⚡', '🐋', '🌀'],
  ),
  OceanTheme(
    name: 'Galáxia Marinha',
    emoji: '🌠',
    cost: 300000,
    bgTop: Color(0xFF7986CB),
    bgBottom: Color(0xFF1A237E),
    header: Color(0xFFC5CAE9),
    accent: Color(0xFF303F9F),
    accentDark: Color(0xFF1A237E),
    decor: ['🌠', '🪐', '✨', '🐋', '🌌'],
  ),
];

// ───────────── PESCA ─────────────

enum FishPhase { idle, waiting, bite, reeling, result }

class Fish {
  final String id;
  final String name;
  final String emoji;
  final int rarity; // -1 lixo, 0 comum ... 4 lendário
  final int hits; // acertos necessários
  final int cursorMs; // velocidade do cursor (menor = mais rápido)
  final int seconds; // recompensa em segundos de renda
  final int minReward;
  final double weight;
  const Fish({
    required this.id,
    required this.name,
    required this.emoji,
    required this.rarity,
    required this.hits,
    required this.cursorMs,
    required this.seconds,
    required this.minReward,
    required this.weight,
  });
}

const List<Fish> kFish = [
  Fish(
      id: 'sardinha',
      name: 'Sardinha Prateada',
      emoji: '🐟',
      rarity: 0,
      hits: 1,
      cursorMs: 1400,
      seconds: 8,
      minReward: 20,
      weight: 30),
  Fish(
      id: 'palhaco',
      name: 'Peixe-Palhaço',
      emoji: '🐠',
      rarity: 0,
      hits: 1,
      cursorMs: 1300,
      seconds: 10,
      minReward: 30,
      weight: 28),
  Fish(
      id: 'baiacu',
      name: 'Baiacu Teimoso',
      emoji: '🐡',
      rarity: 1,
      hits: 2,
      cursorMs: 1100,
      seconds: 20,
      minReward: 80,
      weight: 14),
  Fish(
      id: 'lagosta',
      name: 'Lagosta Mal-Humorada',
      emoji: '🦞',
      rarity: 1,
      hits: 2,
      cursorMs: 1100,
      seconds: 25,
      minReward: 100,
      weight: 12),
  Fish(
      id: 'bau',
      name: 'Baú Afundado',
      emoji: '🧰',
      rarity: 2,
      hits: 2,
      cursorMs: 1000,
      seconds: 90,
      minReward: 500,
      weight: 3),
  Fish(
      id: 'lula',
      name: 'Lula Misteriosa',
      emoji: '🦑',
      rarity: 2,
      hits: 3,
      cursorMs: 950,
      seconds: 60,
      minReward: 300,
      weight: 6),
  Fish(
      id: 'polvo',
      name: 'Polvo Ninja',
      emoji: '🐙',
      rarity: 2,
      hits: 3,
      cursorMs: 900,
      seconds: 70,
      minReward: 350,
      weight: 6),
  Fish(
      id: 'tubarao',
      name: 'Tubarão Rabugento',
      emoji: '🦈',
      rarity: 3,
      hits: 4,
      cursorMs: 800,
      seconds: 150,
      minReward: 1000,
      weight: 3),
  Fish(
      id: 'tartaruga',
      name: 'Tartaruga Anciã',
      emoji: '🐢',
      rarity: 3,
      hits: 3,
      cursorMs: 1000,
      seconds: 180,
      minReward: 1200,
      weight: 2.5),
  Fish(
      id: 'baleia',
      name: 'Baleia Cantora',
      emoji: '🐋',
      rarity: 3,
      hits: 5,
      cursorMs: 750,
      seconds: 300,
      minReward: 2500,
      weight: 1.5),
  Fish(
      id: 'sereia',
      name: 'Sereia Encantada',
      emoji: '🧜',
      rarity: 4,
      hits: 5,
      cursorMs: 650,
      seconds: 600,
      minReward: 5000,
      weight: 1),
  Fish(
      id: 'dragao',
      name: 'Dragão-Marinho',
      emoji: '🐉',
      rarity: 4,
      hits: 6,
      cursorMs: 600,
      seconds: 1200,
      minReward: 12000,
      weight: 0.6),
  Fish(
      id: 'bota',
      name: 'Bota Velha',
      emoji: '🥾',
      rarity: -1,
      hits: 1,
      cursorMs: 1500,
      seconds: 0,
      minReward: 5,
      weight: 6),
  Fish(
      id: 'lata',
      name: 'Lata Enferrujada',
      emoji: '🥫',
      rarity: -1,
      hits: 1,
      cursorMs: 1500,
      seconds: 0,
      minReward: 5,
      weight: 4),
];

const List<String> kRarityNames = [
  'Comum',
  'Incomum',
  'Raro',
  'Épico',
  'Lendário'
];
const List<Color> kRarityColors = [
  Color(0xFF78909C),
  Color(0xFF43A047),
  Color(0xFF1E88E5),
  Color(0xFF8E24AA),
  Color(0xFFFFB300),
];

String rarityName(int r) => r < 0 ? 'Lixo' : kRarityNames[r];
Color rarityColor(int r) => r < 0 ? const Color(0xFF795548) : kRarityColors[r];

const int _wormsMax = 10;
const int _wormsRegenSeconds = 20;
const int _rodMaxLevel = 10;

// ───────────── CONQUISTAS / EXTRAS ─────────────

class Achievement {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final bool Function() test;
  Achievement(this.id, this.name, this.description, this.emoji, this.test);
}

class _FloatingText {
  final int id;
  final String text;
  final Offset pos;
  final bool crit;
  _FloatingText(this.id, this.text, this.pos, this.crit);
}

class _Bonus {
  final String emoji;
  final double fx;
  final double fy;
  final DateTime expires;
  _Bonus(this.emoji, this.fx, this.fy, this.expires);
}

class _Slot {
  final double x;
  final double y;
  final double size;
  final int speed;
  final double phase;
  const _Slot(this.x, this.y, this.size, this.speed, this.phase);
}

const List<_Slot> _slots = [
  _Slot(0.06, 0.08, 34, 1, 0.0),
  _Slot(0.78, 0.10, 28, 2, 1.0),
  _Slot(0.42, 0.28, 40, 1, 2.0),
  _Slot(0.12, 0.36, 30, 3, 3.0),
  _Slot(0.84, 0.40, 36, 2, 4.0),
  _Slot(0.28, 0.52, 26, 4, 5.0),
  _Slot(0.64, 0.58, 32, 1, 0.5),
  _Slot(0.05, 0.68, 38, 2, 1.5),
  _Slot(0.88, 0.74, 30, 3, 2.5),
  _Slot(0.50, 0.84, 34, 1, 3.5),
];

const String _saveKey = 'mare_perolas_save_v1';
const int _rebirthBase = 200000;

// ───────────────────────── TELA ─────────────────────────

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final math.Random _rng = math.Random();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool _loaded = false;
  bool _soundOn = true;

  // vida atual
  int _perolas = 0;
  int _totalEarned = 0;
  int _stageIndex = 0;

  // permanente
  int _lifetimeEarned = 0;
  int _totalClicks = 0;
  int _critCount = 0;
  int _bonusCollected = 0;
  int _upgradesBought = 0;
  int _blackPearls = 0;
  int _rebirths = 0;
  int _bestStage = 0;
  final Set<String> _unlocked = {};
  final Set<int> _ownedThemes = {0};
  int _themeIndex = 0;
  int _dailyStreak = 0;
  int _lastDailyDay = 0;

  // pesca (permanente)
  final Map<String, int> _caught = {};
  int _rodLevel = 0;
  int _worms = _wormsMax;
  int _baits = 0;
  bool _useBait = false;
  int _wormSec = 0;

  // derivados
  int _clickPower = 1;
  int _autoPerSecond = 0;
  int _critBonusTotal = 0;
  double _critPowerTotal = 0;
  int _bubbleLevels = 0;

  // boost
  int _boostMult = 1;
  DateTime? _boostEnd;

  // UI
  int _buyMode = 1; // 1, 10 ou -1 (máx)
  final List<_FloatingText> _floats = [];
  int _floatId = 0;
  _Bonus? _bonus;
  int _bonusCountdown = 15;

  // estado da pescaria (sessão)
  bool _fishingOpen = false;
  int _fishTab = 0;
  FishPhase _fishPhase = FishPhase.idle;
  Fish? _hooked;
  Fish? _resultFish;
  String _resultMsg = '';
  int _resultReward = 0;
  bool _resultNew = false;
  bool _baitInUse = false;
  int _hits = 0;
  int _need = 1;
  int _lives = 3;
  double _zoneStart = 0.4;
  double _zoneW = 0.25;
  Timer? _fishTimer;

  // save / offline
  int _saveCounter = 0;
  DateTime? _pausedAt;

  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  late AnimationController _bgCtrl;
  late AnimationController _cursorCtrl;
  late TabController _panelCtrl;
  Timer? _autoTimer;

  final List<Upgrade> _upgrades = [
    // ---- cliques ----
    Upgrade(
        name: 'Toque de Coral',
        description: '+1 Pérola por clique',
        emoji: '🪸',
        baseCost: 15,
        clickBonus: 1),
    Upgrade(
        name: 'Pinça de Caranguejo',
        description: '+3 Pérolas por clique',
        emoji: '🦀',
        baseCost: 120,
        clickBonus: 3),
    Upgrade(
        name: 'Cardume de Peixes',
        description: '+8 Pérolas por clique',
        emoji: '🐟',
        baseCost: 700,
        clickBonus: 8),
    Upgrade(
        name: 'Tridente de Netuno',
        description: '+40 Pérolas por clique',
        emoji: '🔱',
        baseCost: 4000,
        clickBonus: 40),
    Upgrade(
        name: 'Pérola Gigante',
        description: '+200 Pérolas por clique',
        emoji: '💎',
        baseCost: 25000,
        clickBonus: 200),
    Upgrade(
        name: 'Estrela Cadente',
        description: '+1.000 Pérolas por clique',
        emoji: '🌠',
        baseCost: 150000,
        clickBonus: 1000),
    Upgrade(
        name: 'Âncora de Ouro',
        description: '+5.000 Pérolas por clique',
        emoji: '⚓',
        baseCost: 1000000,
        clickBonus: 5000),
    Upgrade(
        name: 'Chuva de Pérolas',
        description: '+25.000 Pérolas por clique',
        emoji: '🌧️',
        baseCost: 8000000,
        clickBonus: 25000),
    // ---- renda automática ----
    Upgrade(
        name: 'Camarão Ajudante',
        description: '+1 Pérola por segundo',
        emoji: '🦐',
        baseCost: 50,
        autoBonus: 1),
    Upgrade(
        name: 'Estrela-do-Mar',
        description: '+4 Pérolas por segundo',
        emoji: '⭐',
        baseCost: 300,
        autoBonus: 4),
    Upgrade(
        name: 'Polvo Estrategista',
        description: '+15 Pérolas por segundo',
        emoji: '🐙',
        baseCost: 1500,
        autoBonus: 15),
    Upgrade(
        name: 'Tubarão Veloz',
        description: '+60 Pérolas por segundo',
        emoji: '🦈',
        baseCost: 8000,
        autoBonus: 60),
    Upgrade(
        name: 'Baleia Colossal',
        description: '+250 Pérolas por segundo',
        emoji: '🐋',
        baseCost: 40000,
        autoBonus: 250),
    Upgrade(
        name: 'Kraken Lendário',
        description: '+1.200 Pérolas por segundo',
        emoji: '🦑',
        baseCost: 250000,
        autoBonus: 1200),
    Upgrade(
        name: 'Sereia Cantora',
        description: '+6.000 Pérolas por segundo',
        emoji: '🧜',
        baseCost: 1500000,
        autoBonus: 6000),
    Upgrade(
        name: 'Palácio de Poseidon',
        description: '+30.000 Pérolas por segundo',
        emoji: '🏛️',
        baseCost: 10000000,
        autoBonus: 30000),
    Upgrade(
        name: 'Dragão Marinho',
        description: '+160.000 Pérolas por segundo',
        emoji: '🐉',
        baseCost: 70000000,
        autoBonus: 160000),
    Upgrade(
        name: 'Coração do Oceano',
        description: '+1.000.000 Pérolas por segundo',
        emoji: '💙',
        baseCost: 500000000,
        autoBonus: 1000000),
    // ---- sorte ----
    Upgrade(
        name: 'Pérola Brilhante',
        description: '+2% de chance de crítico',
        emoji: '✨',
        baseCost: 250,
        growth: 1.3,
        critBonus: 2,
        maxLevel: 20),
    Upgrade(
        name: 'Poder Crítico',
        description: '+0,5 no multiplicador do crítico',
        emoji: '💥',
        baseCost: 2000,
        growth: 1.4,
        critPower: 0.5,
        maxLevel: 20),
    Upgrade(
        name: 'Rede de Pescar',
        description: 'Bolhas bônus aparecem mais rápido',
        emoji: '🕸️',
        baseCost: 1500,
        growth: 1.6,
        bubbleBonus: 1,
        maxLevel: 10),
  ];

  late final List<Achievement> _achievements = [
    Achievement('click100', 'Primeiros Toques', 'Dê 100 cliques', '👆',
        () => _totalClicks >= 100),
    Achievement('click1k', 'Dedos de Ouro', 'Dê 1.000 cliques', '🖐️',
        () => _totalClicks >= 1000),
    Achievement('click10k', 'Mão de Polvo', 'Dê 10.000 cliques', '🐙',
        () => _totalClicks >= 10000),
    Achievement('click100k', 'Clicador Lendário', 'Dê 100.000 cliques', '🏅',
        () => _totalClicks >= 100000),
    Achievement('earn1k', 'Primeiras Pérolas', 'Ganhe 1.000 pérolas no total',
        '🐚', () => _lifetimeEarned >= 1000),
    Achievement('earn100k', 'Colecionador', 'Ganhe 100 mil pérolas no total',
        '💎', () => _lifetimeEarned >= 100000),
    Achievement('earn10m', 'Milionário do Mar',
        'Ganhe 10 milhões de pérolas no total', '💰',
        () => _lifetimeEarned >= 10000000),
    Achievement('earn1b', 'Bilionário', 'Ganhe 1 bilhão de pérolas no total',
        '🏦', () => _lifetimeEarned >= 1000000000),
    Achievement('earn100b', 'Dono das Marés',
        'Ganhe 100 bilhões de pérolas no total', '🌊',
        () => _lifetimeEarned >= 100000000000),
    Achievement('stage3', 'Crescendo', 'Alcance ${kStages[3].name}',
        kStages[3].emoji, () => _bestStage >= 3),
    Achievement('stage6', 'Evoluindo', 'Alcance ${kStages[6].name}',
        kStages[6].emoji, () => _bestStage >= 6),
    Achievement('stage9', 'Gigante dos Mares', 'Alcance ${kStages[9].name}',
        kStages[9].emoji, () => _bestStage >= 9),
    Achievement('stage13', 'Predador Supremo', 'Alcance ${kStages[13].name}',
        kStages[13].emoji, () => _bestStage >= 13),
    Achievement('stage17', 'Lenda Viva', 'Alcance ${kStages[17].name}',
        kStages[17].emoji, () => _bestStage >= 17),
    Achievement('stage19', 'Monstro Ancestral', 'Alcance ${kStages[19].name}',
        kStages[19].emoji, () => _bestStage >= 19),
    Achievement('stage23', 'Ascensão Final', 'Alcance ${kStages[23].name}',
        kStages[23].emoji, () => _bestStage >= 23),
    Achievement('crit10', 'Golpe de Sorte', 'Acerte 10 críticos', '💥',
        () => _critCount >= 10),
    Achievement('crit100', 'Sorte Grande', 'Acerte 100 críticos', '🍀',
        () => _critCount >= 100),
    Achievement('crit1000', 'Abençoado pelo Mar', 'Acerte 1.000 críticos', '🎰',
        () => _critCount >= 1000),
    Achievement('bubble1', 'Olho Aberto', 'Colete 1 bolha bônus', '🫧',
        () => _bonusCollected >= 1),
    Achievement('bubble10', 'Caçador de Bolhas', 'Colete 10 bolhas bônus', '🎯',
        () => _bonusCollected >= 10),
    Achievement('bubble50', 'Mestre das Bolhas', 'Colete 50 bolhas bônus', '🌟',
        () => _bonusCollected >= 50),
    Achievement('upg10', 'Investidor', 'Compre 10 melhorias', '🛠️',
        () => _upgradesBought >= 10),
    Achievement('upg100', 'Empresário', 'Compre 100 melhorias', '🏗️',
        () => _upgradesBought >= 100),
    Achievement('upg500', 'Magnata', 'Compre 500 melhorias', '🏰',
        () => _upgradesBought >= 500),
    Achievement('theme3', 'Decorador', 'Tenha 3 temas', '🎨',
        () => _ownedThemes.length >= 3),
    Achievement('theme6', 'Designer de Oceanos', 'Tenha 6 temas', '🖼️',
        () => _ownedThemes.length >= 6),
    Achievement('themeAll', 'Colecionador de Mundos', 'Tenha todos os temas',
        '🌍', () => _ownedThemes.length >= kThemes.length),
    Achievement('rebirth1', 'Renascido', 'Renasça 1 vez', '🌀',
        () => _rebirths >= 1),
    Achievement('rebirth5', 'Ciclo Eterno', 'Renasça 5 vezes', '♻️',
        () => _rebirths >= 5),
    Achievement('rebirth10', 'Mestre do Renascimento', 'Renasça 10 vezes', '⚫',
        () => _rebirths >= 10),
    Achievement('fish1', 'Primeira Fisgada', 'Pesque 1 vez', '🎣',
        () => _totalCatches >= 1),
    Achievement('fish25', 'Pescador Experiente', 'Pesque 25 vezes', '🪝',
        () => _totalCatches >= 25),
    Achievement('fish100', 'Lobo do Mar', 'Pesque 100 vezes', '⚓',
        () => _totalCatches >= 100),
    Achievement('album6', 'Naturalista', 'Descubra 6 espécies no álbum', '📖',
        () => _speciesDiscovered >= 6),
    Achievement('albumAll', 'Álbum Completo', 'Descubra todas as espécies',
        '📚', () => _speciesDiscovered >= _totalSpecies),
    Achievement('legend', 'Pescaria Lendária', 'Pesque um peixe lendário', '🧜',
        () => (_caught['sereia'] ?? 0) > 0 || (_caught['dragao'] ?? 0) > 0),
  ];

  // ─────────── getters ───────────

  OceanTheme get _theme => kThemes[_themeIndex];
  Stage get _stage => kStages[_stageIndex];

  int get _critChance => math.min(50, 5 + _critBonusTotal);
  double get _critMult => 5 + _critPowerTotal;
  int get _bubbleReduction => _bubbleLevels * 2;

  bool get _boostActive =>
      _boostEnd != null && DateTime.now().isBefore(_boostEnd!);
  double get _boostFactor => _boostActive ? _boostMult.toDouble() : 1.0;
  int get _boostSecondsLeft =>
      _boostActive ? _boostEnd!.difference(DateTime.now()).inSeconds + 1 : 0;

  int get _totalCatches => _caught.values.fold(0, (a, b) => a + b);
  int get _totalSpecies => kFish.where((f) => f.rarity >= 0).length;
  int get _speciesDiscovered =>
      kFish.where((f) => f.rarity >= 0 && (_caught[f.id] ?? 0) > 0).length;

  /// Bônus permanente: Pérolas Negras (+10%), conquistas (+1%) e álbum (+2%).
  double get _globalMult =>
      (1 + 0.10 * _blackPearls) *
      (1 + 0.01 * _unlocked.length) *
      (1 + 0.02 * _speciesDiscovered);
  double get _totalMult => _boostFactor * _globalMult;

  /// Medida de "quanto vale 1 segundo de jogo" (base de preços e recompensas).
  double get _econ => (_autoPerSecond + _clickPower * 2) * _globalMult;

  int get _pendingBlack => math.sqrt(_totalEarned / _rebirthBase).floor();

  double get _evolutionProgress {
    if (_stageIndex >= kStages.length - 1) return 1.0;
    final cur = kStages[_stageIndex].threshold;
    final next = kStages[_stageIndex + 1].threshold;
    return ((_totalEarned - cur) / (next - cur)).clamp(0.0, 1.0);
  }

  int _stageFor(int earned) {
    int idx = 0;
    while (idx < kStages.length - 1 && earned >= kStages[idx + 1].threshold) {
      idx++;
    }
    return idx;
  }

  int _boostCost(BoostItem b) {
    final dyn = ((b.multiplier - 1) *
            b.seconds *
            _autoPerSecond *
            _globalMult *
            0.7)
        .round();
    return math.max(b.baseCost, dyn);
  }

  int _chestCost(ChestItem c) {
    final dyn = (_autoPerSecond * _globalMult * c.autoSeconds * 0.8).round();
    return math.max(c.baseCost, dyn);
  }

  int _chestGain(ChestItem c) =>
      (c.flat + _autoPerSecond * _globalMult * c.autoSeconds).round();

  int get _rodCost => (400 * math.pow(2.3, _rodLevel)).round();
  int get _wormPackCost => math.max(200, (_econ * 40).round());
  int get _baitCost => math.max(600, (_econ * 120).round());

  // ─────────── ciclo de vida ───────────

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.90).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    _cursorCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _panelCtrl = TabController(length: 4, vsync: this);

    _autoTimer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _loadGame();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _saveGame();
    _fishTimer?.cancel();
    _animController.dispose();
    _bgCtrl.dispose();
    _cursorCtrl.dispose();
    _panelCtrl.dispose();
    _autoTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_loaded) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _pausedAt ??= DateTime.now();
      _saveGame();
    } else if (state == AppLifecycleState.resumed) {
      final p = _pausedAt;
      _pausedAt = null;
      if (p != null) {
        final secs = DateTime.now().difference(p).inSeconds;
        if (secs >= 30) {
          _regenWorms(secs);
          _applyOffline(secs);
        }
      }
    }
  }

  void _tick() {
    if (!mounted || !_loaded) return;
    setState(() {
      if (_autoPerSecond > 0) {
        _addPearls((_autoPerSecond * _totalMult).round());
      }
      if (_boostEnd != null && !_boostActive) {
        _boostEnd = null;
        _boostMult = 1;
      }
      if (_bonus != null && DateTime.now().isAfter(_bonus!.expires)) {
        _bonus = null;
        _bonusCountdown = _nextBubbleDelay();
      }
      if (_bonus == null) {
        _bonusCountdown--;
        if (_bonusCountdown <= 0) _spawnBonus();
      }
      // minhocas voltam com o tempo
      if (_worms < _wormsMax) {
        _wormSec++;
        if (_wormSec >= _wormsRegenSeconds) {
          _wormSec = 0;
          _worms++;
        }
      } else {
        _wormSec = 0;
      }
    });
    _checkAchievements();
    _saveCounter++;
    if (_saveCounter >= 10) {
      _saveCounter = 0;
      _saveGame();
    }
  }

  void _regenWorms(int seconds) {
    if (_worms >= _wormsMax) return;
    setState(() {
      _worms = math.min(_wormsMax, _worms + seconds ~/ _wormsRegenSeconds);
    });
  }

  // ─────────── salvar / carregar ───────────

  int _i(dynamic v) => (v as num?)?.toInt() ?? 0;
  int _dayInt(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  Future<void> _saveGame() async {
    if (!_loaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = <String, dynamic>{
        'perolas': _perolas,
        'totalEarned': _totalEarned,
        'lifetimeEarned': _lifetimeEarned,
        'totalClicks': _totalClicks,
        'critCount': _critCount,
        'bonusCollected': _bonusCollected,
        'upgradesBought': _upgradesBought,
        'blackPearls': _blackPearls,
        'rebirths': _rebirths,
        'bestStage': _bestStage,
        'themeIndex': _themeIndex,
        'themes': _ownedThemes.toList(),
        'unlocked': _unlocked.toList(),
        'levels': {for (final u in _upgrades) u.name: u.level},
        'boostEnd': _boostEnd?.millisecondsSinceEpoch ?? 0,
        'boostMult': _boostMult,
        'soundOn': _soundOn,
        'caught': _caught,
        'rodLevel': _rodLevel,
        'worms': _worms,
        'baits': _baits,
        'useBait': _useBait,
        'dailyStreak': _dailyStreak,
        'lastDaily': _lastDailyDay,
        'lastSaved': DateTime.now().millisecondsSinceEpoch,
      };
      await prefs.setString(_saveKey, jsonEncode(data));
    } catch (_) {}
  }

  Future<void> _loadGame() async {
    int offlineSeconds = 0;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_saveKey);
      if (raw != null) {
        final d = jsonDecode(raw) as Map<String, dynamic>;
        _perolas = _i(d['perolas']);
        _totalEarned = _i(d['totalEarned']);
        _lifetimeEarned = _i(d['lifetimeEarned']);
        _totalClicks = _i(d['totalClicks']);
        _critCount = _i(d['critCount']);
        _bonusCollected = _i(d['bonusCollected']);
        _upgradesBought = _i(d['upgradesBought']);
        _blackPearls = _i(d['blackPearls']);
        _rebirths = _i(d['rebirths']);
        _bestStage = _i(d['bestStage']);
        _themeIndex = _i(d['themeIndex']).clamp(0, kThemes.length - 1);
        _soundOn = (d['soundOn'] as bool?) ?? true;
        _dailyStreak = _i(d['dailyStreak']);
        _lastDailyDay = _i(d['lastDaily']);

        final themes = (d['themes'] as List?) ?? [0];
        _ownedThemes
          ..clear()
          ..addAll(themes
              .map((e) => _i(e))
              .where((e) => e >= 0 && e < kThemes.length));
        if (_ownedThemes.isEmpty) _ownedThemes.add(0);
        if (!_ownedThemes.contains(_themeIndex)) _themeIndex = 0;

        _unlocked
          ..clear()
          ..addAll(((d['unlocked'] as List?) ?? []).map((e) => e.toString()));

        final levels = Map<String, dynamic>.from((d['levels'] as Map?) ?? {});
        for (final u in _upgrades) {
          u.level = _i(levels[u.name]);
        }

        final caught = Map<String, dynamic>.from((d['caught'] as Map?) ?? {});
        _caught
          ..clear()
          ..addAll(caught.map((k, v) => MapEntry(k, _i(v))));
        _rodLevel = _i(d['rodLevel']).clamp(0, _rodMaxLevel);
        _worms = d.containsKey('worms') ? _i(d['worms']) : _wormsMax;
        _baits = _i(d['baits']);
        _useBait = (d['useBait'] as bool?) ?? false;

        final boostEnd = _i(d['boostEnd']);
        if (boostEnd > DateTime.now().millisecondsSinceEpoch) {
          _boostEnd = DateTime.fromMillisecondsSinceEpoch(boostEnd);
          _boostMult = math.max(1, _i(d['boostMult']));
        }

        final last = _i(d['lastSaved']);
        if (last > 0) {
          offlineSeconds =
              (DateTime.now().millisecondsSinceEpoch - last) ~/ 1000;
        }
      }
    } catch (_) {
      // save corrompido: começa do zero
    }

    _recalcDerived();
    _stageIndex = _stageFor(_totalEarned);
    _bestStage = math.max(_bestStage, _stageIndex);

    if (!mounted) return;
    setState(() => _loaded = true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _startupDialogs(offlineSeconds);
    });
  }

  Future<void> _startupDialogs(int offlineSeconds) async {
    if (offlineSeconds >= 30) {
      _regenWorms(offlineSeconds);
      await _applyOffline(offlineSeconds);
    }
    if (!mounted) return;
    await _dailyReward();
  }

  void _recalcDerived() {
    int click = 1;
    int auto = 0;
    int crit = 0;
    double critPow = 0;
    int bubble = 0;
    for (final u in _upgrades) {
      click += u.clickBonus * u.level;
      auto += u.autoBonus * u.level;
      crit += u.critBonus * u.level;
      critPow += u.critPower * u.level;
      bubble += u.bubbleBonus * u.level;
    }
    _clickPower = click;
    _autoPerSecond = auto;
    _critBonusTotal = crit;
    _critPowerTotal = critPow;
    _bubbleLevels = bubble;
  }

  Future<void> _applyOffline(int seconds) async {
    if (_autoPerSecond <= 0) return;
    final capped = math.min(seconds, 8 * 3600);
    final gain = (_autoPerSecond * _globalMult * capped * 0.5).round();
    if (gain <= 0) return;
    setState(() => _addPearls(gain));
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('🌊 Bem-vindo de volta!'),
        content: Text(
          'Enquanto você esteve fora (${_fmtDuration(seconds)}), '
          'sua fauna marinha rendeu +${_fmt(gain)} 🐚\n\n'
          '(50% da renda automática, por até 8 horas)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Coletar'),
          ),
        ],
      ),
    );
  }

  Future<void> _dailyReward() async {
    final now = DateTime.now();
    final today = _dayInt(now);
    if (_lastDailyDay == today) return;
    final yesterday = _dayInt(now.subtract(const Duration(days: 1)));
    _dailyStreak = (_lastDailyDay == yesterday) ? _dailyStreak + 1 : 1;
    _lastDailyDay = today;
    final mult = math.min(_dailyStreak, 7);
    final reward = math.max(500, (_econ * 600).round()) * mult;
    setState(() {
      _addPearls(reward);
      _worms = math.max(_worms, _wormsMax);
    });
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('🎁 Presente diário!'),
        content: Text(
          'Dia $_dailyStreak seguido${_dailyStreak >= 7 ? ' (máximo!)' : ''}.\n\n'
          '+${_fmt(reward)} 🐚 e suas minhocas foram reabastecidas 🪱\n\n'
          'Volte amanhã para um prêmio maior (até 7 dias seguidos).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Valeu!'),
          ),
        ],
      ),
    );
    _saveGame();
  }

  String _fmtDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    if (h > 0) return '${h}h ${m}min';
    if (m > 0) return '${m}min';
    return '${seconds}s';
  }

  // ─────────── lógica do jogo ───────────

  void _addPearls(int amount) {
    _perolas += amount;
    _totalEarned += amount;
    _lifetimeEarned += amount;
    _checkEvolution();
  }

  void _checkEvolution() {
    final newIndex = _stageFor(_totalEarned);
    if (newIndex != _stageIndex) {
      final evolved = newIndex > _stageIndex;
      _stageIndex = newIndex;
      if (newIndex > _bestStage) _bestStage = newIndex;
      if (evolved) {
        final s = kStages[newIndex];
        _feedback(strong: true);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _toast('✨ Você evoluiu para ${s.name} ${s.emoji}!', seconds: 3);
        });
      }
    }
  }

  void _checkAchievements() {
    final newly = _achievements
        .where((a) => !_unlocked.contains(a.id) && a.test())
        .toList();
    if (newly.isEmpty) return;
    setState(() {
      for (final a in newly) {
        _unlocked.add(a.id);
      }
    });
    _feedback(strong: true);
    _toast(
      '🏆 ${newly.map((a) => '${a.emoji} ${a.name}').join(', ')} '
      '(+${newly.length}% de bônus)',
      seconds: 3,
    );
  }

  void _feedback({bool strong = false}) {
    if (!_soundOn) return;
    if (strong) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    SystemSound.play(SystemSoundType.click);
  }

  void _toast(String msg, {int seconds = 2}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: _theme.accentDark,
          duration: Duration(seconds: seconds),
          behavior: SnackBarBehavior.floating,
          content: Text(
            msg,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
  }

  void _onTapCreature(TapDownDetails details) {
    _animController.forward().then((_) => _animController.reverse());
    final crit = _rng.nextInt(100) < _critChance;
    final base = _clickPower * _totalMult * (crit ? _critMult : 1.0);
    final gain = math.max(1, base.round());
    setState(() {
      _totalClicks++;
      if (crit) _critCount++;
      _addPearls(gain);
    });
    _feedback(strong: crit);
    _spawnFloating(
      crit ? '💥 +${_fmt(gain)}' : '+${_fmt(gain)}',
      details.localPosition,
      crit,
    );
    _checkAchievements();
  }

  void _spawnFloating(String text, Offset pos, bool crit) {
    final f = _FloatingText(_floatId++, text, pos, crit);
    setState(() => _floats.add(f));
    Future.delayed(const Duration(milliseconds: 750), () {
      if (!mounted) return;
      setState(() => _floats.removeWhere((e) => e.id == f.id));
    });
  }

  int _nextBubbleDelay() =>
      math.max(8, 25 + _rng.nextInt(26) - _bubbleReduction);

  void _spawnBonus() {
    const emojis = ['💎', '🧰', '🌟', '🐡', '🪙'];
    _bonus = _Bonus(
      emojis[_rng.nextInt(emojis.length)],
      0.05 + _rng.nextDouble() * 0.9,
      0.05 + _rng.nextDouble() * 0.9,
      DateTime.now().add(const Duration(seconds: 8)),
    );
  }

  void _collectBonus() {
    final b = _bonus;
    if (b == null) return;
    final roll = _rng.nextInt(100);
    String msg = '';
    setState(() {
      if (roll < 55) {
        final g = math.max(100, (_autoPerSecond * 45 * _totalMult).round()) +
            (_clickPower * 20 * _totalMult).round();
        _addPearls(g);
        msg = '${b.emoji} Tesouro! +${_fmt(g)} pérolas';
      } else if (roll < 85) {
        _applyBoost(7, 13);
        msg = '⚡ Frenesi do Mar! Pérolas x7 por 13s';
      } else {
        final g = math.max(500, (_autoPerSecond * 180 * _totalMult).round());
        _addPearls(g);
        msg = '🎉 JACKPOT! +${_fmt(g)} pérolas';
      }
      _bonusCollected++;
      _bonus = null;
      _bonusCountdown = _nextBubbleDelay();
    });
    _feedback(strong: true);
    _toast(msg);
    _checkAchievements();
  }

  void _applyBoost(int mult, int seconds) {
    if (_boostActive) {
      _boostEnd = _boostEnd!.add(Duration(seconds: seconds));
      if (mult > _boostMult) _boostMult = mult;
    } else {
      _boostEnd = DateTime.now().add(Duration(seconds: seconds));
      _boostMult = mult;
    }
  }

  // ---- compras ----

  /// Calcula quantos níveis comprar e quanto custa, conforme o modo (x1, x10, MAX).
  _Plan _plan(Upgrade u) {
    if (u.isMaxed) return const _Plan(0, 0);
    final cap = u.maxLevel == null ? 100000 : u.maxLevel! - u.level;
    if (_buyMode == -1) {
      int n = 0;
      double spent = 0;
      while (n < cap && n < 1000) {
        final c = u.baseCost * math.pow(u.growth, u.level + n);
        if (spent + c > _perolas) break;
        spent += c;
        n++;
      }
      if (n == 0) return _Plan(1, u.currentCost);
      return _Plan(n, spent.round());
    }
    final n = math.min(_buyMode, cap);
    double total = 0;
    for (int k = 0; k < n; k++) {
      total += u.baseCost * math.pow(u.growth, u.level + k);
    }
    return _Plan(n, total.round());
  }

  void _buyPlan(Upgrade u) {
    final p = _plan(u);
    if (p.qty < 1 || _perolas < p.cost) return;
    setState(() {
      _perolas -= p.cost;
      u.level += p.qty;
      _upgradesBought += p.qty;
      _recalcDerived();
    });
    _feedback();
    _checkAchievements();
  }

  void _buyOne(Upgrade u) {
    final cost = u.currentCost;
    if (u.isMaxed || _perolas < cost) return;
    setState(() {
      _perolas -= cost;
      u.level++;
      _upgradesBought++;
      _recalcDerived();
    });
    _feedback();
    _checkAchievements();
  }

  void _buyBoost(BoostItem boost) {
    final cost = _boostCost(boost);
    if (_perolas < cost) return;
    setState(() {
      _perolas -= cost;
      _applyBoost(boost.multiplier, boost.seconds);
    });
    _feedback(strong: true);
  }

  void _buyChest(ChestItem chest) {
    final cost = _chestCost(chest);
    if (_perolas < cost) return;
    final gain = _chestGain(chest);
    setState(() {
      _perolas -= cost;
      _addPearls(gain);
    });
    _feedback(strong: true);
    _toast('${chest.emoji} ${chest.name} aberto! +${_fmt(gain)} pérolas');
  }

  void _tapTheme(int index) {
    final t = kThemes[index];
    if (_ownedThemes.contains(index)) {
      setState(() => _themeIndex = index);
    } else if (_perolas >= t.cost) {
      setState(() {
        _perolas -= t.cost;
        _ownedThemes.add(index);
        _themeIndex = index;
      });
      _feedback(strong: true);
      _checkAchievements();
    }
  }

  Future<void> _confirmRebirth() async {
    final gain = _pendingBlack;
    if (gain < 1) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('🌀 Renascer?'),
        content: Text(
          'Você vai perder suas pérolas, melhorias e a evolução atual.\n\n'
          'Você mantém temas, conquistas, álbum de pesca e Pérolas Negras, '
          'e ganha +$gain ⚫ (+${gain * 10}% de ganhos permanentes).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Renascer'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _blackPearls += gain;
      _rebirths++;
      _perolas = 0;
      _totalEarned = 0;
      _stageIndex = 0;
      for (final u in _upgrades) {
        u.level = 0;
      }
      _recalcDerived();
      _boostEnd = null;
      _boostMult = 1;
      _bonus = null;
      _bonusCountdown = 15;
      _floats.clear();
    });
    _feedback(strong: true);
    _saveGame();
    _toast('🌀 Você renasceu! +$gain ⚫ Pérolas Negras', seconds: 3);
    _checkAchievements();
  }

  Future<void> _confirmReset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('🗑️ Apagar tudo?'),
        content: const Text(
          'Isso apaga TODO o seu progresso: pérolas, melhorias, temas, '
          'conquistas, pesca e Pérolas Negras. Não dá pra desfazer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_saveKey);
    } catch (_) {}
    _closeFishing();
    setState(() {
      _perolas = 0;
      _totalEarned = 0;
      _stageIndex = 0;
      _lifetimeEarned = 0;
      _totalClicks = 0;
      _critCount = 0;
      _bonusCollected = 0;
      _upgradesBought = 0;
      _blackPearls = 0;
      _rebirths = 0;
      _bestStage = 0;
      _unlocked.clear();
      _ownedThemes
        ..clear()
        ..add(0);
      _themeIndex = 0;
      for (final u in _upgrades) {
        u.level = 0;
      }
      _recalcDerived();
      _boostEnd = null;
      _boostMult = 1;
      _bonus = null;
      _bonusCountdown = 15;
      _floats.clear();
      _caught.clear();
      _rodLevel = 0;
      _worms = _wormsMax;
      _baits = 0;
      _useBait = false;
      _wormSec = 0;
      _dailyStreak = 0;
      _lastDailyDay = 0;
    });
    _toast('Progresso apagado. Boa sorte na nova jornada! 🌊');
  }

  String _fmt(num n) {
    if (n >= 1e15) return '${(n / 1e15).toStringAsFixed(2)}Qa';
    if (n >= 1e12) return '${(n / 1e12).toStringAsFixed(2)}T';
    if (n >= 1e9) return '${(n / 1e9).toStringAsFixed(2)}B';
    if (n >= 1e6) return '${(n / 1e6).toStringAsFixed(2)}M';
    if (n >= 1e4) return '${(n / 1e3).toStringAsFixed(1)}K';
    return '${n.round()}';
  }

  // ─────────── PESCA: lógica ───────────

  void _openFishing() {
    setState(() {
      _fishingOpen = true;
      _fishTab = 0;
      _fishPhase = FishPhase.idle;
      _resultMsg = '';
      _resultFish = null;
    });
  }

  void _closeFishing() {
    _fishTimer?.cancel();
    _cursorCtrl.stop();
    if (!mounted) return;
    setState(() {
      _fishingOpen = false;
      _fishPhase = FishPhase.idle;
      _hooked = null;
    });
  }

  void _castLine() {
    if (_worms < 1) return;
    if (_fishPhase == FishPhase.waiting ||
        _fishPhase == FishPhase.bite ||
        _fishPhase == FishPhase.reeling) {
      return;
    }
    setState(() {
      _worms--;
      _baitInUse = _useBait && _baits > 0;
      if (_baitInUse) _baits--;
      _fishPhase = FishPhase.waiting;
      _resultFish = null;
      _resultMsg = '';
    });
    _feedback();
    final ms = math.max(900, 1500 + _rng.nextInt(3500) - _rodLevel * 150);
    _fishTimer?.cancel();
    _fishTimer = Timer(Duration(milliseconds: ms), _onBite);
  }

  void _onBite() {
    if (!mounted || _fishPhase != FishPhase.waiting) return;
    setState(() => _fishPhase = FishPhase.bite);
    _feedback(strong: true);
    _fishTimer?.cancel();
    _fishTimer = Timer(Duration(milliseconds: 1500 + _rodLevel * 40), () {
      if (!mounted || _fishPhase != FishPhase.bite) return;
      _endFishing('Você demorou e o peixe fugiu... 🐟💨');
    });
  }

  void _hookFish() {
    if (_fishPhase == FishPhase.waiting) {
      _fishTimer?.cancel();
      _endFishing('Puxou cedo demais e assustou os peixes! 😅');
    } else if (_fishPhase == FishPhase.bite) {
      _fishTimer?.cancel();
      _startReeling();
    }
  }

  Fish _pickFish() {
    final rare = 1 + _rodLevel * 0.15;
    final bait = _baitInUse ? 3.0 : 1.0;
    double total = 0;
    final weights = <double>[];
    for (final f in kFish) {
      double w = f.weight;
      if (f.rarity >= 2) w *= rare * bait;
      if (f.rarity < 0 && _baitInUse) w *= 0.2;
      weights.add(w);
      total += w;
    }
    double r = _rng.nextDouble() * total;
    for (int i = 0; i < kFish.length; i++) {
      r -= weights[i];
      if (r <= 0) return kFish[i];
    }
    return kFish.first;
  }

  void _randomZone() {
    _zoneStart = _rng.nextDouble() * (1 - _zoneW);
  }

  void _startReeling() {
    final f = _pickFish();
    _hooked = f;
    _need = f.hits;
    _hits = 0;
    _lives = 3;
    final double zw =
        0.34 - math.max(0, f.rarity) * 0.035 + _rodLevel * 0.02;
    _zoneW = zw.clamp(0.12, 0.55).toDouble();
    _randomZone();
    _cursorCtrl.duration = Duration(milliseconds: f.cursorMs);
    _cursorCtrl.repeat(reverse: true);
    setState(() => _fishPhase = FishPhase.reeling);
    _feedback(strong: true);
  }

  void _pull() {
    if (_fishPhase != FishPhase.reeling || _hooked == null) return;
    final v = _cursorCtrl.value;
    final hit = v >= _zoneStart && v <= _zoneStart + _zoneW;
    setState(() {
      if (hit) {
        _hits++;
        _randomZone();
      } else {
        _lives--;
      }
    });
    _feedback(strong: hit);
    if (_hits >= _need) {
      _catchFish();
    } else if (_lives <= 0) {
      _endFishing('${_hooked!.name} escapou! 💨');
    }
  }

  void _catchFish() {
    final f = _hooked;
    if (f == null) return;
    _cursorCtrl.stop();
    _fishTimer?.cancel();
    final base = (f.seconds * _econ).round();
    final reward = math.max((f.minReward * _globalMult).round(), base);
    final isNew = f.rarity >= 0 && (_caught[f.id] ?? 0) == 0;
    setState(() {
      _caught[f.id] = (_caught[f.id] ?? 0) + 1;
      _addPearls(reward);
      _fishPhase = FishPhase.result;
      _resultFish = f;
      _resultReward = reward;
      _resultNew = isNew;
      _resultMsg = '';
      _hooked = null;
    });
    _feedback(strong: true);
    _checkAchievements();
  }

  void _endFishing(String msg) {
    _fishTimer?.cancel();
    _cursorCtrl.stop();
    if (!mounted) return;
    setState(() {
      _fishPhase = FishPhase.result;
      _resultFish = null;
      _resultMsg = msg;
      _hooked = null;
    });
  }

  void _buyRod() {
    if (_rodLevel >= _rodMaxLevel || _perolas < _rodCost) return;
    setState(() {
      _perolas -= _rodCost;
      _rodLevel++;
    });
    _feedback(strong: true);
  }

  void _buyWorms() {
    if (_worms >= 30 || _perolas < _wormPackCost) return;
    setState(() {
      _perolas -= _wormPackCost;
      _worms = math.min(30, _worms + 5);
    });
    _feedback();
  }

  void _buyBait() {
    if (_perolas < _baitCost) return;
    setState(() {
      _perolas -= _baitCost;
      _baits++;
    });
    _feedback();
  }

  // ─────────── UI: principal ───────────

  void _openPanel(int tab) {
    _panelCtrl.index = tab;
    _scaffoldKey.currentState?.openEndDrawer();
  }

  void _showHelp() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('❓ Como jogar'),
        content: const SingleChildScrollView(
          child: Text(
            '👆 Toque na criatura para ganhar pérolas. Cliques críticos dão '
            'muito mais!\n\n'
            '🐠 Em Fauna, compre melhorias de clique, renda automática e sorte. '
            'Use x1 / x10 / MAX para comprar em lote.\n\n'
            '🛒 Na Loja, compre boosts, baús e temas de fundo.\n\n'
            '🎣 Em Pescar, lance o anzol, espere fisgar e puxe quando o cursor '
            'estiver na zona verde. Peixes novos entram no álbum e dão +2% de '
            'ganhos permanentes. Minhocas voltam 1 a cada 20s.\n\n'
            '💎 Bolhas douradas aparecem na tela: toque rápido pra ganhar prêmios!\n\n'
            '🏆 Conquistas dão +1% cada.\n\n'
            '🌀 Renascer reinicia a vida em troca de Pérolas Negras '
            '(+10% permanente cada).\n\n'
            '💾 O jogo salva sozinho e rende pérolas enquanto você está fora.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = _theme;
    if (!_loaded) {
      return Scaffold(
        backgroundColor: theme.bgTop,
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final width = MediaQuery.of(context).size.width;
    final wide = width >= 760;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.bgBottom,
      appBar: AppBar(
        title: const Text(
          '🌊 Maré de Pérolas Clicker',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        backgroundColor: theme.accent,
        actions: [
          IconButton(
            tooltip: 'Como jogar',
            icon: const Icon(Icons.help_outline, color: Colors.white),
            onPressed: _showHelp,
          ),
          IconButton(
            tooltip: _soundOn ? 'Desligar som e vibração' : 'Ligar som e vibração',
            icon: Icon(
              _soundOn ? Icons.volume_up : Icons.volume_off,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() => _soundOn = !_soundOn);
              _saveGame();
            },
          ),
        ],
      ),
      endDrawer: wide
          ? null
          : Drawer(
              width: math.min(width * 0.92, 460.0),
              backgroundColor: Colors.white,
              child: SafeArea(child: _buildSidePanel(theme, inDrawer: true)),
            ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [theme.bgTop, theme.bgBottom],
              ),
            ),
            child: Stack(
              children: [
                _buildBackground(theme),
                wide
                    ? Row(
                        children: [
                          Expanded(child: _buildGameColumn(theme, wide)),
                          SizedBox(
                            width: math.min(460.0, width * 0.42),
                            child: _buildSidePanel(theme, inDrawer: false),
                          ),
                        ],
                      )
                    : _buildGameColumn(theme, wide),
              ],
            ),
          ),
          if (_fishingOpen) _buildFishingOverlay(theme),
        ],
      ),
    );
  }

  Widget _buildGameColumn(OceanTheme theme, bool wide) {
    return Column(
      children: [
        _buildHeader(theme),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 68),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _buildClickArea(theme),
                    ),
                  ),
                ),
                if (_bonus != null)
                  Positioned(
                    left: _bonus!.fx * (box.maxWidth - 70 - 68),
                    top: _bonus!.fy * (box.maxHeight - 70),
                    child: _buildBonus(_bonus!),
                  ),
                Positioned(
                  right: 6,
                  top: 0,
                  bottom: 0,
                  child: Center(child: FittedBox(child: _buildRail(wide))),
                ),
              ],
            ),
          ),
        ),
        _buildQuickBuy(theme),
      ],
    );
  }

  /// Botões na lateral: pesca e (no celular) as abas do painel.
  Widget _buildRail(bool wide) {
    final canBuy = _upgrades.any((u) => !u.isMaxed && _perolas >= u.currentCost);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _railButton('🎣', 'Pescar', _openFishing, badge: _worms >= _wormsMax),
        if (!wide) ...[
          _railButton('🐠', 'Fauna', () => _openPanel(0), badge: canBuy),
          _railButton('🛒', 'Loja', () => _openPanel(1)),
          _railButton('🏆', 'Conquistas', () => _openPanel(2)),
          _railButton('🌀', 'Renascer', () => _openPanel(3),
              badge: _pendingBlack >= 1),
        ],
      ],
    );
  }

  Widget _railButton(String emoji, String label, VoidCallback onTap,
      {bool badge = false}) {
    final theme = _theme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.accent, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 24)),
                  ),
                ),
                if (badge)
                  Positioned(
                    right: -1,
                    top: -1,
                    child: Container(
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: theme.accentDark,
                shadows: const [Shadow(color: Colors.white, blurRadius: 3)],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Sugestão rápida na base da tela: a melhoria mais barata.
  Widget _buildQuickBuy(OceanTheme theme) {
    final avail = _upgrades.where((u) => !u.isMaxed).toList();
    if (avail.isEmpty) return const SizedBox(height: 8);
    avail.sort((a, b) => a.currentCost.compareTo(b.currentCost));
    final u = avail.first;
    final cost = u.currentCost;
    final can = _perolas >= cost;
    return GestureDetector(
      onTap: can ? () => _buyOne(u) : null,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(235),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: can ? theme.accent : Colors.grey.shade400,
            width: can ? 2 : 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(u.emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '💡 ${u.name} (Nv.${u.level})',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    u.description,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: can ? theme.accent : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${_fmt(cost)} 🐚',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground(OceanTheme theme) {
    return Positioned.fill(
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (context, box) => AnimatedBuilder(
            animation: _bgCtrl,
            builder: (context, _) {
              final t = _bgCtrl.value * 2 * math.pi;
              return Stack(
                children: List.generate(_slots.length, (i) {
                  final s = _slots[i];
                  final emoji = theme.decor[i % theme.decor.length];
                  final dx = math.sin(t * s.speed + s.phase) * 14;
                  final dy = math.cos(t * s.speed + s.phase) * 10;
                  return Positioned(
                    left: s.x * box.maxWidth + dx,
                    top: s.y * box.maxHeight + dy,
                    child: Opacity(
                      opacity: 0.4,
                      child: Text(emoji, style: TextStyle(fontSize: s.size)),
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBonus(_Bonus b) {
    return GestureDetector(
      onTap: _collectBonus,
      child: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (context, _) {
          final s = 1 + 0.12 * math.sin(_bgCtrl.value * 2 * math.pi * 6);
          return Transform.scale(
            scale: s,
            child: Container(
              width: 70,
              height: 70,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0xFFFFF59D), Color(0xFFFFB300)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xAAFFC107),
                    blurRadius: 18,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Center(
                child: Text(b.emoji, style: const TextStyle(fontSize: 36)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(OceanTheme theme) {
    final next =
        _stageIndex < kStages.length - 1 ? kStages[_stageIndex + 1] : null;
    final infoParts = <String>[];
    if (_boostActive) infoParts.add('⚡ Boost x$_boostMult: ${_boostSecondsLeft}s');
    if (_globalMult > 1.0001) {
      infoParts.add('🌟 Bônus permanente x${_globalMult.toStringAsFixed(2)}');
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      decoration: BoxDecoration(
        color: theme.header.withAlpha(235),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        border: Border(bottom: BorderSide(color: theme.accent, width: 3)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${_fmt(_perolas)} 🐚',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                color: theme.accentDark,
              ),
            ),
          ),
          Text(
            'Fase ${_stageIndex + 1}/${kStages.length} · ${_stage.name} ${_stage.emoji}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: theme.accentDark,
            ),
          ),
          if (next != null) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _evolutionProgress,
                minHeight: 8,
                backgroundColor: Colors.white,
                valueColor: AlwaysStoppedAnimation(theme.accent),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Próxima: ${next.emoji} ${next.name} '
              '(${_fmt(_totalEarned)}/${_fmt(next.threshold)})',
              style: TextStyle(fontSize: 11, color: theme.accentDark),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '👑 Evolução máxima! Considere renascer.',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: theme.accentDark,
                ),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildStatBadge(
                  'Por Clique', '+${_fmt(_clickPower * _totalMult)}'),
              _buildStatBadge(
                  'Por Segundo', '+${_fmt(_autoPerSecond * _totalMult)}/s'),
              _buildStatBadge(
                  'Crítico', '$_critChance% x${_critMult.toStringAsFixed(1)}'),
            ],
          ),
          if (infoParts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                infoParts.join('   '),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE65100),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildClickArea(OceanTheme theme) {
    return SizedBox(
      width: 260,
      height: 260,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _onTapCreature,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            ScaleTransition(
                scale: _scaleAnimation, child: _buildCreature(theme)),
            ..._floats.map(
              (f) => Positioned(
                left: f.pos.dx - 20,
                top: f.pos.dy - 20,
                child: IgnorePointer(
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(f.id),
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 750),
                    builder: (context, v, child) => Opacity(
                      opacity: (1 - v).clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(0, -60 * v),
                        child: child,
                      ),
                    ),
                    child: Text(
                      f.text,
                      style: TextStyle(
                        fontSize: f.crit ? 30 : 22,
                        fontWeight: FontWeight.w900,
                        color: f.crit
                            ? const Color(0xFFFF6F00)
                            : theme.accentDark,
                        shadows: const [
                          Shadow(color: Colors.white, blurRadius: 4),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreature(OceanTheme theme) {
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 220,
            height: 220,
            child: CircularProgressIndicator(
              value: _evolutionProgress,
              strokeWidth: 8,
              backgroundColor: Colors.white70,
              valueColor: AlwaysStoppedAnimation(theme.accent),
            ),
          ),
          Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [Colors.white, theme.header],
              ),
              shape: BoxShape.circle,
              border: Border.all(color: theme.accent, width: 6),
              boxShadow: [
                BoxShadow(
                  color: theme.accent.withAlpha(110),
                  blurRadius: 24,
                  spreadRadius: 3,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                transitionBuilder: (child, anim) => ScaleTransition(
                  scale:
                      CurvedAnimation(parent: anim, curve: Curves.elasticOut),
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: Text(
                  _stage.emoji,
                  key: ValueKey(_stage.emoji),
                  style: const TextStyle(fontSize: 100),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────── UI: painel lateral ───────────

  Widget _buildSidePanel(OceanTheme theme, {required bool inDrawer}) {
    return Material(
      color: Colors.white,
      elevation: inDrawer ? 0 : 8,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            color: theme.header,
            child: Row(
              children: [
                Expanded(
                  child: FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${_fmt(_perolas)} 🐚',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: theme.accentDark,
                      ),
                    ),
                  ),
                ),
                if (inDrawer)
                  IconButton(
                    icon: Icon(Icons.close, color: theme.accentDark),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
              ],
            ),
          ),
          TabBar(
            controller: _panelCtrl,
            isScrollable: true,
            labelColor: theme.accent,
            unselectedLabelColor: Colors.grey,
            indicatorColor: theme.accent,
            tabs: [
              const Tab(text: '🐠 FAUNA'),
              const Tab(text: '🛒 LOJA'),
              Tab(text: '🏆 ${_unlocked.length}/${_achievements.length}'),
              Tab(text: _pendingBlack >= 1 ? '🌀 RENASCER ●' : '🌀 RENASCER'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _panelCtrl,
              children: [
                _buildUpgradesList(theme),
                _buildShop(theme),
                _buildAchievements(theme),
                _buildRebirth(theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBuyModeSelector(OceanTheme theme) {
    Widget chip(String label, int mode) {
      final sel = _buyMode == mode;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: sel ? Colors.white : theme.accentDark,
            ),
          ),
          selected: sel,
          selectedColor: theme.accent,
          backgroundColor: theme.header,
          showCheckmark: false,
          onSelected: (_) => setState(() => _buyMode = mode),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text('Comprar: ',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: theme.accentDark)),
          chip('x1', 1),
          chip('x10', 10),
          chip('MAX', -1),
        ],
      ),
    );
  }

  Widget _buildUpgradesList(OceanTheme theme) {
    final groups = <String, List<Upgrade>>{
      '👆 PODER DE CLIQUE': _upgrades.where((u) => u.clickBonus > 0).toList(),
      '⏱️ RENDA AUTOMÁTICA': _upgrades.where((u) => u.autoBonus > 0).toList(),
      '🍀 SORTE': _upgrades
          .where((u) =>
              u.critBonus > 0 || u.critPower > 0 || u.bubbleBonus > 0)
          .toList(),
    };
    final children = <Widget>[_buildBuyModeSelector(theme)];
    groups.forEach((title, list) {
      children.add(_sectionTitle(title, theme));
      for (final u in list) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildUpgradeRow(u, theme),
          ),
        );
      }
      children.add(const SizedBox(height: 8));
    });
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      children: children,
    );
  }

  Widget _buildUpgradeRow(Upgrade u, OceanTheme theme) {
    final p = _plan(u);
    final label = u.isMaxed
        ? 'MAX'
        : p.qty > 1
            ? 'x${p.qty} · ${_fmt(p.cost)} 🐚'
            : '${_fmt(p.cost)} 🐚';
    return _buildRow(
      theme: theme,
      emoji: u.emoji,
      title: u.maxLevel != null
          ? '${u.name} (Nv.${u.level}/${u.maxLevel})'
          : '${u.name} (Nv.${u.level})',
      subtitle: u.description,
      priceLabel: label,
      canAfford: !u.isMaxed && p.qty >= 1 && _perolas >= p.cost,
      onTap: () => _buyPlan(u),
    );
  }

  Widget _buildShop(OceanTheme theme) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      children: [
        _sectionTitle('⚡ BOOSTS TEMPORÁRIOS', theme),
        ...kBoosts.map((b) {
          final cost = _boostCost(b);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildRow(
              theme: theme,
              emoji: b.emoji,
              title: b.name,
              subtitle: b.description,
              priceLabel: '${_fmt(cost)} 🐚',
              canAfford: _perolas >= cost,
              onTap: () => _buyBoost(b),
            ),
          );
        }),
        const SizedBox(height: 8),
        _sectionTitle('🧰 BAÚS DO TESOURO', theme),
        ...kChests.map((c) {
          final cost = _chestCost(c);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildRow(
              theme: theme,
              emoji: c.emoji,
              title: c.name,
              subtitle: 'Rende ${_fmt(_chestGain(c))} pérolas na hora',
              priceLabel: '${_fmt(cost)} 🐚',
              canAfford: _perolas >= cost,
              onTap: () => _buyChest(c),
            ),
          );
        }),
        const SizedBox(height: 8),
        _sectionTitle('🎨 TEMAS DO OCEANO', theme),
        ...List.generate(kThemes.length, (i) {
          final t = kThemes[i];
          final owned = _ownedThemes.contains(i);
          final equipped = _themeIndex == i;
          final preview = t.decor.take(3).join(' ');
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildRow(
              theme: theme,
              emoji: t.emoji,
              title: t.name,
              subtitle: owned ? 'Comprado $preview' : 'Fundo animado $preview',
              priceLabel: equipped
                  ? 'Em uso'
                  : owned
                      ? 'Equipar'
                      : '${_fmt(t.cost)} 🐚',
              canAfford: !equipped && (owned || _perolas >= t.cost),
              onTap: () => _tapTheme(i),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildAchievements(OceanTheme theme) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: theme.header,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            '🏆 ${_unlocked.length}/${_achievements.length} conquistas\n'
            'Cada conquista dá +1% de ganhos permanentes '
            '(total: +${_unlocked.length}%).',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: theme.accentDark,
            ),
          ),
        ),
        ..._achievements.map((a) {
          final done = _unlocked.contains(a.id);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildRow(
              theme: theme,
              emoji: done ? a.emoji : '🔒',
              title: a.name,
              subtitle: a.description,
              priceLabel: done ? '✅ +1%' : 'Bloqueada',
              canAfford: done,
              onTap: () {},
            ),
          );
        }),
      ],
    );
  }

  Widget _buildRebirth(OceanTheme theme) {
    final pending = _pendingBlack;
    final nextAt = _rebirthBase * (pending + 1) * (pending + 1);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Colors.white, theme.header]),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.accent, width: 1.5),
          ),
          child: Column(
            children: [
              Text(
                '⚫ $_blackPearls Pérolas Negras',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: theme.accentDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Bônus permanente: +${_blackPearls * 10}% em todos os ganhos',
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.accentDark),
              ),
              Text(
                'Renascimentos: $_rebirths',
                style: TextStyle(color: theme.accentDark),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Renascer reinicia suas pérolas, melhorias e evolução, mas você '
          'mantém temas, conquistas, álbum de pesca e ganha Pérolas Negras. '
          'Cada ⚫ dá +10% em tudo que você ganha, pra sempre.',
          style: TextStyle(color: Colors.grey.shade800),
        ),
        const SizedBox(height: 12),
        Text(
          pending < 1
              ? 'Ganhe ${_fmt(_rebirthBase)} pérolas nesta vida pra liberar '
                  '(você tem ${_fmt(_totalEarned)}).'
              : 'Renascendo agora você ganha +$pending ⚫. '
                  'A próxima só vem com ${_fmt(nextAt)} pérolas nesta vida.',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: theme.accentDark,
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.accent,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: pending >= 1 ? _confirmRebirth : null,
          child: Text(
            pending >= 1
                ? '🌀 Renascer (+$pending ⚫)'
                : '🌀 Ainda não disponível',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 20),
        _sectionTitle('📊 ESTATÍSTICAS', theme),
        _statLine('Cliques totais', _fmt(_totalClicks)),
        _statLine('Críticos', _fmt(_critCount)),
        _statLine('Bolhas coletadas', _fmt(_bonusCollected)),
        _statLine('Melhorias compradas', _fmt(_upgradesBought)),
        _statLine('Peixes pescados', _fmt(_totalCatches)),
        _statLine('Pérolas ganhas (total)', _fmt(_lifetimeEarned)),
        _statLine('Melhor forma',
            '${kStages[_bestStage].emoji} ${kStages[_bestStage].name}'),
        const SizedBox(height: 20),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            side: const BorderSide(color: Colors.red),
          ),
          onPressed: _confirmReset,
          child: const Text('🗑️ Apagar todo o progresso'),
        ),
      ],
    );
  }

  Widget _statLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade700)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // ─────────── UI: pescaria ───────────

  Widget _buildFishingOverlay(OceanTheme theme) {
    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Container(
          color: Colors.black54,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460, maxHeight: 700),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Container(
                    color: theme.accent,
                    padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
                    child: Row(
                      children: [
                        const Text(
                          '🎣 Pescaria',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _worms < _wormsMax
                              ? '🪱 $_worms/$_wormsMax (+1 em ${_wormsRegenSeconds - _wormSec}s)'
                              : '🪱 $_worms/$_wormsMax',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: _closeFishing,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                    child: Row(
                      children: [
                        _fishTabChip('🎣 Pescar', 0, theme),
                        _fishTabChip('📖 Álbum', 1, theme),
                        _fishTabChip('🛍️ Loja', 2, theme),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _fishTab == 0
                        ? _buildFishScene(theme)
                        : _fishTab == 1
                            ? _buildAlbum(theme)
                            : _buildFishShop(theme),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fishTabChip(String label, int tab, OceanTheme theme) {
    final sel = _fishTab == tab;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: sel ? Colors.white : theme.accentDark,
          ),
        ),
        selected: sel,
        selectedColor: theme.accent,
        backgroundColor: theme.header,
        showCheckmark: false,
        onSelected: (_) => setState(() => _fishTab = tab),
      ),
    );
  }

  Widget _buildFishScene(OceanTheme theme) {
    final phase = _fishPhase;
    final busy = phase == FishPhase.waiting ||
        phase == FishPhase.bite ||
        phase == FishPhase.reeling;

    String label = '';
    Color color = theme.accent;
    VoidCallback? action;
    String hint = '';

    switch (phase) {
      case FishPhase.idle:
      case FishPhase.result:
        label = _worms >= 1
            ? '🎣 Lançar anzol (-1 🪱)'
            : '🪱 Sem minhocas (1 a cada ${_wormsRegenSeconds}s)';
        color = _worms >= 1 ? theme.accent : Colors.grey;
        action = _worms >= 1 ? _castLine : null;
        hint = 'Vara Nv.$_rodLevel · compre iscas e melhore a vara na aba Loja.';
        break;
      case FishPhase.waiting:
        label = '🪝 Puxar (só quando fisgar!)';
        color = Colors.blueGrey;
        action = _hookFish;
        hint = 'Aguarde o ❗ aparecer. Puxar cedo demais assusta o peixe.';
        break;
      case FishPhase.bite:
        label = '❗ PUXAR!!';
        color = const Color(0xFFE65100);
        action = _hookFish;
        hint = 'Rápido! O peixe vai fugir!';
        break;
      case FishPhase.reeling:
        label = '🎣 PUXAR NA ZONA VERDE!';
        color = const Color(0xFF2E7D32);
        action = _pull;
        hint = 'Toque quando o cursor vermelho estiver na zona verde. '
            'Errou 3 vezes, o peixe escapa.';
        break;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          height: 200,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFB3E5FC), Color(0xFF0288D1), Color(0xFF01579B)],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: _buildSceneContent(theme),
        ),
        const SizedBox(height: 12),
        if (phase == FishPhase.reeling) ...[
          _buildReelBar(),
          const SizedBox(height: 12),
        ],
        _bigButton(label, color, action),
        const SizedBox(height: 8),
        Text(
          hint,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
        ),
        const SizedBox(height: 6),
        SwitchListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          activeColor: theme.accent,
          title: Text(
            'Usar Isca Especial (você tem $_baits)',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          subtitle: const Text(
            'Peixes raros ficam 3x mais comuns na próxima pescaria',
            style: TextStyle(fontSize: 11),
          ),
          value: _useBait,
          onChanged: busy ? null : (v) => setState(() => _useBait = v),
        ),
      ],
    );
  }

  Widget _bigButton(String label, Color color, VoidCallback? action) {
    return Opacity(
      opacity: action == null ? 0.5 : 1,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTapDown: action == null ? null : (_) => action(),
          child: Container(
            height: 58,
            alignment: Alignment.center,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 17,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSceneContent(OceanTheme theme) {
    const whiteBold = TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: 14,
    );
    switch (_fishPhase) {
      case FishPhase.idle:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🎣', style: TextStyle(fontSize: 64)),
              SizedBox(height: 6),
              Text('Lance o anzol e espere o peixe fisgar!', style: whiteBold),
            ],
          ),
        );
      case FishPhase.waiting:
        return AnimatedBuilder(
          animation: _bgCtrl,
          builder: (context, _) {
            final dy = math.sin(_bgCtrl.value * 2 * math.pi * 40) * 6;
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.translate(
                    offset: Offset(0, dy),
                    child: const Text('🪝', style: TextStyle(fontSize: 60)),
                  ),
                  const SizedBox(height: 6),
                  const Text('Esperando o peixe morder... 🫧', style: whiteBold),
                ],
              ),
            );
          },
        );
      case FishPhase.bite:
        return AnimatedBuilder(
          animation: _bgCtrl,
          builder: (context, _) {
            final s = 1 + 0.2 * math.sin(_bgCtrl.value * 2 * math.pi * 80);
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.scale(
                    scale: s,
                    child: const Text('❗', style: TextStyle(fontSize: 70)),
                  ),
                  const Text('FISGOU! PUXE AGORA!',
                      style: TextStyle(
                        color: Color(0xFFFFEB3B),
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      )),
                ],
              ),
            );
          },
        );
      case FishPhase.reeling:
        final f = _hooked;
        return AnimatedBuilder(
          animation: _cursorCtrl,
          builder: (context, _) {
            final shake = (_cursorCtrl.value - 0.5) * 36;
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.translate(
                    offset: Offset(shake, 0),
                    child: Text(
                      f == null ? '🐟' : '❓',
                      style: const TextStyle(fontSize: 60),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Acertos: $_hits/$_need', style: whiteBold),
                  Text(
                    List.generate(3, (i) => i < _lives ? '❤️' : '🖤').join(' '),
                    style: const TextStyle(fontSize: 20),
                  ),
                ],
              ),
            );
          },
        );
      case FishPhase.result:
        final f = _resultFish;
        if (f == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('💨', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 6),
                  Text(
                    _resultMsg,
                    textAlign: TextAlign.center,
                    style: whiteBold,
                  ),
                ],
              ),
            ),
          );
        }
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(f.emoji, style: const TextStyle(fontSize: 60)),
              Text(f.name, style: whiteBold),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: rarityColor(f.rarity),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  rarityName(f.rarity),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              Text(
                '+${_fmt(_resultReward)} 🐚',
                style: const TextStyle(
                  color: Color(0xFFFFEB3B),
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
              if (_resultNew)
                const Text(
                  '✨ Nova espécie! +2% de ganhos permanentes',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        );
    }
  }

  Widget _buildReelBar() {
    return AnimatedBuilder(
      animation: _cursorCtrl,
      builder: (context, _) => LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          return ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 42,
              color: Colors.blueGrey.shade100,
              child: Stack(
                children: [
                  Positioned(
                    left: _zoneStart * w,
                    top: 0,
                    bottom: 0,
                    width: _zoneW * w,
                    child: Container(color: const Color(0xFF66BB6A)),
                  ),
                  Positioned(
                    left: (_cursorCtrl.value * w - 3).clamp(0.0, w - 6),
                    top: 0,
                    bottom: 0,
                    width: 6,
                    child: Container(color: const Color(0xFFD32F2F)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAlbum(OceanTheme theme) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: theme.header,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            '📖 $_speciesDiscovered/$_totalSpecies espécies descobertas\n'
            'Bônus do álbum: +${_speciesDiscovered * 2}% de ganhos permanentes '
            '· Total de peixes: $_totalCatches',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: theme.accentDark,
            ),
          ),
        ),
        ...kFish.map((f) {
          final n = _caught[f.id] ?? 0;
          final found = n > 0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildRow(
              theme: theme,
              emoji: found ? f.emoji : '❓',
              title: found ? f.name : '???',
              subtitle: found
                  ? '${rarityName(f.rarity)} · ${f.hits} acerto${f.hits > 1 ? 's' : ''}'
                  : 'Ainda não pescado',
              priceLabel: found ? 'x$n' : '—',
              canAfford: found,
              onTap: () {},
            ),
          );
        }),
      ],
    );
  }

  Widget _buildFishShop(OceanTheme theme) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _buildRow(
          theme: theme,
          emoji: '🎣',
          title: 'Vara de Pesca (Nv.$_rodLevel/$_rodMaxLevel)',
          subtitle: 'Zona verde maior, fisga mais rápido e raros 15% mais comuns',
          priceLabel: _rodLevel >= _rodMaxLevel ? 'MAX' : '${_fmt(_rodCost)} 🐚',
          canAfford: _rodLevel < _rodMaxLevel && _perolas >= _rodCost,
          onTap: _buyRod,
        ),
        const SizedBox(height: 8),
        _buildRow(
          theme: theme,
          emoji: '🪱',
          title: 'Pote de Minhocas',
          subtitle: '+5 minhocas (máx. 30). Você tem $_worms',
          priceLabel: _worms >= 30 ? 'Cheio' : '${_fmt(_wormPackCost)} 🐚',
          canAfford: _worms < 30 && _perolas >= _wormPackCost,
          onTap: _buyWorms,
        ),
        const SizedBox(height: 8),
        _buildRow(
          theme: theme,
          emoji: '🧲',
          title: 'Isca Especial ($_baits)',
          subtitle: 'Raros, épicos e lendários 3x mais comuns em 1 pescaria',
          priceLabel: '${_fmt(_baitCost)} 🐚',
          canAfford: _perolas >= _baitCost,
          onTap: _buyBait,
        ),
        const SizedBox(height: 12),
        Text(
          '💡 Os preços acompanham a sua renda, então a pesca continua '
          'valendo a pena no fim do jogo.',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
        ),
      ],
    );
  }

  // ─────────── widgets genéricos ───────────

  Widget _sectionTitle(String text, OceanTheme theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13,
          letterSpacing: 1,
          color: theme.accent,
        ),
      ),
    );
  }

  Widget _buildRow({
    required OceanTheme theme,
    required String emoji,
    required String title,
    required String subtitle,
    required String priceLabel,
    required bool canAfford,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: canAfford ? onTap : null,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: canAfford
              ? LinearGradient(colors: [Colors.white, theme.header])
              : null,
          color: canAfford ? null : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: canAfford ? theme.accent : Colors.grey.shade300,
            width: canAfford ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: canAfford ? theme.header : Colors.grey.shade200,
              child: Text(emoji, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: canAfford ? theme.accent : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                priceLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBadge(String label, String value) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _theme.accent),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: _theme.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 17,
                  color: _theme.accentDark,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}