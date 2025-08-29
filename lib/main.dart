import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

void main() {
  runApp(const BingoApp());
}

const goodColor = Color.fromARGB(255, 126, 205, 81);
const badColor = Color.fromARGB(255, 149, 59, 10);
const appBarColor = goodColor;
const appBarTextColor = Colors.white;
const backGroundColor = Colors.transparent;
const popupBackGroundColor = Color.fromARGB(255, 239, 138, 79);
const popupTextColor = Color.fromARGB(255, 255, 184, 144);
var mainTextColor = Colors.grey[100];
const boxTextColor = Colors.white;

const titleText = '⛰️🌲 Carter Caves Bingo 🛶💍';

class BingoApp extends StatelessWidget {
  const BingoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Carter Caves Bingo',
      theme: ThemeData(
        scaffoldBackgroundColor: backGroundColor,
        textTheme: ThemeData.light().textTheme.copyWith(
              // Dialog headline
              headlineSmall: TextStyle(
                  // Custom text style for app bar title
                  fontSize: 24.0,
                  fontWeight: FontWeight.bold,
                  color: mainTextColor),
              bodyMedium: TextStyle(
                fontSize: 18,
                color: mainTextColor,
              ),
            ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            foregroundColor: badColor, // Text color in normal state
          ),
        ),
        appBarTheme: ThemeData.light().appBarTheme.copyWith(
              backgroundColor: appBarColor,
              toolbarHeight: 70,
              centerTitle: true,
              titleTextStyle: const TextStyle(
                color: appBarTextColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                overflow: TextOverflow.visible, // Allow text to expand
              ),
            ),
      ),
      home: const BingoScreen(),
    );
  }
}

class BingoScreen extends StatefulWidget {
  const BingoScreen({super.key});

  @override
  BingoScreenState createState() => BingoScreenState();
}

class BingoScreenState extends State<BingoScreen> {
  static const List<String> shortDescriptions = [
    'Caleb\nproposes\non hike 🤵',
    'Ella\nscreams 😱',
    'Ella\ncries\n🥹',
    'Parent\ncries\n😢',
    'Ella not\ndressed\nup 👕',
    'Losing\nring\nscare 🫢',
    'Caleb\nrubs\nnipples 🧞',
    'So\nzesty\n💅',
    'Parents\nargue\nboard game ♠️',
    'Aimee\nheadache\n🤯',
    'Ella\nbathroom\ntoo long 🚺',
    'Kayak\ncalled\ncanoe 🛶',
    'Free\nSpace!\nElla yes 💍',
    'Hotel\ntoilet\nclogged 🪠',
    'Benjamin\noff iPad 📵',
    'Leni\nallergic\nreaction 🥔',
    'Leni\npoops\n2+ times 💩',
    'Capsize\nown\nboat 💦',
    'Capsize\nother\'s\nboat 😈',
    'Tick\nfound\n🪳',
    'Ella\nwifi\npeeved 🛜',
    'Political\ndiscussion\n🦏',
    'Boys vs\ngirls\ncomp ⚔️',
    'It\nrains\n🌧️',
    'Girls\nlate\nnight 🌑',
  ];

  static const List<String> longDescriptions = [
    'Caleb proposes to Ella during the hike.',
    'Ella screams loudly. (Probably when proposed to)',
    'Ella cries. (Probably because of the proposal)',
    'One of the parents cries.',
    'Ella mentions she was not dressed up enough.',
    'There is a scare about losing the ring.',
    'Caleb rubs his nipples as a joke.',
    'Someone (probably Ella to Caleb) says, "Why are you so zesty??? 💅".',
    'Parents get into an argument about or during a board game.',
    'Aimee has a bad headache.',
    'Ella takes way too long in the bathroom. (Probably with skin care products)',
    'Someone mistakenly calls a kayak a canoe.',
    'Free space! Ella says yes.',
    'The hotel toilet gets clogged by someone.',
    'Benjamin is told to get off his iPad.',
    'Leni has an allergic reaction.',
    'Leni poops two or more times in a single day.',
    'Someone capsizes their own boat.',
    'Someone capsizes another person\'s boat.',
    'Someone finds a tick on themselves.',
    'Ella gets annoyed about the slow wifi.',
    'An uncomfortable political discussion happens.',
    'There is some kind of boys vs girls competition.',
    'It rains on the group during the trip.',
    'The girls stay up late yapping.',
  ];

  List<bool> squareStates = List<bool>.filled(25, false);
  late Map<int, int>? randomMapping = null;

  @override
  void initState() {
    super.initState();
    _loadSquareStates();
    squareStates[12] = true;
  }

