import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart'; 

// ==========================================
// DATA MODEL UNTUK LEVEL
// ==========================================
class SortLevel {
  final int level;
  final int boxCapacity;
  final List<List<int>> initialBoxes;

  SortLevel({
    required this.level,
    required this.boxCapacity,
    required this.initialBoxes,
  });
}

// ==========================================
// MAIN GAME SCREEN: FOXBOX SORTER
// ==========================================
class GemSortPuzzleScreen extends StatefulWidget {
  const GemSortPuzzleScreen({super.key});

  @override
  State<GemSortPuzzleScreen> createState() => _GemSortPuzzleScreenState();
}

class _GemSortPuzzleScreenState extends State<GemSortPuzzleScreen> {
  // Palet Warna Premium
  final Color bgDark = const Color(0xFF15151E);
  final Color boxColor = const Color(0xFF2A2A38);
  final Color highlightColor = const Color(0xFFE07A25); 
  
  int currentLevelIndex = 0;
  int moves = 0;
  int? selectedBoxIndex;

  late List<List<int>> boxes;
  late int capacity;

  // --- AUDIO & SETTINGS STATE ---
  final AudioPlayer _bgmPlayer = AudioPlayer(); // Khusus BGM
  bool isAudioOn = true;

  // ==========================================
  // DATABASE 50 LEVEL (Progresif Makin Sulit)
  // ==========================================
  final List<SortLevel> levels = [
    // --- STAGE 1: PEMULA (2-3 Warna, 1 Kotak Kosong) ---
    SortLevel(level: 1, boxCapacity: 3, initialBoxes: [[1, 2, 1], [2, 1, 2], []]),
    SortLevel(level: 2, boxCapacity: 4, initialBoxes: [[1, 2, 1, 2], [2, 1, 2, 1], []]),
    SortLevel(level: 3, boxCapacity: 4, initialBoxes: [[1, 1, 2, 2], [2, 2, 1, 1], []]),
    SortLevel(level: 4, boxCapacity: 3, initialBoxes: [[1, 2, 3], [2, 3, 1], [3, 1, 2], []]),
    SortLevel(level: 5, boxCapacity: 4, initialBoxes: [[1, 2, 3, 1], [2, 3, 1, 2], [3, 1, 2, 3], []]),
    SortLevel(level: 6, boxCapacity: 4, initialBoxes: [[1, 1, 2, 3], [2, 2, 3, 1], [3, 3, 1, 2], []]),
    SortLevel(level: 7, boxCapacity: 4, initialBoxes: [[1, 3, 2, 1], [3, 2, 1, 3], [2, 1, 3, 2], []]),
    SortLevel(level: 8, boxCapacity: 4, initialBoxes: [[3, 3, 2, 2], [1, 1, 3, 1], [2, 2, 1, 3], []]),
    SortLevel(level: 9, boxCapacity: 5, initialBoxes: [[1, 2, 3, 1, 2], [3, 1, 2, 3, 1], [2, 3, 1, 2, 3], []]),
    SortLevel(level: 10, boxCapacity: 5, initialBoxes: [[1, 1, 2, 2, 3], [3, 3, 1, 1, 2], [2, 2, 3, 3, 1], []]),

    // --- STAGE 2: MUDAH (4 Warna, 1-2 Kotak Kosong) ---
    SortLevel(level: 11, boxCapacity: 3, initialBoxes: [[1, 2, 3], [4, 1, 2], [3, 4, 1], [2, 3, 4], []]),
    SortLevel(level: 12, boxCapacity: 4, initialBoxes: [[1, 2, 3, 4], [2, 3, 4, 1], [3, 4, 1, 2], [4, 1, 2, 3], [], []]),
    SortLevel(level: 13, boxCapacity: 4, initialBoxes: [[1, 1, 2, 2], [3, 3, 4, 4], [4, 3, 2, 1], [2, 4, 1, 3], [], []]),
    SortLevel(level: 14, boxCapacity: 4, initialBoxes: [[4, 1, 3, 2], [2, 4, 1, 3], [3, 2, 4, 1], [1, 3, 2, 4], [], []]),
    SortLevel(level: 15, boxCapacity: 4, initialBoxes: [[1, 4, 1, 4], [2, 3, 2, 3], [3, 2, 3, 2], [4, 1, 4, 1], [], []]),
    SortLevel(level: 16, boxCapacity: 4, initialBoxes: [[1, 2, 2, 1], [3, 4, 4, 3], [1, 3, 3, 1], [2, 4, 4, 2], [], []]),
    SortLevel(level: 17, boxCapacity: 5, initialBoxes: [[1, 2, 3, 4, 1], [2, 3, 4, 1, 2], [3, 4, 1, 2, 3], [4, 1, 2, 3, 4], [], []]),
    SortLevel(level: 18, boxCapacity: 5, initialBoxes: [[4, 4, 1, 1, 2], [2, 3, 3, 4, 4], [1, 2, 2, 3, 3], [3, 1, 4, 2, 1], [], []]),
    SortLevel(level: 19, boxCapacity: 5, initialBoxes: [[1, 3, 2, 4, 1], [4, 2, 3, 1, 4], [2, 4, 1, 3, 2], [3, 1, 4, 2, 3], [], []]),
    SortLevel(level: 20, boxCapacity: 5, initialBoxes: [[1, 1, 1, 2, 2], [2, 2, 2, 3, 3], [3, 3, 3, 4, 4], [4, 4, 4, 1, 1], [], []]),

    // --- STAGE 3: SEDANG (5 Warna, 2 Kotak Kosong) ---
    SortLevel(level: 21, boxCapacity: 4, initialBoxes: [[1, 2, 3, 4], [5, 1, 2, 3], [4, 5, 1, 2], [3, 4, 5, 1], [2, 3, 4, 5], [], []]),
    SortLevel(level: 22, boxCapacity: 4, initialBoxes: [[1, 1, 2, 2], [3, 3, 4, 4], [5, 5, 1, 2], [3, 4, 5, 1], [2, 3, 4, 5], [], []]),
    SortLevel(level: 23, boxCapacity: 4, initialBoxes: [[5, 4, 3, 2], [1, 5, 4, 3], [2, 1, 5, 4], [3, 2, 1, 5], [4, 3, 2, 1], [], []]),
    SortLevel(level: 24, boxCapacity: 4, initialBoxes: [[1, 3, 5, 2], [4, 1, 3, 5], [2, 4, 1, 3], [5, 2, 4, 1], [3, 5, 2, 4], [], []]),
    SortLevel(level: 25, boxCapacity: 4, initialBoxes: [[1, 5, 1, 5], [2, 4, 2, 4], [3, 3, 1, 2], [4, 5, 3, 4], [5, 1, 2, 3], [], []]),
    SortLevel(level: 26, boxCapacity: 5, initialBoxes: [[1, 2, 3, 4, 5], [2, 3, 4, 5, 1], [3, 4, 5, 1, 2], [4, 5, 1, 2, 3], [5, 1, 2, 3, 4], [], []]),
    SortLevel(level: 27, boxCapacity: 5, initialBoxes: [[1, 1, 2, 2, 3], [3, 4, 4, 5, 5], [5, 1, 1, 2, 2], [3, 3, 4, 4, 5], [5, 1, 2, 3, 4], [], []]),
    SortLevel(level: 28, boxCapacity: 5, initialBoxes: [[5, 3, 1, 4, 2], [2, 5, 3, 1, 4], [4, 2, 5, 3, 1], [1, 4, 2, 5, 3], [3, 1, 4, 2, 5], [], []]),
    SortLevel(level: 29, boxCapacity: 5, initialBoxes: [[1, 4, 2, 5, 3], [1, 4, 2, 5, 3], [1, 4, 2, 5, 3], [1, 4, 2, 5, 3], [1, 4, 2, 5, 3], [], []]),
    SortLevel(level: 30, boxCapacity: 5, initialBoxes: [[5, 5, 4, 4, 3], [3, 2, 2, 1, 1], [1, 1, 5, 5, 4], [4, 3, 3, 2, 2], [2, 1, 5, 4, 3], [], []]),

    // --- STAGE 4: SULIT (6 Warna, 2 Kotak Kosong) ---
    SortLevel(level: 31, boxCapacity: 4, initialBoxes: [[1, 2, 3, 4], [5, 6, 1, 2], [3, 4, 5, 6], [1, 2, 3, 4], [5, 6, 1, 2], [3, 4, 5, 6], [], []]),
    SortLevel(level: 32, boxCapacity: 4, initialBoxes: [[6, 5, 4, 3], [2, 1, 6, 5], [4, 3, 2, 1], [6, 5, 4, 3], [2, 1, 6, 5], [4, 3, 2, 1], [], []]),
    SortLevel(level: 33, boxCapacity: 4, initialBoxes: [[1, 3, 5, 2], [4, 6, 1, 3], [5, 2, 4, 6], [1, 3, 5, 2], [4, 6, 1, 3], [5, 2, 4, 6], [], []]),
    SortLevel(level: 34, boxCapacity: 4, initialBoxes: [[1, 1, 2, 2], [3, 3, 4, 4], [5, 5, 6, 6], [6, 6, 5, 5], [4, 4, 3, 3], [2, 2, 1, 1], [], []]),
    SortLevel(level: 35, boxCapacity: 4, initialBoxes: [[1, 6, 2, 5], [3, 4, 1, 6], [2, 5, 3, 4], [1, 6, 2, 5], [3, 4, 1, 6], [2, 5, 3, 4], [], []]),
    SortLevel(level: 36, boxCapacity: 5, initialBoxes: [[1, 2, 3, 4, 5], [6, 1, 2, 3, 4], [5, 6, 1, 2, 3], [4, 5, 6, 1, 2], [3, 4, 5, 6, 1], [2, 3, 4, 5, 6], [], []]),
    SortLevel(level: 37, boxCapacity: 5, initialBoxes: [[6, 5, 4, 3, 2], [1, 6, 5, 4, 3], [2, 1, 6, 5, 4], [3, 2, 1, 6, 5], [4, 3, 2, 1, 6], [5, 4, 3, 2, 1], [], []]),
    SortLevel(level: 38, boxCapacity: 5, initialBoxes: [[1, 4, 1, 4, 2], [5, 2, 5, 3, 6], [3, 6, 3, 6, 1], [4, 1, 4, 2, 5], [2, 5, 2, 3, 6], [6, 3, 6, 1, 4], [], []]),
    SortLevel(level: 39, boxCapacity: 5, initialBoxes: [[1, 3, 5, 1, 3], [5, 2, 4, 6, 2], [4, 6, 1, 3, 5], [2, 4, 6, 2, 4], [6, 1, 3, 5, 1], [3, 5, 2, 4, 6], [], []]),
    SortLevel(level: 40, boxCapacity: 5, initialBoxes: [[1, 1, 2, 2, 3], [3, 4, 4, 5, 5], [6, 6, 1, 1, 2], [2, 3, 3, 4, 4], [5, 5, 6, 6, 1], [1, 2, 3, 4, 5], [], []]),

    // --- STAGE 5: EKSTREM (7-8 Warna, 2 Kotak Kosong) ---
    SortLevel(level: 41, boxCapacity: 4, initialBoxes: [[1, 2, 3, 4], [5, 6, 7, 1], [2, 3, 4, 5], [6, 7, 1, 2], [3, 4, 5, 6], [7, 1, 2, 3], [4, 5, 6, 7], [], []]),
    SortLevel(level: 42, boxCapacity: 4, initialBoxes: [[7, 6, 5, 4], [3, 2, 1, 7], [6, 5, 4, 3], [2, 1, 7, 6], [5, 4, 3, 2], [1, 7, 6, 5], [4, 3, 2, 1], [], []]),
    SortLevel(level: 43, boxCapacity: 4, initialBoxes: [[1, 4, 7, 3], [6, 2, 5, 1], [4, 7, 3, 6], [2, 5, 1, 4], [7, 3, 6, 2], [5, 1, 4, 7], [3, 6, 2, 5], [], []]),
    SortLevel(level: 44, boxCapacity: 5, initialBoxes: [[1, 2, 3, 4, 5], [6, 7, 1, 2, 3], [4, 5, 6, 7, 1], [2, 3, 4, 5, 6], [7, 1, 2, 3, 4], [5, 6, 7, 1, 2], [3, 4, 5, 6, 7], [], []]),
    SortLevel(level: 45, boxCapacity: 5, initialBoxes: [[1, 3, 5, 7, 2], [4, 6, 1, 3, 5], [7, 2, 4, 6, 1], [3, 5, 7, 2, 4], [6, 1, 3, 5, 7], [2, 4, 6, 1, 3], [5, 7, 2, 4, 6], [], []]),
    SortLevel(level: 46, boxCapacity: 5, initialBoxes: [[1, 2, 3, 4, 5], [6, 7, 8, 1, 2], [3, 4, 5, 6, 7], [8, 1, 2, 3, 4], [5, 6, 7, 8, 1], [2, 3, 4, 5, 6], [7, 8, 1, 2, 3], [4, 5, 6, 7, 8], [], []]),
    SortLevel(level: 47, boxCapacity: 5, initialBoxes: [[8, 7, 6, 5, 4], [3, 2, 1, 8, 7], [6, 5, 4, 3, 2], [1, 8, 7, 6, 5], [4, 3, 2, 1, 8], [7, 6, 5, 4, 3], [2, 1, 8, 7, 6], [5, 4, 3, 2, 1], [], []]),
    SortLevel(level: 48, boxCapacity: 5, initialBoxes: [[1, 5, 1, 5, 2], [6, 2, 6, 3, 7], [3, 7, 4, 8, 4], [8, 1, 5, 2, 6], [3, 7, 4, 8, 1], [5, 2, 6, 3, 7], [4, 8, 1, 5, 2], [6, 3, 7, 4, 8], [], []]),
    SortLevel(level: 49, boxCapacity: 5, initialBoxes: [[1, 8, 2, 7, 3], [6, 4, 5, 1, 8], [2, 7, 3, 6, 4], [5, 1, 8, 2, 7], [3, 6, 4, 5, 1], [8, 2, 7, 3, 6], [4, 5, 1, 8, 2], [7, 3, 6, 4, 5], [], []]),
    SortLevel(level: 50, boxCapacity: 6, initialBoxes: [[1, 2, 3, 4, 5, 6], [7, 8, 1, 2, 3, 4], [5, 6, 7, 8, 1, 2], [3, 4, 5, 6, 7, 8], [1, 2, 3, 4, 5, 6], [7, 8, 1, 2, 3, 4], [5, 6, 7, 8, 1, 2], [3, 4, 5, 6, 7, 8], [], []]),
  ];

