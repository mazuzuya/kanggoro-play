import 'package:flutter/material.dart';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

// --- MODEL DATA ---
class PouchBlock {
  final int id;
  int x;
  int y;
  final int length;
  final bool isHorizontal;
  final bool isJoey;

  PouchBlock({
    required this.id,
    required this.x,
    required this.y,
    required this.length,
    required this.isHorizontal,
    this.isJoey = false,
  });
}

// --- WIDGET UTAMA ---
class PouchPackerGame extends StatefulWidget {
  const PouchPackerGame({Key? key}) : super(key: key);

  @override
  State<PouchPackerGame> createState() => _PouchPackerGameState();
}

class _PouchPackerGameState extends State<PouchPackerGame> {
  int gridSize = 6;
  int exitY = 2;
  final double boardPadding = 16.0;

  int currentLevel = 1;
  final int maxLevel = 50;

  int? activeBlockId;
  double dragOffsetX = 0;
  double dragOffsetY = 0;

  late List<PouchBlock> blocks;

  // --- AUDIO & SETTING STATE ---
  final AudioPlayer _bgmPlayer = AudioPlayer(); // Khusus BGM
  bool isAudioOn = true;

  @override
  void initState() {
    super.initState();
    _loadSettingsAndProgress();
    _loadLevel(currentLevel);
  }

  @override
  void dispose() {
    // PENTING: Matikan BGM saat keluar dari layar
    _bgmPlayer.stop();
    _bgmPlayer.dispose();
    super.dispose();
  }