  Future<void> _loadSquareStates() async {
    final prefs = await SharedPreferences.getInstance();

    // Load square pressed states
    List<String>? storedStates = prefs.getStringList('squareStates');
    if (storedStates != null) {
      setState(() {
        squareStates = storedStates.map((state) => state == 'true').toList();
      });
    }

    // Load mapping for randomizing squares
    // Retrieve the map
    Map<int, int>? retrievedMapping = await retrieveMapFromPreferences();
    if (retrievedMapping != null) {
      setState(() {
        randomMapping = retrievedMapping;
      });
    } else {
      setState(() {
        randomMapping = generateUniqueMapping();
      });

      await storeMapInPreferences(randomMapping!);
    }
  }

  Future<void> _saveSquareStates() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'squareStates',
      squareStates.map((state) => state.toString()).toList(),
    );
  }

  void _toggleSquare(int index) {
    Vibration.vibrate(duration: 5);
    setState(() {
      squareStates[index] = !squareStates[index];
    });
    _saveSquareStates();
  }

  void _showDescriptionDialog(int index) {
    if (randomMapping != null) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: popupBackGroundColor,
            title: Text(
              shortDescriptions[randomMapping![index]!].replaceAll('\n', ' '),
            ),
            content: Text(
              longDescriptions[randomMapping![index]!],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/wood_background.jpg"),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(titleText),
        ),
        body: Column(
          children: [
            const SizedBox(height: 8),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: 4.0,
                          mainAxisSpacing: 4.0,
                        ),
                        itemCount: 25,
                        itemBuilder: (context, index) {
                          bool isActive = squareStates[index];
                          return GestureDetector(
                            onTap: () => _toggleSquare(index),
                            onLongPress: () {
                              Vibration.vibrate(duration: 20);
                              randomMapping != null
                                  ? _showDescriptionDialog(index)
                                  : null;
                            },
                            child: BingoGridSquare(
                                isActive: isActive,
                                randomMapping: randomMapping,
                                shortDescriptions: shortDescriptions,
                                index: index),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Bingos:',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_calculateBingos(squareStates)}',
                      style: const TextStyle(
                          fontSize: 48, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text(
                'Long press a square for full description',
                style: TextStyle(fontSize: 16),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class BingoGridSquare extends StatelessWidget {
  const BingoGridSquare({
    super.key,
    required this.isActive,
    required this.randomMapping,
    required this.shortDescriptions,
    required this.index,
  });

  final bool isActive;
  final Map<int, int>? randomMapping;
  final List<String> shortDescriptions;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isActive ? goodColor : badColor,
        borderRadius: BorderRadius.circular(4.0),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4.0,
            offset: Offset(2, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Text(
            randomMapping != null
                ? shortDescriptions[randomMapping![index]!]
                : '',
            style: const TextStyle(
              color: boxTextColor,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

/// Function to calculate the number of bingos
int _calculateBingos(List<bool> squareStates) {
  // Define bingo patterns: rows, columns, diagonals
  const List<List<int>> bingoPatterns = [
    // Rows
    [0, 1, 2, 3, 4],
    [5, 6, 7, 8, 9],
    [10, 11, 12, 13, 14],
    [15, 16, 17, 18, 19],
    [20, 21, 22, 23, 24],
    // Columns
    [0, 5, 10, 15, 20],
    [1, 6, 11, 16, 21],
    [2, 7, 12, 17, 22],
    [3, 8, 13, 18, 23],
    [4, 9, 14, 19, 24],
    // Diagonals
    [0, 6, 12, 18, 24],
    [4, 8, 12, 16, 20],
  ];

  int bingos = 0;

  for (var pattern in bingoPatterns) {
    if (pattern.every((index) => squareStates[index])) {
      bingos++;
    }
  }

  return bingos;
}

// Generate a random map
Map<int, int> generateUniqueMapping() {
  List<int> availableNumbers = List.generate(25, (index) => index);
  Map<int, int> mapping = {};

  mapping[12] = 12; // Fixed mapping
  availableNumbers.remove(12);

  final random = Random();
  for (int i = 0; i < 25; i++) {
    if (i == 12) continue;

    int randomIndex = random.nextInt(availableNumbers.length);
    mapping[i] = availableNumbers[randomIndex];
    availableNumbers.removeAt(randomIndex);
  }

  return mapping;
}

// Store the map in SharedPreferences
Future<void> storeMapInPreferences(Map<int, int> mapping) async {
  final prefs = await SharedPreferences.getInstance();
  // Convert keys to strings for JSON compatibility
  String jsonString =
      jsonEncode(mapping.map((key, value) => MapEntry(key.toString(), value)));
  await prefs.setString('randomMapping', jsonString);
}

// Retrieve the map from SharedPreferences
Future<Map<int, int>?> retrieveMapFromPreferences() async {
  final prefs = await SharedPreferences.getInstance();
  String? jsonString = prefs.getString('randomMapping');
  if (jsonString == null) return null;

  // Decode JSON and convert keys back to integers
  Map<String, dynamic> stringKeyMap = jsonDecode(jsonString);
  return stringKeyMap.map((key, value) => MapEntry(int.parse(key), value));
}