  @override
  void initState() {
    super.initState();
    _loadSettingsAndProgress();
    _loadLevel();
  }

  @override
  void dispose() {
    // Matikan BGM saat pindah ke halaman lain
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
      _bgmPlayer.play(AssetSource('audio/sort/bgm.mp3'));
    }

    // CEK UNTUK MEMUNCULKAN TUTORIAL
    int currentBest = prefs.getInt('sort_best_level') ?? 0;
    bool tutorialShown = prefs.getBool('sort_tutorial_shown') ?? false;

    // Jika level 0 (baru main) ATAU tutorial belum pernah ditunjukkan
    if (currentBest == 0 && !tutorialShown) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _showTutorialPopup();
          prefs.setBool('sort_tutorial_shown', true);
        }
      });
    }
  }

  // ==========================================
  // FUNGSI MEMUNCULKAN POPUP TUTORIAL
  // ==========================================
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
                  offset: Offset(0, 10)
                )
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/images/stone/popup.png',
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
      // FIRE-AND-FORGET: Buat player sementara agar ketukan cepat tidak crash
      final AudioPlayer sfxPlayer = AudioPlayer();
      
      // Hancurkan player ini segera setelah suaranya selesai diputar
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
    int currentBest = prefs.getInt('sort_best_level') ?? 0; // Key khusus game ini
    
    if (levelToSave > currentBest) {
      await prefs.setInt('sort_best_level', levelToSave);
    }
  }

  void _loadLevel() {
    SortLevel levelData = levels[currentLevelIndex];
    capacity = levelData.boxCapacity;
    boxes = levelData.initialBoxes.map((box) => List<int>.from(box)).toList();
    moves = 0;
    selectedBoxIndex = null;
  }

  // ==========================================
  // GAME LOGIC (TAP & DRAG)
  // ==========================================
  void onBoxTap(int index) {
    setState(() {
      if (selectedBoxIndex == null) {
        if (boxes[index].isNotEmpty) {
          selectedBoxIndex = index;
          _playSound('jump.mp3'); // Putar efek saat batu diangkat
        }
      } else if (selectedBoxIndex == index) {
        selectedBoxIndex = null;
        _playSound('jump.mp3'); // Putar efek saat batal angkat
      } else {
        _tryMoveItem(selectedBoxIndex!, index);
      }
    });
  }

  void _tryMoveItem(int fromIndex, int toIndex) {
    List<int> sourceBox = boxes[fromIndex];
    List<int> destBox = boxes[toIndex];

    if (destBox.length >= capacity) {
      _showError("Kotak sudah penuh!");
      setState(() => selectedBoxIndex = null);
      return;
    }

    _playSound('jump.mp3'); // Putar efek saat batu ditaruh

    setState(() {
      int item = sourceBox.removeLast();
      destBox.add(item);
      moves++;
      selectedBoxIndex = null;
    });
    
    _checkWinCondition();
  }

  void _checkWinCondition() {
    bool isWin = true;
    for (var box in boxes) {
      if (box.isNotEmpty) {
        if (box.length != capacity) {
          isWin = false;
          break;
        }
        int firstItem = box.first;
        if (box.any((item) => item != firstItem)) {
          isWin = false;
          break;
        }
      }
    }

    if (isWin) {
      _playSound('win.mp3'); // Putar suara menang!
      _saveBestLevel(levels[currentLevelIndex].level); // Simpan progres

      Future.delayed(const Duration(milliseconds: 300), _showWinDialog);
    }
  }

  void _showError(String msg) {
    _playSound('error.mp3'); // Putar suara error

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.redAccent,
        duration: const Duration(milliseconds: 800),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: bgDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: highlightColor, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_outline, color: highlightColor, size: 60),
              const SizedBox(height: 16),
              const Text("TERTATA RAPI!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
              const SizedBox(height: 10),
              Text("Diselesaikan dalam $moves langkah.", style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: highlightColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    if (currentLevelIndex < levels.length - 1) {
                      currentLevelIndex++;
                    } else {
                      currentLevelIndex = 0; 
                    }
                    _loadLevel();
                  });
                },
                child: const Text("LANJUTKAN", style: TextStyle(fontWeight: FontWeight.bold)),
              )
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // BUILD UI
  // ==========================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- HEADER ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "LEVEL ${levels[currentLevelIndex].level}",
                          style: TextStyle(
                            color: highlightColor, 
                            fontSize: 28, 
                            fontWeight: FontWeight.w900, 
                            letterSpacing: 2,
                            shadows: const [Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(1, 1))],
                          ),
                        ),
                        Text(
                          "Langkah: $moves", 
                          style: const TextStyle(
                            color: Colors.white70, 
                            fontSize: 14,
                            shadows: [Shadow(color: Colors.black54, blurRadius: 2)],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        // --- TOMBOL BANTUAN/TUTORIAL (?) ---
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.help_outline_rounded, color: Colors.white, size: 24),
                            onPressed: () {
                              _showTutorialPopup();
                            },
                          ),
                        ),
                        // --- TOMBOL KEMBALI / CLOSE ---
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.close_rounded, color: Colors.white, size: 24),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                        ),
                        // --- TOMBOL REFRESH ---
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 26),
                            onPressed: () => setState(() => _loadLevel()),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              
              // --- AREA KOTAK (GRID) ---
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                      child: Wrap(
                        spacing: 25, 
                        runSpacing: 45, 
                        alignment: WrapAlignment.center,
                        children: List.generate(boxes.length, (index) {
                          return _buildFoxBox(index);
                        }),
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20), 
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET KOTAK DENGAN DRAG TARGET ---
  Widget _buildFoxBox(int boxIndex) {
    bool isBoxSelected = selectedBoxIndex == boxIndex;
    List<int> boxItems = boxes[boxIndex];
    
    double dynamicHeight = 50.0 + (capacity * 39.0);

    return DragTarget<int>(
      onWillAcceptWithDetails: (details) {
        int fromIndex = details.data;
        if (fromIndex == boxIndex) return false; 
        if (boxItems.length >= capacity) return false; 
        return true; 
      },
      onAcceptWithDetails: (details) {
        _tryMoveItem(details.data, boxIndex);
      },
      builder: (context, candidateData, rejectedData) {
        bool isHovered = candidateData.isNotEmpty;

        return GestureDetector(
          onTap: () => onBoxTap(boxIndex),
          child: Container(
            width: 75, 
            height: dynamicHeight, 
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.35), 
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              border: Border.all(
                color: isHovered 
                    ? highlightColor 
                    : (isBoxSelected ? Colors.white.withOpacity(0.8) : Colors.white.withOpacity(0.2)),
                width: isHovered ? 3 : 1.5,
              ),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, ),
                if (isHovered) BoxShadow(color: highlightColor.withOpacity(0.5), blurRadius: 20, spreadRadius: 2)
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (int i = capacity - 1; i >= 0; i--)
                  _buildItemSlot(i, boxItems, boxIndex, isBoxSelected),
                const SizedBox(height: 6), 
              ],
            ),
          ),
        );
      },
    );
  }

  // --- WIDGET PIECE INDIVIDUAL (MENGGUNAKAN GAMBAR BATU) ---
  Widget _buildItemSlot(int slotIndex, List<int> boxItems, int boxIndex, bool isBoxSelected) {
    if (slotIndex >= boxItems.length) {
      return const SizedBox(height: 39); 
    }

    bool isTopItem = slotIndex == boxItems.length - 1;
    int colorId = boxItems[slotIndex]; 

    Widget piece = Container(
      height: 35,
      width: 55, 
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Image.asset(
        'assets/images/stone/$colorId.png', 
        fit: BoxFit.contain,
      ),
    );

    if (isTopItem) {
      return Draggable<int>(
        data: boxIndex, 
        feedback: Material(
          color: Colors.transparent,
          child: AnimatedContainer(
             duration: const Duration(milliseconds: 100),
             height: 40, width: 60, 
             decoration: BoxDecoration(
               boxShadow: [
                 BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 15, offset: const Offset(0, 10))
               ],
             ),
             child: Image.asset(
               'assets/images/stone/$colorId.png',
               fit: BoxFit.contain,
             ),
          ),
        ),
        childWhenDragging: const SizedBox(height: 39), 
        onDragStarted: () {
          _playSound('jump.mp3'); // Bunyi saat diangkat
          setState(() => selectedBoxIndex = boxIndex); 
        },
        onDraggableCanceled: (_, __) => setState(() => selectedBoxIndex = null), 
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          transform: Matrix4.translationValues(0, isBoxSelected ? -20 : 0, 0),
          child: piece,
        ),
      );
    }

    return piece;
  }
}