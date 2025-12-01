import 'dart:convert';
import 'dart:math';

import 'package:christmas_bingo/components/bingo_square.dart';
import 'package:christmas_bingo/utils/bingo_controller.dart';
import 'package:christmas_bingo/utils/bingo_options.dart';
import 'package:christmas_bingo/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

void main() {
  runApp(const GetMaterialApp(home: BingoApp()));
}

class BingoApp extends StatelessWidget {
  const BingoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Christmas Bingo',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.red.shade100,
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            textStyle: const TextStyle(
              fontSize: normalFontSize,
              fontWeight: FontWeight.bold,
            ),
            foregroundColor: Colors.red[600], // Text color in normal state
          ),
        ),
        appBarTheme: ThemeData.light().appBarTheme.copyWith(
              backgroundColor: Colors.green,
              toolbarHeight: 70,
              centerTitle: true,
              titleTextStyle: const TextStyle(
                color: Colors.white,
                fontSize: titleFontSize,
                fontWeight: FontWeight.bold,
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
  List<bool> squareStates = List<bool>.filled(gridCount, false);
  Map<int, int>? randomMapping;

  final BingoController controller = Get.put(BingoController());

  final String squareStateLabel = 'squareStates';

  @override
  void initState() {
    super.initState();
    _loadSquareStates();
    squareStates[freeSpace] = true;
  }

  Future<void> _loadSquareStates() async {
    final prefs = await SharedPreferences.getInstance();

    // Load square pressed states
    List<String>? storedStates = prefs.getStringList(squareStateLabel);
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
      squareStateLabel,
      squareStates.map((state) => state.toString()).toList(),
    );
  }

  void _toggleSquare(int index) {
    Vibration.vibrate(duration: shortVibe);
    squareStates[index] = !squareStates[index];

    _saveSquareStates();
    controller.score = _calculateScore(squareStates);
    setState(() {});
  }

  void _showDescriptionDialog(int index) {
    Vibration.vibrate(duration: longVibe);
    if (randomMapping != null) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: Colors.red.shade100,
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎄🌟 Christmas Bingo 🌟🎄'),
      ),
      body: Column(
        children: [
          const SizedBox(height: spacing),
          Expanded(
            flex: 3,
            child: Padding(
              padding: allInsets,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: gridSize,
                        crossAxisSpacing: halfSpacing,
                        mainAxisSpacing: halfSpacing,
                      ),
                      itemCount: gridCount,
                      itemBuilder: (context, index) {
                        bool isActive = squareStates[index];
                        return BingoSquare(
                            isActive: isActive,
                            onTap: () => index != freeSpace
                                ? _toggleSquare(index)
                                : null,
                            onLongPress: () => _showDescriptionDialog(index),
                            text: randomMapping != null
                                ? shortDescriptions[randomMapping![index]!]
                                : '');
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
              padding: allInsets,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      const Text(
                        'Bingos:',
                        style: TextStyle(
                            fontSize: titleFontSize,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${controller.inARow5}',
                        style: const TextStyle(
                            fontSize: bigFontSize, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      const Text(
                        'Score:',
                        style: TextStyle(
                            fontSize: titleFontSize,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${controller.score}',
                        style: const TextStyle(
                            fontSize: bigFontSize, fontWeight: FontWeight.bold),
                      ),
                      GestureDetector(
                        child: const Icon(Icons.info),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                backgroundColor: Colors.red.shade100,
                                title: const Text(
                                  "Scoring Details",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Table(
                                      border: TableBorder.all(),
                                      defaultVerticalAlignment:
                                          TableCellVerticalAlignment.middle,
                                      columnWidths: const {
                                        0: FlexColumnWidth(2), // description
                                        1: FlexColumnWidth(1), // count
                                        2: FlexColumnWidth(1), // points
                                      },
                                      children: [
                                        // ---- Header Row ----
                                        const TableRow(
                                          children: [
                                            Text(" Description ",
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold)),
                                            Text(" Count ",
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold)),
                                            Text(" Points ",
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          ],
                                        ),

                                        // ---- 3 in a row ----
                                        TableRow(
                                          children: [
                                            const Text(" 3 in a row"),
                                            Text(" ${controller.inARow3}"),
                                            const Text(" $score3"),
                                          ],
                                        ),

                                        // ---- 4 in a row ----
                                        TableRow(
                                          children: [
                                            const Text(" 4 in a row"),
                                            Text(" ${controller.inARow4}"),
                                            const Text(" $score4"),
                                          ],
                                        ),

                                        // ---- 5 in a row ----
                                        TableRow(
                                          children: [
                                            const Text(" Bingo! (5)"),
                                            Text(" ${controller.inARow5}"),
                                            const Text(" $score5"),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: spacing),
                                    Text(
                                      "Total Score: ${controller.score}",
                                      style: const TextStyle(
                                        fontSize: normalFontSize,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    child: const Text('Close'),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(spacing, 0, spacing, spacing),
            child: Text(
              'Long press a square for full description',
              style: TextStyle(fontSize: normalFontSize),
            ),
          )
        ],
      ),
    );
  }

  int _calculateScore(List<bool> squareStates) {
    controller.inARow3 = 0;
    controller.inARow4 = 0;
    controller.inARow5 = 0;
    if (squareStates.length != gridCount) return 0;

    int score = 0;

    // --- Helper to access grid ---
    bool cell(int r, int c) => squareStates[r * gridSize + c];

    // =============================
    // 1. ROWS & COLUMNS
    // =============================

    for (int r = 0; r < gridSize; r++) {
      List<bool> row = List.generate(gridSize, (c) => cell(r, c));
      score += _scoreLine(row);
    }

    for (int c = 0; c < gridSize; c++) {
      List<bool> col = List.generate(gridSize, (r) => cell(r, c));
      score += _scoreLine(col);
    }

    // =============================
    // 2. ALL DIAGONALS (len >= 3)
    // =============================
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (r > 0 && c > 0 && r < gridSize - 1 && c < gridSize - 1) {
          // skip;
        } else {
          // ---- Down-right diagonals ----
          List<bool> diagDR = [];
          int rr = r, cc = c;

          while (rr < gridSize && cc < gridSize) {
            diagDR.add(cell(rr, cc));
            rr++;
            cc++;
          }

          if (diagDR.length >= 3) {
            score += _scoreLine(diagDR);
          }

          // ---- Down-left diagonals ----
          List<bool> diagDL = [];
          rr = r;
          cc = c;

          while (rr < gridSize && cc >= 0) {
            diagDL.add(cell(rr, cc));
            rr++;
            cc--;
          }

          if (diagDL.length >= 3) {
            score += _scoreLine(diagDL);
          }
        }
      }
    }

    // =============================
    // 3. 2×2 BLOCKS
    // =============================
    // for (int r = 0; r < 4; r++) {
    //   for (int c = 0; c < 4; c++) {
    //     bool a = cell(r, c);
    //     bool b = cell(r, c + 1);
    //     bool d = cell(r + 1, c);
    //     bool e = cell(r + 1, c + 1);
    //     if (a && b && d && e) {
    //       score += 8; // ← adjust value as needed
    //     }
    //   }
    // }

    return score;
  }

  int _scoreLine(List<bool> line) {
    int score = 0;
    int lineLength = line.length;

    // Must be no more than 5 cells
    if (line.length > gridSize) return 0;

    // Check for 3, 4, and 5 in a row:
    for (int l = 5; l >= 3; l--) {
      // Check for full line in a row
      if (lineLength == l) {
        if (line.every((x) => x)) return _scoreForNumInALine(l);
      }

      // Check for 'l' in a row
      if (lineLength > l) {
        for (int i = 0; i <= lineLength - l; i++) {
          if (line.sublist(i, i + l).every((x) => x)) {
            return _scoreForNumInALine(l);
          }
        }
      }
    }

    return score;
  }

  int _scoreForNumInALine(int inALine) {
    switch (inALine) {
      case 3:
        controller.inARow3++;
        return score3;
      case 4:
        controller.inARow4++;
        return score4;
      case 5:
        controller.inARow5++;
        return score5;
    }

    // Should not reach here:
    return 0;
  }
}

// Generate a random map
Map<int, int> generateUniqueMapping() {
  List<int> availableNumbers = List.generate(gridCount, (index) => index);
  Map<int, int> mapping = {};

  mapping[freeSpace] = freeSpace; // Fixed mapping
  availableNumbers.remove(freeSpace);

  final random = Random();
  for (int i = 0; i < gridCount; i++) {
    if (i == freeSpace) continue;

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
