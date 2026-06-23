import 'package:flutter/material.dart';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();
  runApp(const WordQuestApp());
}

class WordQuestApp extends StatelessWidget {
  const WordQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Word Quest',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFF0A0A1A),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A1A2E),
          elevation: 0,
        ),
      ),
      home: const MainMenu(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  int totalScore = 0;
  int totalWordsFound = 0;
  int levelsCompleted = 0;
  int savedLevel = 1;
  int challengeLevel = 1;
  int quickLevel = 1;
  int dailyLevel = 1;
  int coins = 0;
  bool isSoundOn = true;
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadStats();
    _loadBannerAd();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _isAdLoaded = false;
        },
      ),
    );
    _bannerAd?.load();
  }

  Future<void> _loadStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        totalScore = prefs.getInt('totalScore') ?? 0;
        totalWordsFound = prefs.getInt('totalWordsFound') ?? 0;
        levelsCompleted = prefs.getInt('levelsCompleted') ?? 0;
        savedLevel = prefs.getInt('currentLevel') ?? 1;
        challengeLevel = prefs.getInt('challengeLevel') ?? 1;
        quickLevel = prefs.getInt('quickLevel') ?? 1;
        dailyLevel = prefs.getInt('dailyLevel') ?? 1;
        coins = prefs.getInt('coins') ?? 0;
      });
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF0A0A1A),
              const Color(0xFF1A1A2E),
              Colors.purple.shade900.withOpacity(0.3),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '🔍 WORD QUEST',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade900.withOpacity(0.3),
                            border: Border.all(color: Colors.amber, width: 1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Text('🪙', style: TextStyle(fontSize: 16)),
                              const SizedBox(width: 4),
                              Text(
                                '$coins',
                                style: const TextStyle(
                                  color: Colors.amber,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            isSoundOn ? Icons.volume_up : Icons.volume_off,
                            color: Colors.white,
                            size: 28,
                          ),
                          onPressed: () {
                            setState(() {
                              isSoundOn = !isSoundOn;
                            });
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.insights, color: Colors.amber, size: 28),
                          onPressed: () {
                            _showStatsDialog(context);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.purple.shade800, width: 1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem('⭐', totalScore.toString()),
                    _buildStatItem('📚', totalWordsFound.toString()),
                    _buildStatItem('🏆', levelsCompleted.toString()),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              const Text(
                'CHOOSE YOUR MODE',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                  letterSpacing: 2,
                ),
              ),
              
              const SizedBox(height: 16),
              
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _buildGameModeCard(
                      icon: '🎯',
                      title: 'CLASSIC MODE',
                      subtitle: 'Continue from Level $savedLevel',
                      color: Colors.purple,
                      onTap: () async {
                        await _loadStats();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => WordQuestHome(
                              mode: 'classic',
                              isSoundOn: isSoundOn,
                              startLevel: savedLevel,
                              coins: coins,
                            ),
                          ),
                        ).then((_) {
                          _loadStats();
                          setState(() {});
                        });
                      },
                    ),
                    
                    _buildGameModeCard(
                      icon: '🔥',
                      title: 'CHALLENGE MODE',
                      subtitle: 'Continue from Level $challengeLevel',
                      color: Colors.red,
                      onTap: () async {
                        await _loadStats();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => WordQuestHome(
                              mode: 'challenge',
                              isSoundOn: isSoundOn,
                              startLevel: challengeLevel,
                              coins: coins,
                            ),
                          ),
                        ).then((_) {
                          _loadStats();
                          setState(() {});
                        });
                      },
                    ),
                    
                    _buildGameModeCard(
                      icon: '📚',
                      title: 'CATEGORY MODE',
                      subtitle: 'Pick any category • 10 words',
                      color: Colors.green,
                      onTap: () {
                        _showCategoryPicker(context);
                      },
                    ),
                    
                    _buildGameModeCard(
                      icon: '⚡',
                      title: 'QUICK PLAY',
                      subtitle: 'Continue from Level $quickLevel',
                      color: Colors.orange,
                      onTap: () async {
                        await _loadStats();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => WordQuestHome(
                              mode: 'quick',
                              isSoundOn: isSoundOn,
                              startLevel: quickLevel,
                              coins: coins,
                            ),
                          ),
                        ).then((_) {
                          _loadStats();
                          setState(() {});
                        });
                      },
                    ),
                    
                    _buildGameModeCard(
                      icon: '🏅',
                      title: 'DAILY CHALLENGE',
                      subtitle: 'Continue from Level $dailyLevel',
                      color: Colors.amber,
                      onTap: () async {
                        await _loadStats();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => WordQuestHome(
                              mode: 'daily',
                              isSoundOn: isSoundOn,
                              startLevel: dailyLevel,
                              coins: coins,
                            ),
                          ),
                        ).then((_) {
                          _loadStats();
                          setState(() {});
                        });
                      },
                    ),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              
              if (_isAdLoaded && _bannerAd != null)
                Container(
                  height: 60,
                  alignment: Alignment.center,
                  child: AdWidget(ad: _bannerAd!),
                ),
              
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String icon, String value) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildGameModeCard({
    required String icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.2),
            color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Text(icon, style: const TextStyle(fontSize: 28)),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.grey.shade400,
            fontSize: 12,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 14),
        onTap: onTap,
      ),
    );
  }

  void _showStatsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('📊 YOUR STATS', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatsRow('🪙 Coins', coins.toString()),
            _buildStatsRow('⭐ Total Score', totalScore.toString()),
            _buildStatsRow('📚 Words Found', totalWordsFound.toString()),
            _buildStatsRow('🏆 Levels Completed', levelsCompleted.toString()),
            _buildStatsRow('📖 Progress', '${(levelsCompleted / 1500 * 100).toStringAsFixed(1)}%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showCategoryPicker(BuildContext context) {
    List<String> categories = [
      'Math', 'Science', 'History', 'Spelling',
      'Animals', 'Gardening', 'Cooking', 'Sports',
      'Seasons', 'Holidays', 'Weddings', 'Birthdays', 'Corporate'
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('📚 Pick a Category', style: TextStyle(color: Colors.white)),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              String category = categories[index];
              return ListTile(
                title: Text(category, style: const TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WordQuestHome(
                        mode: 'category',
                        isSoundOn: true,
                        startLevel: 1,
                        coins: coins,
                        selectedCategory: category,
                      ),
                    ),
                  ).then((_) {
                    _loadStats();
                  });
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// ==================== GAME CLASS ====================
class WordQuestHome extends StatefulWidget {
  final String mode;
  final bool isSoundOn;
  final int startLevel;
  final int coins;
  final String? selectedCategory;

  const WordQuestHome({
    super.key,
    required this.mode,
    required this.isSoundOn,
    required this.startLevel,
    required this.coins,
    this.selectedCategory,
  });

  @override
  State<WordQuestHome> createState() => _WordQuestHomeState();
}

class _WordQuestHomeState extends State<WordQuestHome> {
  int currentLevel = 1;
  int foundWords = 0;
  int totalScore = 0;
  int totalWordsFound = 0;
  int streakCount = 0;
  int bestStreak = 0;
  int levelsCompleted = 0;
  int coins = 0;
  int wordsToFind = 12;
  List<String> targetWords = [];
  List<String> foundWordsList = [];
  List<List<String>> grid = [];
  List<Offset> selectedCells = [];
  List<Offset> foundCells = [];
  bool isGameComplete = false;
  bool isLevelComplete = false;
  String currentCategory = '';
  String lastFoundWord = '';
  bool showFoundAnimation = false;
  List<String> unlockedAchievements = [];
  
  bool _isDragging = false;
  BannerAd? _gameBannerAd;
  bool _isGameAdLoaded = false;
  
  final Map<String, Color> categoryColors = {
    'Math': Colors.blue,
    'Science': Colors.green,
    'History': Colors.red,
    'Spelling': Colors.purple,
    'Animals': Colors.orange,
    'Gardening': Colors.lightGreen,
    'Cooking': Colors.amber,
    'Sports': Colors.cyan,
    'Seasons': Colors.teal,
    'Holidays': Colors.pink,
    'Weddings': Colors.pinkAccent,
    'Birthdays': Colors.deepOrange,
    'Corporate': Colors.indigo,
  };
  
  final Map<String, List<String>> wordBank = {
    'Math': [
      'ADD', 'SUB', 'SUM', 'TEN', 'ONE', 'TWO', 'SIX', 'FOUR', 'FIVE',
      'NINE', 'EIGHT', 'SEVEN', 'THREE', 'ZERO', 'COUNT', 'NUMBER',
      'PLUS', 'MINUS', 'TIMES', 'DIVIDE', 'EQUAL', 'ANGLE', 'SQUARE', 'CIRCLE',
      'FRACTION', 'DECIMAL', 'PROBLEM', 'SOLVE', 'CALCULATE', 'MEASURE',
      'MULTIPLY', 'SUBTRACT', 'ADDITION', 'EQUATION', 'VALUE'
    ],
    'Science': [
      'ATOM', 'CELL', 'STAR', 'MOON', 'SUN', 'PLANET', 'EARTH', 'WATER',
      'AIR', 'FIRE', 'SOIL', 'PLANT', 'TREE', 'FLOWER', 'ANIMAL', 'BIRD',
      'FISH', 'MAMMAL', 'INSECT', 'ENERGY', 'FORCE', 'MOTION', 'GRAVITY',
      'MAGNET', 'LIGHT', 'SOUND', 'HEAT', 'CLOUD', 'RAIN', 'SNOW', 'WIND',
      'STORM', 'VOLCANO', 'FOSSIL', 'DINOSAUR', 'MOLECULE', 'ELECTRON',
      'PROTON', 'ECOSYSTEM', 'ORBIT', 'SOLAR', 'NUCLEUS', 'ELECTRIC'
    ],
    'History': [
      'KING', 'QUEEN', 'EMPIRE', 'PYRAMID', 'TEMPLE', 'CASTLE', 'KNIGHT',
      'VIKING', 'ROMAN', 'EGYPT', 'GREECE', 'CHINA', 'INDIA', 'MAYA',
      'WAR', 'PEACE', 'TREATY', 'REVOLUTION', 'FREEDOM', 'EXPLORE',
      'DISCOVER', 'INVENTION', 'WRITING', 'WHEEL', 'TOOLS', 'CIVILIZATION',
      'DEMOCRACY', 'MONARCHY', 'REPUBLIC', 'ANCIENT', 'MODERN',
      'EMPIRE', 'COLONY', 'BATTLE', 'VICTORY'
    ],
    'Spelling': [
      'WORD', 'SPELL', 'LETTER', 'VOWEL', 'CONSONANT', 'SYLLABLE', 'RHYME',
      'READ', 'WRITE', 'BOOK', 'PAGE', 'SENTENCE', 'STORY', 'POEM', 'ALPHABET',
      'DICTIONARY', 'VOCABULARY', 'GRAMMAR', 'PUNCTUATION', 'PARAGRAPH',
      'COMPOSITION', 'LITERATURE', 'PRONOUNCE'
    ],
    'Animals': [
      'TIGER', 'LION', 'BEAR', 'WOLF', 'FOX', 'DEER', 'MOOSE', 'EAGLE',
      'HAWK', 'OWL', 'RAVEN', 'PARROT', 'PENGUIN', 'SWAN', 'SHARK', 'WHALE',
      'DOLPHIN', 'SEAL', 'OTTER', 'RABBIT', 'HORSE', 'GOAT', 'SHEEP', 'COW',
      'PIG', 'CHICKEN', 'DUCK', 'ELEPHANT', 'GIRAFFE', 'ZEBRA', 'MONKEY',
      'KANGAROO', 'PANDA', 'CHEETAH', 'LEOPARD', 'PUMA', 'JAGUAR'
    ],
    'Gardening': [
      'GROW', 'PLANT', 'SEED', 'SOIL', 'WATER', 'SUN', 'SHADE', 'FLOWER',
      'ROSE', 'LILY', 'TULIP', 'DAISY', 'SUNFLOWER', 'ORCHID', 'CACTUS',
      'TREE', 'BUSH', 'VINE', 'LEAF', 'STEM', 'ROOT', 'BLOOM', 'GARDEN',
      'YARD', 'POT', 'RAKE', 'HOE', 'SHOVEL', 'WATERING', 'FERTILIZER',
      'COMPOST', 'HARVEST', 'PRUNE', 'WEED', 'SPROUT'
    ],
    'Cooking': [
      'BAKE', 'ROAST', 'GRILL', 'STEAM', 'BOIL', 'FRY', 'SAUTE', 'CAKE',
      'BREAD', 'PASTA', 'RICE', 'BEANS', 'SOUP', 'STEW', 'SALAD', 'CHEF',
      'KITCHEN', 'OVEN', 'STOVE', 'KNIFE', 'SPOON', 'FORK', 'PLATE',
      'DELICIOUS', 'TASTY', 'SWEET', 'SALTY', 'SPICY', 'SOUR', 'BITTER',
      'INGREDIENT', 'RECIPE', 'FLAVOR', 'SAUCE', 'DESSERT'
    ],
    'Sports': [
      'RUN', 'JUMP', 'SWIM', 'KICK', 'PASS', 'SCORE', 'TEAM', 'PLAY',
      'TRAIN', 'COACH', 'STADIUM', 'COURT', 'FIELD', 'BASEBALL', 'BASKETBALL',
      'FOOTBALL', 'SOCCER', 'TENNIS', 'GOLF', 'HOCKEY', 'SKATE', 'SURF',
      'CLIMB', 'CYCLE', 'ROW', 'SAIL', 'CHAMPION', 'ATHLETE', 'VICTORY',
      'DEFEAT', 'MEDAL', 'OLYMPIC', 'RECORD'
    ],
    'Seasons': [
      'SPRING', 'SUMMER', 'AUTUMN', 'WINTER', 'SUNNY', 'RAINY', 'SNOWY',
      'WINDY', 'CLOUDY', 'STORMY', 'COLD', 'HOT', 'WARM', 'COOL',
      'LEAF', 'SNOWFLAKE', 'RAINBOW', 'SUNSET', 'SUNRISE', 'BREEZE',
      'TEMPERATURE', 'FORECAST', 'CLIMATE', 'SOLSTICE', 'EQUINOX'
    ],
    'Holidays': [
      'CHRISTMAS', 'HALLOWEEN', 'EASTER', 'THANKSGIVING', 'NEWYEAR',
      'VALENTINE', 'MEMORIAL', 'CANDY', 'PUMPKIN', 'TURKEY', 'EGG', 'TREE',
      'GIFT', 'PARTY', 'FEAST', 'CELEBRATE', 'TRADITION', 'FESTIVAL',
      'FIREWORKS', 'DECORATE', 'JOYFUL', 'GATHERING'
    ],
    'Weddings': [
      'BRIDE', 'GROOM', 'RING', 'VOW', 'LOVE', 'HEART', 'FLOWER', 'DRESS',
      'CAKE', 'DANCE', 'MUSIC', 'PHOTO', 'GUEST', 'HAPPY', 'UNITY', 'COUPLE',
      'CEREMONY', 'RECEPTION', 'BOQUET', 'VEIL', 'TUXEDO', 'ALTAR',
      'ETERNITY', 'FOREVER', 'ROMANCE', 'PROPOSAL', 'WEDDING'
    ],
    'Birthdays': [
      'BIRTHDAY', 'PARTY', 'CAKE', 'CANDLE', 'GIFT', 'BALLOON', 'CONFETTI',
      'SING', 'DANCE', 'GAME', 'FUN', 'HAPPY', 'WISH', 'DECORATE', 'CELEBRATE',
      'FRIEND', 'FAMILY', 'LOVE', 'JOY', 'LAUGH', 'SURPRISE', 'PRESENT',
      'INVITATION', 'CELEBRATION'
    ],
    'Corporate': [
      'TEAM', 'LEADER', 'MANAGER', 'OFFICE', 'MEETING', 'PROJECT', 'GOAL',
      'PLAN', 'STRATEGY', 'INNOVATE', 'CREATE', 'SOLVE', 'SUCCESS', 'VISION',
      'MISSION', 'VALUE', 'TRUST', 'HONOR', 'COLLABORATE', 'COMMUNICATE',
      'ACHIEVE', 'INSPIRE', 'MOTIVATE', 'LEAD', 'GROWTH', 'EXCELLENCE',
      'ENTREPRENEUR', 'INVESTMENT', 'STRATEGIC', 'INNOVATION'
    ]
  };
  
  final List<String> categoryNames = [
    'Math', 'Science', 'History', 'Spelling', 
    'Animals', 'Gardening', 'Cooking', 'Sports',
    'Seasons', 'Holidays',
    'Weddings', 'Birthdays', 'Corporate'
  ];
  
  final Random random = Random();
  int gridSize = 10;

  @override
  void initState() {
    super.initState();
    coins = widget.coins;
    _loadProgress();
    _loadGameBannerAd();
  }

  @override
  void dispose() {
    _gameBannerAd?.dispose();
    super.dispose();
  }

  void _loadGameBannerAd() {
    _gameBannerAd = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isGameAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _isGameAdLoaded = false;
        },
      ),
    );
    _gameBannerAd?.load();
  }
  
  Future<void> _loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        totalScore = prefs.getInt('totalScore') ?? 0;
        totalWordsFound = prefs.getInt('totalWordsFound') ?? 0;
        bestStreak = prefs.getInt('bestStreak') ?? 0;
        levelsCompleted = prefs.getInt('levelsCompleted') ?? 0;
        coins = prefs.getInt('coins') ?? widget.coins;
        String? savedAchievements = prefs.getString('achievements');
        if (savedAchievements != null) {
          unlockedAchievements = savedAchievements.split(',');
        }
        currentLevel = widget.startLevel;
      });
      _startLevel(currentLevel);
    } catch (e) {
      _startLevel(widget.startLevel);
    }
  }
  
  Future<void> _saveProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Save global stats
      await prefs.setInt('totalScore', totalScore);
      await prefs.setInt('totalWordsFound', totalWordsFound);
      await prefs.setInt('bestStreak', bestStreak);
      await prefs.setInt('levelsCompleted', levelsCompleted);
      await prefs.setInt('coins', coins);
      
      // Save mode-specific levels - ALL MODES!
      if (widget.mode == 'classic') {
        await prefs.setInt('currentLevel', currentLevel);
      } else if (widget.mode == 'challenge') {
        await prefs.setInt('challengeLevel', currentLevel);
      } else if (widget.mode == 'quick') {
        await prefs.setInt('quickLevel', currentLevel);
      } else if (widget.mode == 'daily') {
        await prefs.setInt('dailyLevel', currentLevel);
      }
      
      if (unlockedAchievements.isNotEmpty) {
        await prefs.setString('achievements', unlockedAchievements.join(','));
      }
    } catch (e) {}
  }
  
  void _startLevel(int level) {
    setState(() {
      currentLevel = level;
      foundWords = 0;
      foundWordsList = [];
      selectedCells = [];
      foundCells = [];
      isLevelComplete = false;
      isGameComplete = false;
      lastFoundWord = '';
      showFoundAnimation = false;
      
      if (widget.mode == 'challenge') {
        wordsToFind = 12 + (level % 4);
      } else if (widget.mode == 'daily') {
        wordsToFind = 12;
      } else if (widget.mode == 'quick') {
        wordsToFind = 10;
      } else {
        if (level <= 100) wordsToFind = 10;
        else if (level <= 300) wordsToFind = 11;
        else if (level <= 600) wordsToFind = 12;
        else if (level <= 900) wordsToFind = 13;
        else wordsToFind = 14;
      }
      
      int wordLength;
      if (widget.mode == 'challenge') {
        wordLength = 6 + (level % 3);
      } else if (widget.mode == 'quick') {
        wordLength = 5 + (level % 2);
      } else {
        if (level <= 100) wordLength = 5;
        else if (level <= 300) wordLength = 6;
        else if (level <= 600) wordLength = 7;
        else if (level <= 900) wordLength = 8;
        else wordLength = 9;
      }
      
      String category;
      if (widget.mode == 'category' && widget.selectedCategory != null) {
        category = widget.selectedCategory!;
      } else {
        int categoryIndex = (level - 1) % categoryNames.length;
        category = categoryNames[categoryIndex];
      }
      currentCategory = category;
      
      List<String> words = List.from(wordBank[currentCategory]!);
      List<String> filteredWords = words.where((w) => 
        w.length >= wordLength && w.length <= wordLength + 1
      ).toList();
      
      if (filteredWords.length < wordsToFind) {
        filteredWords = words.where((w) => w.length >= 5).toList();
      }
      
      filteredWords.shuffle(random);
      targetWords = filteredWords.take(wordsToFind).toList();
      
      while (targetWords.length < wordsToFind) {
        List<String> allWords = [];
        wordBank.values.forEach((list) => allWords.addAll(list));
        allWords = allWords.where((w) => w.length >= 5).toList();
        allWords.shuffle(random);
        String backup = allWords.firstWhere((w) => !targetWords.contains(w));
        targetWords.add(backup);
      }
      
      gridSize = 10;
      grid = _generateGrid(targetWords);
      _checkAchievements();
      
      // Save when starting a new level
      _saveProgress();
    });
  }
  
  List<List<String>> _generateGrid(List<String> words) {
    List<List<String>> newGrid = List.generate(
      gridSize,
      (_) => List.generate(gridSize, (_) => ' ')
    );
    
    List<List<int>> directions = [
      [0, 1], [1, 0], [1, 1], [1, -1],
      [0, -1], [-1, 0], [-1, -1], [-1, 1]
    ];
    
    for (String word in words) {
      bool placed = false;
      int attempts = 0;
      
      while (!placed && attempts < 2000) {
        attempts++;
        List<int> dir = directions[random.nextInt(directions.length)];
        int maxRow = gridSize - word.length * dir[0].abs();
        int maxCol = gridSize - word.length * dir[1].abs();
        
        if (maxRow < 0 || maxCol < 0) continue;
        
        int row = random.nextInt(maxRow + 1);
        int col = random.nextInt(maxCol + 1);
        
        bool canPlace = true;
        for (int i = 0; i < word.length; i++) {
          int r = row + i * dir[0];
          int c = col + i * dir[1];
          if (r < 0 || r >= gridSize || c < 0 || c >= gridSize) {
            canPlace = false;
            break;
          }
          if (newGrid[r][c] != ' ' && newGrid[r][c] != word[i]) {
            canPlace = false;
            break;
          }
        }
        
        if (canPlace) {
          for (int i = 0; i < word.length; i++) {
            int r = row + i * dir[0];
            int c = col + i * dir[1];
            newGrid[r][c] = word[i];
          }
          placed = true;
        }
      }
      
      if (!placed) {
        for (int i = 0; i < word.length && i < gridSize; i++) {
          newGrid[0][i] = word[i];
        }
      }
    }
    
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (newGrid[r][c] == ' ') {
          newGrid[r][c] = String.fromCharCode(65 + random.nextInt(26));
        }
      }
    }
    
    return newGrid;
  }
  
  void _useHint() {
    if (coins < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Not enough coins! Find more words to earn coins.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    List<String> unfoundWords = targetWords.where((w) => !foundWordsList.contains(w)).toList();
    if (unfoundWords.isEmpty) return;

    setState(() {
      coins -= 5;
      String hintWord = unfoundWords[random.nextInt(unfoundWords.length)];
      _showHintDialog(hintWord);
      _saveProgress();
    });
  }

  void _showHintDialog(String word) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('💡 HINT!', style: TextStyle(color: Colors.amber)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lightbulb, color: Colors.amber, size: 64),
            const SizedBox(height: 8),
            Text(
              'Look for: $word',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'It has ${word.length} letters',
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Try looking for: ${word[0]}...${word[word.length - 1]}',
                style: const TextStyle(color: Colors.green, fontSize: 16),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }
  
  void _handleCellTap(int row, int col) {
    if (isLevelComplete || isGameComplete) return;
    if (row < 0 || row >= grid.length || col < 0 || col >= grid.length) return;
    
    setState(() {
      Offset tapped = Offset(row.toDouble(), col.toDouble());
      
      int index = selectedCells.indexWhere((cell) => cell.dx == row && cell.dy == col);
      
      if (index != -1) {
        selectedCells = selectedCells.sublist(0, index);
      } else {
        if (selectedCells.isNotEmpty) {
          Offset last = selectedCells.last;
          double dr = (row - last.dx).abs();
          double dc = (col - last.dy).abs();
          
          bool isAdjacent = (dr <= 1 && dc <= 1 && !(dr == 0 && dc == 0));
          if (!isAdjacent) {
            selectedCells = [];
          }
        }
        selectedCells.add(tapped);
        
        String word = '';
        for (Offset cell in selectedCells) {
          int r = cell.dx.toInt();
          int c = cell.dy.toInt();
          if (r >= 0 && r < grid.length && c >= 0 && c < grid.length) {
            word += grid[r][c];
          }
        }
        
        for (String targetWord in targetWords) {
          if (word == targetWord && !foundWordsList.contains(targetWord)) {
            _wordFound(targetWord);
            break;
          }
        }
        
        int maxLen = targetWords.map((w) => w.length).reduce((a, b) => a > b ? a : b);
        if (selectedCells.length > maxLen) {
          selectedCells = [];
        }
      }
    });
  }
  
  void _handleDragStart(int row, int col) {
    if (isLevelComplete || isGameComplete) return;
    if (row < 0 || row >= grid.length || col < 0 || col >= grid.length) return;
    
    setState(() {
      _isDragging = true;
      selectedCells = [Offset(row.toDouble(), col.toDouble())];
    });
  }

  void _handleDragUpdate(int row, int col) {
    if (!_isDragging || isLevelComplete || isGameComplete) return;
    if (row < 0 || row >= grid.length || col < 0 || col >= grid.length) return;
    
    setState(() {
      if (selectedCells.isNotEmpty) {
        Offset last = selectedCells.last;
        double dr = (row - last.dx).abs();
        double dc = (col - last.dy).abs();
        
        if (dr <= 1 && dc <= 1 && !(dr == 0 && dc == 0)) {
          bool alreadySelected = selectedCells.any(
            (cell) => cell.dx == row && cell.dy == col
          );
          if (!alreadySelected) {
            selectedCells.add(Offset(row.toDouble(), col.toDouble()));
            
            String word = '';
            for (Offset cell in selectedCells) {
              int r = cell.dx.toInt();
              int c = cell.dy.toInt();
              if (r >= 0 && r < grid.length && c >= 0 && c < grid.length) {
                word += grid[r][c];
              }
            }
            
            for (String targetWord in targetWords) {
              if (word == targetWord && !foundWordsList.contains(targetWord)) {
                _wordFound(targetWord);
                return;
              }
            }
            
            int maxLen = targetWords.map((w) => w.length).reduce((a, b) => a > b ? a : b);
            if (selectedCells.length > maxLen) {
              selectedCells = [];
            }
          }
        }
      }
    });
  }

  void _handleDragEnd() {
    setState(() {
      _isDragging = false;
    });
  }

  void _wordFound(String targetWord) {
    setState(() {
      foundWordsList.add(targetWord);
      foundWords++;
      totalScore += 10 * currentLevel;
      totalWordsFound++;
      coins += 2;
      streakCount++;
      if (streakCount > bestStreak) {
        bestStreak = streakCount;
      }
      lastFoundWord = targetWord;
      showFoundAnimation = true;
      
      for (Offset cell in selectedCells) {
        foundCells.add(cell);
      }
      
      selectedCells = [];
      _saveProgress();
      
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          setState(() {
            showFoundAnimation = false;
          });
        }
      });
      
      if (foundWords == targetWords.length) {
        isLevelComplete = true;
        levelsCompleted++;
        _saveProgress();
        _showLevelCompleteDialog();
      }
    });
  }
  
  void _checkAchievements() {
    if (totalWordsFound >= 10 && !unlockedAchievements.contains('word_master')) {
      unlockedAchievements.add('word_master');
      _showAchievementDialog('🏅 Word Master', 'Found 10 words!');
    }
    if (totalWordsFound >= 50 && !unlockedAchievements.contains('word_scholar')) {
      unlockedAchievements.add('word_scholar');
      _showAchievementDialog('🎓 Word Scholar', 'Found 50 words!');
    }
    if (totalWordsFound >= 100 && !unlockedAchievements.contains('word_expert')) {
      unlockedAchievements.add('word_expert');
      _showAchievementDialog('🌟 Word Expert', 'Found 100 words!');
    }
    if (totalWordsFound >= 500 && !unlockedAchievements.contains('word_legend')) {
      unlockedAchievements.add('word_legend');
      _showAchievementDialog('👑 Word Legend', 'Found 500 words!');
    }
    if (totalWordsFound >= 1000 && !unlockedAchievements.contains('word_god')) {
      unlockedAchievements.add('word_god');
      _showAchievementDialog('⚡ Word God', 'Found 1000 words!');
    }
    if (levelsCompleted >= 10 && !unlockedAchievements.contains('level_10')) {
      unlockedAchievements.add('level_10');
      _showAchievementDialog('🏆 Level 10', 'Completed 10 levels!');
    }
    if (levelsCompleted >= 50 && !unlockedAchievements.contains('level_50')) {
      unlockedAchievements.add('level_50');
      _showAchievementDialog('🏆 Level 50', 'Completed 50 levels!');
    }
    if (levelsCompleted >= 100 && !unlockedAchievements.contains('level_100')) {
      unlockedAchievements.add('level_100');
      _showAchievementDialog('🏆 Level 100', 'Completed 100 levels!');
    }
    if (levelsCompleted >= 500 && !unlockedAchievements.contains('level_500')) {
      unlockedAchievements.add('level_500');
      _showAchievementDialog('🏆 Level 500', 'Completed 500 levels!');
    }
    if (bestStreak >= 5 && !unlockedAchievements.contains('streak_5')) {
      unlockedAchievements.add('streak_5');
      _showAchievementDialog('🔥 Streak 5', 'Found 5 words in a row!');
    }
    if (bestStreak >= 10 && !unlockedAchievements.contains('streak_10')) {
      unlockedAchievements.add('streak_10');
      _showAchievementDialog('🔥 Streak 10', 'Found 10 words in a row!');
    }
    if (bestStreak >= 20 && !unlockedAchievements.contains('streak_20')) {
      unlockedAchievements.add('streak_20');
      _showAchievementDialog('🔥 Streak 20', 'Found 20 words in a row!');
    }
    if (coins >= 50 && !unlockedAchievements.contains('coin_collector')) {
      unlockedAchievements.add('coin_collector');
      _showAchievementDialog('🪙 Coin Collector', 'Earned 50 coins!');
    }
    if (coins >= 100 && !unlockedAchievements.contains('coin_master')) {
      unlockedAchievements.add('coin_master');
      _showAchievementDialog('🪙 Coin Master', 'Earned 100 coins!');
    }
  }
  
  void _showAchievementDialog(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: Row(
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 32),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(color: Colors.amber)),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Awesome!', style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }
  
  void _showLevelCompleteDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('🏆 LEVEL COMPLETE!', style: TextStyle(color: Colors.amber)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 64),
            const SizedBox(height: 8),
            Text('Level $currentLevel Complete!', style: const TextStyle(color: Colors.white, fontSize: 20)),
            const SizedBox(height: 4),
            Text('Category: $currentCategory', style: const TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 4),
            Text('Words: ${foundWordsList.length}', style: const TextStyle(color: Colors.green, fontSize: 14)),
            const SizedBox(height: 8),
            Text('Score: ${10 * currentLevel * foundWordsList.length}', style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold)),
            Text('🪙 +${foundWordsList.length * 2} coins', style: const TextStyle(color: Colors.amber, fontSize: 16)),
            if (streakCount > 0)
              Text('🔥 Streak: $streakCount', style: const TextStyle(color: Colors.orange, fontSize: 14)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (currentLevel < 1500) {
                _startLevel(currentLevel + 1);
              } else {
                setState(() => isGameComplete = true);
              }
            },
            child: const Text('Next Level ➡️', style: TextStyle(color: Colors.blue)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('🏠 Menu', style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.mode.toUpperCase(),
          style: const TextStyle(fontSize: 14),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1A1A2E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            _saveProgress();
            Navigator.pop(context);
          },
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.amber.shade900.withOpacity(0.3),
              border: Border.all(color: Colors.amber, width: 1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Text('🪙', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
                Text(
                  '$coins',
                  style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              widget.isSoundOn ? Icons.volume_up : Icons.volume_off,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () {},
          ),
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.purple.shade800,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Lvl $currentLevel',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: isGameComplete ? _buildGameComplete() : _buildGame(),
    );
  }
  
  Widget _buildGame() {
    if (grid.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    
    final screenWidth = MediaQuery.of(context).size.width;
    final isPhone = screenWidth < 600;
    
    double cellSize;
    if (isPhone) {
      double availableWidth = screenWidth - 32;
      cellSize = availableWidth / gridSize;
      if (cellSize > 36) cellSize = 36;
      if (cellSize < 20) cellSize = 20;
    } else {
      cellSize = 40;
    }
    
    Color categoryColor = categoryColors[currentCategory] ?? Colors.purple;
    
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A2E),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: categoryColor.withOpacity(0.2),
                            border: Border.all(color: categoryColor, width: 0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '📚 $currentCategory',
                            style: TextStyle(
                              color: categoryColor, 
                              fontSize: isPhone ? 9 : 12, 
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            if (showFoundAnimation && lastFoundWord.isNotEmpty)
                              Container(
                                margin: const EdgeInsets.only(right: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade900,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '✅ $lastFoundWord!',
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            Text(
                              '⭐ $totalScore',
                              style: TextStyle(
                                color: Colors.amber, 
                                fontSize: isPhone ? 11 : 14, 
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  Container(
                    padding: const EdgeInsets.all(6),
                    margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A2E),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: categoryColor, width: 0.5),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Find ${targetWords.length} words',
                              style: TextStyle(
                                fontSize: isPhone ? 10 : 12,
                                color: Colors.grey,
                              ),
                            ),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade800,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '${targetWords.length}',
                                    style: TextStyle(
                                      color: Colors.amber,
                                      fontSize: isPhone ? 8 : 10,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: _useHint,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade900.withOpacity(0.3),
                                      border: Border.all(color: Colors.amber, width: 0.5),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        const Text('💡', style: TextStyle(fontSize: 12)),
                                        const SizedBox(width: 2),
                                        Text(
                                          '5🪙',
                                          style: TextStyle(
                                            color: Colors.amber,
                                            fontSize: isPhone ? 7 : 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Wrap(
                          spacing: 4,
                          runSpacing: 2,
                          alignment: WrapAlignment.center,
                          children: targetWords.map((word) {
                            bool isFound = foundWordsList.contains(word);
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              decoration: BoxDecoration(
                                color: isFound ? Colors.green.shade900 : Colors.grey.shade900,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: isFound ? Colors.green : Colors.grey.shade700,
                                  width: 0.5,
                                ),
                              ),
                              child: Text(
                                isFound ? '✅ $word' : '⬜ $word',
                                style: TextStyle(
                                  color: isFound ? Colors.green.shade300 : Colors.white,
                                  fontSize: isPhone ? 8 : 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Found: $foundWords / ${targetWords.length}',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isPhone ? 9 : 11,
                              ),
                            ),
                            if (streakCount > 0)
                              Text(
                                '🔥 $streakCount',
                                style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: isPhone ? 9 : 11,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A2E),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: categoryColor.withOpacity(0.3), width: 0.5),
                    ),
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: gridSize,
                        childAspectRatio: 1,
                        mainAxisSpacing: 1.5,
                        crossAxisSpacing: 1.5,
                      ),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: gridSize * gridSize,
                      itemBuilder: (context, index) {
                        int row = index ~/ gridSize;
                        int col = index % gridSize;
                        bool isSelected = selectedCells.any(
                          (cell) => cell.dx == row && cell.dy == col
                        );
                        bool isFound = foundCells.any(
                          (cell) => cell.dx == row && cell.dy == col
                        );
                        
                        return GestureDetector(
                          onTap: () => _handleCellTap(row, col),
                          onPanStart: (details) {
                            _handleDragStart(row, col);
                          },
                          onPanUpdate: (details) {
                            final RenderBox box = context.findRenderObject() as RenderBox;
                            final Offset localPosition = box.globalToLocal(details.globalPosition);
                            final double cellWidth = box.size.width / gridSize;
                            final double cellHeight = box.size.height / gridSize;
                            final int newRow = (localPosition.dy / cellHeight).floor();
                            final int newCol = (localPosition.dx / cellWidth).floor();
                            _handleDragUpdate(newRow, newCol);
                          },
                          onPanEnd: (details) {
                            _handleDragEnd();
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isFound 
                                ? Colors.green.shade800
                                : isSelected 
                                  ? Colors.purple.shade400
                                  : const Color(0xFF2A2A4E),
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(
                                color: isFound 
                                  ? Colors.green.shade400
                                  : isSelected 
                                    ? Colors.purple.shade200
                                    : const Color(0xFF3A3A6E),
                                width: 0.5,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                grid[row][col],
                                style: TextStyle(
                                  color: isFound 
                                    ? Colors.green.shade200
                                    : isSelected 
                                      ? Colors.white 
                                      : Colors.grey.shade300,
                                  fontSize: cellSize * 0.45,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  
                  const SizedBox(height: 4),
                  
                  if (isLevelComplete)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (currentLevel < 1500) {
                            _startLevel(currentLevel + 1);
                          } else {
                            setState(() => isGameComplete = true);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple.shade700,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          minimumSize: const Size(double.infinity, 40),
                        ),
                        icon: const Icon(Icons.arrow_forward, color: Colors.white, size: 16),
                        label: const Text(
                          'Next Level ➡️',
                          style: TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  
                  if (!isLevelComplete && !isGameComplete)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade900,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '🔍 Find ${targetWords.length - foundWords} more word${targetWords.length - foundWords > 1 ? 's' : ''}',
                          style: TextStyle(
                            color: categoryColor, 
                            fontSize: isPhone ? 10 : 12,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ),
        if (_isGameAdLoaded && _gameBannerAd != null)
          Container(
            height: 60,
            alignment: Alignment.center,
            child: AdWidget(ad: _gameBannerAd!),
          ),
      ],
    );
  }
  
  Widget _buildGameComplete() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🎮🏆🎮', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 16),
          const Text(
            'YOU BEAT ALL 1500 LEVELS!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.amber,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text('Final Score: $totalScore', style: const TextStyle(fontSize: 20, color: Colors.white)),
          const SizedBox(height: 8),
          Text('Words Found: $totalWordsFound', style: const TextStyle(fontSize: 16, color: Colors.white)),
          const SizedBox(height: 8),
          Text('🪙 Coins: $coins', style: const TextStyle(fontSize: 16, color: Colors.amber)),
          const SizedBox(height: 8),
          Text('Achievements: ${unlockedAchievements.length}', style: const TextStyle(fontSize: 16, color: Colors.amber)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple.shade700,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.home, color: Colors.white),
            label: const Text('🏠 Main Menu', style: TextStyle(fontSize: 16, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}