  // ==========================================
  // LOAD SETTINGS & PROGRESS DARI LOCAL STORAGE
  // ==========================================
  Future<void> _loadSettingsAndProgress() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      // Baca status audio (default true)
      isAudioOn = prefs.getBool('audio_on') ?? true;
    });

    // Jalankan BGM jika audio On
    if (isAudioOn) {
      _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      _bgmPlayer.play(AssetSource('audio/pouch/bgm.mp3'));
    }

    // CEK UNTUK MEMUNCULKAN TUTORIAL
    // Kita ambil currentBest dari local storage
    int currentBest = prefs.getInt('pouch_best_level') ?? 0;

    // Kita juga buat key baru untuk melacak apakah tutorial sudah pernah ditampilkan
    bool tutorialShown = prefs.getBool('pouch_tutorial_shown') ?? false;

    // Jika level terbaik masih 0 (baru main) ATAU tutorial belum pernah ditunjukkan
    if (currentBest == 0 && !tutorialShown) {
      // Berikan jeda sebentar agar context aplikasi siap sepenuhnya
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          // Panggil popup tutorial
          _showTutorialPopup();

          // Tandai tutorial sudah ditampilkan agar tidak muncul otomatis lagi
          prefs.setBool('pouch_tutorial_shown', true);
        }
      });
    }
  }

  void _showTutorialPopup() {
    showDialog(
      context: context,
      barrierDismissible: true, // Bisa ditutup dengan klik luar gambar juga
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: GestureDetector(
          onTap: () {
            // Tutup popup jika gambarnya di-tap
            Navigator.pop(context);
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 15,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/images/joeypopup.png', // Path gambar tutorialmu
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // AUDIO PLAYER HELPER (ANTI-CRASH)
  // ==========================================
  void _playSound(String fileName) async {
    if (!isAudioOn) return;

    try {
      // FIRE-AND-FORGET: Buat player sementara agar tidak crash
      final AudioPlayer sfxPlayer = AudioPlayer();
      sfxPlayer.onPlayerComplete.listen((event) {
        sfxPlayer.dispose();
      });
      await sfxPlayer.play(AssetSource('audio/kangooro_game/$fileName'));
    } catch (e) {
      debugPrint("Error playing SFX: $e");
    }
  }

  // ==========================================
  // SAVE BEST LEVEL KE LOCAL STORAGE
  // ==========================================
  Future<void> _saveBestLevel(int levelToSave) async {
    final prefs = await SharedPreferences.getInstance();
    int currentBest = prefs.getInt('pouch_best_level') ?? 0;

    if (levelToSave > currentBest) {
      await prefs.setInt('pouch_best_level', levelToSave);
    }
  }

  void _loadLevel(int level) {
    setState(() {
      if (level <= 5)
        gridSize = 6;
      else if (level <= 15)
        gridSize = 7;
      else if (level <= 30)
        gridSize = 8;
      else if (level <= 40)
        gridSize = 9;
      else
        gridSize = 10;

      exitY = (gridSize ~/ 2) - 1;

      blocks = _generateHardcoreLevel(level);

      activeBlockId = null;
      dragOffsetX = 0;
      dragOffsetY = 0;
    });
  }

  // --- GENERATOR LEVEL BRUTAL TAPI LOGIS ---
  List<PouchBlock> _generateHardcoreLevel(int level) {
    int maxAttempts = 1000;

    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      Random rnd = Random(level * 10000 + attempt);
      List<PouchBlock> genBlocks = [];

      // 1. Set Joey
      genBlocks.add(
        PouchBlock(
          id: 0,
          x: gridSize - 2,
          y: exitY,
          length: 2,
          isHorizontal: true,
          isJoey: true,
        ),
      );

      // 2. Kepadatan rintangan
      int targetObstacles = 3 + level;
      int maxObstacles = (gridSize * gridSize) ~/ 2.2;
      if (targetObstacles > maxObstacles) targetObstacles = maxObstacles;

      // 3. Masukkan blok rintangan
      int idCounter = 1;
      for (int i = 0; i < targetObstacles * 3; i++) {
        if (genBlocks.length > targetObstacles) break;
        int len = rnd.nextBool() ? 2 : 3;
        bool isHor = rnd.nextBool();
        int x = rnd.nextInt(gridSize - (isHor ? len - 1 : 0));
        int y = rnd.nextInt(gridSize - (!isHor ? len - 1 : 0));

        if (isHor && y == exitY) continue;

        bool isOccupied = false;
        for (int step = 0; step < len; step++) {
          int testX = x + (isHor ? step : 0);
          int testY = y + (!isHor ? step : 0);
          if (_isCellOccupied(testX, testY, genBlocks, -1)) isOccupied = true;
        }

        if (!isOccupied) {
          genBlocks.add(
            PouchBlock(
              id: idCounter,
              x: x,
              y: y,
              length: len,
              isHorizontal: isHor,
            ),
          );
          idCounter++;
        }
      }

      // 4. SHUFFLE MUNDUR
      int shuffleMoves = 100 + (level * 50);
      for (int i = 0; i < shuffleMoves; i++) {
        var block = genBlocks[rnd.nextInt(genBlocks.length)];
        int direction = rnd.nextBool() ? 1 : -1;

        if (block.isJoey && rnd.nextDouble() < 0.9) direction = -1;

        int newX = block.x + (block.isHorizontal ? direction : 0);
        int newY = block.y + (!block.isHorizontal ? direction : 0);

        if (_canMoveTemp(block, newX, newY, genBlocks)) {
          block.x = newX;
          block.y = newY;
        }
      }

      // 5. VALIDASI KETAT
      var joey = genBlocks[0];

      if (level >= 10 && joey.x > 1) continue;
      if (level < 10 && joey.x > (gridSize / 2).floor() - 1) continue;

      int blockCountInFront = 0;
      for (int x = joey.x + joey.length; x < gridSize; x++) {
        if (_isCellOccupied(x, exitY, genBlocks, joey.id)) {
          blockCountInFront++;
        }
      }

      int requiredBlocksInFront = (level ~/ 10) + 1;
      if (blockCountInFront < requiredBlocksInFront) continue;

      return genBlocks;
    }

    return _generateFallback(level);
  }

  // Fallback manual
  List<PouchBlock> _generateFallback(int level) {
    return [
      PouchBlock(
        id: 0,
        x: 0,
        y: exitY,
        length: 2,
        isHorizontal: true,
        isJoey: true,
      ),
      PouchBlock(id: 1, x: 2, y: exitY - 1, length: 3, isHorizontal: false),
      PouchBlock(id: 2, x: 3, y: exitY, length: 2, isHorizontal: false),
    ];
  }

  bool _isCellOccupied(
    int x,
    int y,
    List<PouchBlock> currentBlocks,
    int ignoreId,
  ) {
    for (var b in currentBlocks) {
      if (b.id == ignoreId) continue;
      int bEx = b.isHorizontal ? b.x + b.length - 1 : b.x;
      int bEy = !b.isHorizontal ? b.y + b.length - 1 : b.y;
      if (x >= b.x && x <= bEx && y >= b.y && y <= bEy) return true;
    }
    return false;
  }

  bool _canMoveTemp(
    PouchBlock block,
    int newX,
    int newY,
    List<PouchBlock> currentBlocks,
  ) {
    if (newX < 0 || newY < 0) return false;
    if (block.isHorizontal && newX + block.length > gridSize) return false;
    if (!block.isHorizontal && newY + block.length > gridSize) return false;

    for (var other in currentBlocks) {
      if (other.id == block.id) continue;
      int blockEndX = block.isHorizontal ? newX + block.length - 1 : newX;
      int blockEndY = !block.isHorizontal ? newY + block.length - 1 : newY;
      int otherEndX = other.isHorizontal ? other.x + other.length - 1 : other.x;
      int otherEndY = !other.isHorizontal
          ? other.y + other.length - 1
          : other.y;

      if (newX <= otherEndX &&
          blockEndX >= other.x &&
          newY <= otherEndY &&
          blockEndY >= other.y) {
        return false;
      }
    }
    return true;
  }

  bool _canMoveTo(PouchBlock block, int newX, int newY) {
    return _canMoveTemp(block, newX, newY, blocks);
  }

  void _checkWinCondition() {
    final joey = blocks.firstWhere((b) => b.isJoey);

    if (joey.x == gridSize - joey.length) {
      _playSound('win.mp3'); // Putar suara menang!
      _saveBestLevel(currentLevel); // Simpan progres

      Future.delayed(const Duration(milliseconds: 300), () {
        if (currentLevel < maxLevel) {
          _showNextLevelDialog();
        } else {
          _showGameCompleteDialog();
        }
      });
    }
  }

  // --- CUSTOM POPUP NEXT LEVEL ---
  void _showNextLevelDialog() {
    bool isExpanding =
        (currentLevel == 5 ||
        currentLevel == 15 ||
        currentLevel == 30 ||
        currentLevel == 40);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF4A342B),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF2A1C16), width: 3),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 15,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            decoration: BoxDecoration(
              color: const Color(0xFFE8DCC0),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFC7B692), width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Level $currentLevel Kelar! 🎉",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5D4037),
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  "Mantap! Tapi level depan lebih parah loh.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF5D4037),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (isExpanding) ...[
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade300),
                    ),
                    child: Text(
                      "⚠️ PERINGATAN:\nGrid melebar jadi ${gridSize + 1}x${gridSize + 1}!",
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                const SizedBox(height: 25),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE07A25),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(
                        color: Color(0xFFB55812),
                        width: 2,
                      ),
                    ),
                    elevation: 5,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      currentLevel++;
                      _loadLevel(currentLevel);
                    });
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.pets, size: 20),
                      SizedBox(width: 8),
                      Text(
                        "GAS LEVEL BERIKUTNYA!",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- CUSTOM POPUP GAME COMPLETE ---
  void _showGameCompleteDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF4A342B),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF2A1C16), width: 3),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 15,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            decoration: BoxDecoration(
              color: const Color(0xFFE8DCC0),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFC7B692), width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "🏆 DEWA KANGGURU! 🏆",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5D4037),
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  "Gila! Kamu beneran tamatin 50 Level! Mental baja, IQ Einstein! Respect bang 🫡",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF5D4037),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 25),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF326B5A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(
                        color: Color(0xFF1D4739),
                        width: 2,
                      ),
                    ),
                    elevation: 5,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      currentLevel = 1;
                      _loadLevel(currentLevel);
                    });
                  },
                  child: const Text(
                    "MAIN ULANG DARI AWAL",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(
                Icons.help_outline_rounded,
                color: Colors.white,
                size: 24,
              ),
              onPressed: () {
                _showTutorialPopup();
              },
            ),
          ),
        ],
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            shadows: [Shadow(color: Colors.black, blurRadius: 4)],
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            const Text(
              'Pouch Packer',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                shadows: [Shadow(color: Colors.black, blurRadius: 4)],
              ),
            ),
            Text(
              'Level $currentLevel / $maxLevel  |  Grid: $gridSize x $gridSize',
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white70,
                fontWeight: FontWeight.w600,
                shadows: [Shadow(color: Colors.black, blurRadius: 2)],
              ),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                double boardSize = constraints.maxWidth > 500
                    ? 500
                    : constraints.maxWidth * 0.95;
                double cellSize = (boardSize - (boardPadding * 2)) / gridSize;

                return Container(
                  width: boardSize,
                  height: boardSize,
                  padding: EdgeInsets.all(boardPadding),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5D4037),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black54,
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                      BoxShadow(
                        color: Colors.white12,
                        blurRadius: 5,
                        offset: Offset(-2, -2),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      _buildBackgroundGrid(cellSize),

                      // --- BAGIAN PINTU KELUAR MENGGUNAKAN IMAGE ---
                      Positioned(
                        right: 0,
                        top: cellSize * exitY,
                        child: Container(
                          width: cellSize * 0.5,
                          height: cellSize,
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage('assets/images/finisih2.png'),
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                      ),

                      ...blocks.map((block) {
                        bool isDragging = activeBlockId == block.id;

                        double leftPos =
                            (block.x * cellSize) +
                            (isDragging && block.isHorizontal
                                ? dragOffsetX
                                : 0);
                        double topPos =
                            (block.y * cellSize) +
                            (isDragging && !block.isHorizontal
                                ? dragOffsetY
                                : 0);

                        return AnimatedPositioned(
                          duration: isDragging
                              ? Duration.zero
                              : const Duration(milliseconds: 150),
                          curve: Curves.easeOutBack,
                          left: leftPos,
                          top: topPos,
                          width: block.isHorizontal
                              ? cellSize * block.length
                              : cellSize,
                          height: !block.isHorizontal
                              ? cellSize * block.length
                              : cellSize,
                          child: GestureDetector(
                            onPanStart: (_) {
                              _playSound(
                                'jump.mp3',
                              ); // Suara saat balok mulai disentuh
                              setState(() {
                                activeBlockId = block.id;
                                dragOffsetX = 0;
                                dragOffsetY = 0;
                              });
                            },
                            onPanUpdate: (details) {
                              if (activeBlockId != block.id) return;

                              setState(() {
                                if (block.isHorizontal) {
                                  double newOffset =
                                      dragOffsetX + details.delta.dx;
                                  int targetX =
                                      block.x + (newOffset / cellSize).round();
                                  if (_canMoveTo(block, targetX, block.y)) {
                                    dragOffsetX = newOffset;
                                  } else {
                                    dragOffsetX += details.delta.dx * 0.15;
                                  }
                                } else {
                                  double newOffset =
                                      dragOffsetY + details.delta.dy;
                                  int targetY =
                                      block.y + (newOffset / cellSize).round();
                                  if (_canMoveTo(block, block.x, targetY)) {
                                    dragOffsetY = newOffset;
                                  } else {
                                    dragOffsetY += details.delta.dy * 0.15;
                                  }
                                }
                              });
                            },
                            onPanEnd: (_) {
                              if (activeBlockId != block.id) return;

                              int startX = block.x;
                              int startY = block.y;

                              int deltaCellsX = (dragOffsetX / cellSize)
                                  .round();
                              int deltaCellsY = (dragOffsetY / cellSize)
                                  .round();

                              int newX =
                                  block.x +
                                  (block.isHorizontal ? deltaCellsX : 0);
                              int newY =
                                  block.y +
                                  (!block.isHorizontal ? deltaCellsY : 0);

                              if (_canMoveTo(block, newX, newY)) {
                                block.x = newX;
                                block.y = newY;
                              } else {
                                int step = block.isHorizontal
                                    ? deltaCellsX.sign
                                    : deltaCellsY.sign;
                                int finalX = block.x;
                                int finalY = block.y;

                                for (
                                  int i = 1;
                                  i <=
                                      (block.isHorizontal
                                          ? deltaCellsX.abs()
                                          : deltaCellsY.abs());
                                  i++
                                ) {
                                  int testX =
                                      block.x +
                                      (block.isHorizontal ? step * i : 0);
                                  int testY =
                                      block.y +
                                      (!block.isHorizontal ? step * i : 0);
                                  if (_canMoveTo(block, testX, testY)) {
                                    finalX = testX;
                                    finalY = testY;
                                  } else {
                                    break;
                                  }
                                }
                                block.x = finalX;
                                block.y = finalY;
                              }

                              // Putar efek slide ("undo.mp3") JIKA balok berhasil berpindah dari tempat asalnya
                              if (startX != block.x || startY != block.y) {
                                _playSound('undo.mp3');
                              }

                              setState(() {
                                activeBlockId = null;
                                dragOffsetX = 0;
                                dragOffsetY = 0;
                              });

                              _checkWinCondition();
                            },
                            child: _buildBlockUI(block, cellSize, isDragging),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundGrid(double cellSize) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: gridSize,
      ),
      itemCount: gridSize * gridSize,
      itemBuilder: (context, index) {
        int row = index ~/ gridSize;
        int col = index % gridSize;
        bool isAlternate = (row + col) % 2 == 0;

        return Container(
          decoration: BoxDecoration(
            color: isAlternate
                ? const Color(0xFF553A32)
                : const Color(0xFF4C332B),
            border: const Border(
              top: BorderSide(color: Colors.black54, width: 1.5),
              left: BorderSide(color: Colors.black54, width: 1.5),
              bottom: BorderSide(color: Colors.white24, width: 1.0),
              right: BorderSide(color: Colors.white24, width: 1.0),
            ),
          ),
        );
      },
    );
  }

  // --- BAGIAN UI BALOK MENGGUNAKAN IMAGE ---
  Widget _buildBlockUI(PouchBlock block, double cellSize, bool isDragging) {
    double margin = gridSize > 8 ? 1.0 : 3.0;
    String imagePath = '';

    if (block.isJoey) {
      imagePath = 'assets/images/joey.png';
    } else {
      int imageIndex = (block.id % 6) + 1;
      imagePath = 'assets/images/obstacle3_$imageIndex.png';
    }

    Widget imageWidget = Image.asset(imagePath, fit: BoxFit.fill);

    if (!block.isHorizontal && !block.isJoey) {
      imageWidget = RotatedBox(quarterTurns: 1, child: imageWidget);
    }

    return Container(
      margin: EdgeInsets.all(margin),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(block.isJoey ? 12 : 8),
        boxShadow: isDragging
            ? [
                BoxShadow(
                  color: Colors.black45,
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                  spreadRadius: 2,
                ),
              ]
            : [
                const BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: Offset(2, 2),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(block.isJoey ? 12 : 8),
        child: imageWidget,
      ),
    );
  }
}
