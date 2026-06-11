import 'package:flutter/material.dart';
import 'dart:ui'; 
import 'dart:math'; 
import 'package:shared_preferences/shared_preferences.dart'; // Import Local Storage
import 'package:audioplayers/audioplayers.dart'; // Import Audio Player

// ==========================================
// DATA MODEL & LEVEL DESIGN
// ==========================================
class MathLevel {
  final int level;
  final int startValue;
  final int targetValue;
  final int maxMoves;
  final List<String> operations;

  MathLevel({
    required this.level,
    required this.startValue,
    required this.targetValue,
    required this.maxMoves,
    required this.operations,
  });
}

// ==========================================
// MAIN GAME SCREEN
// ==========================================
class NeonOaseMathScreen extends StatefulWidget {
  const NeonOaseMathScreen({super.key});

  @override
  State<NeonOaseMathScreen> createState() => _NeonOaseMathScreenState();
}

class _NeonOaseMathScreenState extends State<NeonOaseMathScreen> {
  // 50 LEVEL PREMIUM (Easy to Expert)
  final List<MathLevel> levels = [
    // --- STAGE 1: PEMANASAN (Lv 1 - 10) ---
    MathLevel(level: 1, startValue: 0, targetValue: 8, maxMoves: 2, operations: ["+4", "+2", "-1"]),
    MathLevel(level: 2, startValue: 0, targetValue: 15, maxMoves: 3, operations: ["+5", "+3", "-2"]),
    MathLevel(level: 3, startValue: 2, targetValue: 18, maxMoves: 4, operations: ["+5", "+4", "-2"]),
    MathLevel(level: 4, startValue: 0, targetValue: 21, maxMoves: 3, operations: ["+7", "+4", "-1"]),
    MathLevel(level: 5, startValue: 3, targetValue: 23, maxMoves: 4, operations: ["x2", "+5", "-2"]),
    MathLevel(level: 6, startValue: 5, targetValue: 20, maxMoves: 3, operations: ["x2", "+5", "-3"]),
    MathLevel(level: 7, startValue: 0, targetValue: 24, maxMoves: 3, operations: ["+8", "+4", "-2"]),
    MathLevel(level: 8, startValue: 2, targetValue: 16, maxMoves: 3, operations: ["x2", "x3", "-2"]),
    MathLevel(level: 9, startValue: 10, targetValue: 4, maxMoves: 3, operations: ["÷2", "-2", "+1"]),
    MathLevel(level: 10, startValue: 1, targetValue: 10, maxMoves: 4, operations: ["x3", "+2", "-1"]),

    // --- STAGE 2: MASUKNYA 4 TOMBOL (Lv 11 - 20) ---
    MathLevel(level: 11, startValue: 0, targetValue: 25, maxMoves: 4, operations: ["+5", "x2", "-3", "+1"]),
    MathLevel(level: 12, startValue: 12, targetValue: 3, maxMoves: 3, operations: ["÷2", "-3", "+1", "x2"]),
    MathLevel(level: 13, startValue: 4, targetValue: 20, maxMoves: 3, operations: ["+4", "x2", "-1", "+2"]),
    MathLevel(level: 14, startValue: 7, targetValue: 28, maxMoves: 3, operations: ["+7", "x2", "-2", "÷2"]),
    MathLevel(level: 15, startValue: 0, targetValue: 30, maxMoves: 4, operations: ["+10", "x2", "-5", "+2"]),
    MathLevel(level: 16, startValue: 3, targetValue: 24, maxMoves: 4, operations: ["x2", "+3", "-1", "÷2"]),
    MathLevel(level: 17, startValue: 2, targetValue: 22, maxMoves: 5, operations: ["+4", "x2", "-2", "+1"]),
    MathLevel(level: 18, startValue: 50, targetValue: 10, maxMoves: 3, operations: ["÷5", "-5", "+2", "x2"]),
    MathLevel(level: 19, startValue: 1, targetValue: 32, maxMoves: 5, operations: ["x2", "+1", "-1", "x3"]),
    MathLevel(level: 20, startValue: 0, targetValue: 100, maxMoves: 4, operations: ["+25", "x2", "-10", "+5"]),

    // --- STAGE 3: OTAK PANAS (Lv 21 - 30) ---
    MathLevel(level: 21, startValue: 5, targetValue: 21, maxMoves: 4, operations: ["x3", "+2", "-4", "÷2"]),
    MathLevel(level: 22, startValue: 20, targetValue: 8, maxMoves: 3, operations: ["÷2", "-4", "+2", "x3"]),
    MathLevel(level: 23, startValue: 0, targetValue: 42, maxMoves: 4, operations: ["+7", "x2", "-3", "+5"]),
    MathLevel(level: 24, startValue: 15, targetValue: 3, maxMoves: 3, operations: ["÷5", "+1", "-2", "x4"]),
    MathLevel(level: 25, startValue: 2, targetValue: 36, maxMoves: 4, operations: ["x3", "+6", "x2", "÷2"]),
    MathLevel(level: 26, startValue: 8, targetValue: 40, maxMoves: 3, operations: ["x5", "-10", "+4", "÷2"]),
    MathLevel(level: 27, startValue: 10, targetValue: 50, maxMoves: 4, operations: ["x2", "+10", "-5", "x3"]),
    MathLevel(level: 28, startValue: 0, targetValue: 64, maxMoves: 5, operations: ["+8", "x2", "-4", "+2"]),
    MathLevel(level: 29, startValue: 99, targetValue: 11, maxMoves: 3, operations: ["÷9", "-2", "+4", "x2"]),
    MathLevel(level: 30, startValue: 3, targetValue: 45, maxMoves: 4, operations: ["x3", "+5", "x2", "-3"]),

    // --- STAGE 4: BATU AJAIB AKAR & PANGKAT (Lv 31 - 40) ---
    MathLevel(level: 31, startValue: 16, targetValue: 2, maxMoves: 2, operations: ["√", "÷2", "+1"]),
    MathLevel(level: 32, startValue: 3, targetValue: 81, maxMoves: 2, operations: ["^2", "x3", "-1"]),
    MathLevel(level: 33, startValue: 2, targetValue: 25, maxMoves: 3, operations: ["+3", "^2", "-1", "x2"]),
    MathLevel(level: 34, startValue: 36, targetValue: 3, maxMoves: 3, operations: ["√", "÷2", "+1", "-1"]),
    MathLevel(level: 35, startValue: 2, targetValue: 64, maxMoves: 3, operations: ["x2", "^2", "-1"]),
    MathLevel(level: 36, startValue: 10, targetValue: 10000, maxMoves: 2, operations: ["^2", "x10", "+50"]),
    MathLevel(level: 37, startValue: 81, targetValue: 3, maxMoves: 2, operations: ["√", "-2", "+1", "÷3"]),
    MathLevel(level: 38, startValue: 5, targetValue: 144, maxMoves: 3, operations: ["+7", "^2", "-5", "x2"]),
    MathLevel(level: 39, startValue: 256, targetValue: 4, maxMoves: 2, operations: ["√", "÷2", "-2"]),
    MathLevel(level: 40, startValue: 100, targetValue: 5, maxMoves: 3, operations: ["√", "÷2", "-1", "+4"]),

    // --- STAGE 5: KANGGURU EXPERT (Lv 41 - 50) ---
    MathLevel(level: 41, startValue: 0, targetValue: 99, maxMoves: 5, operations: ["+10", "^2", "-1", "√"]),
    MathLevel(level: 42, startValue: 2, targetValue: 256, maxMoves: 4, operations: ["^2", "x2", "+4", "√"]),
    MathLevel(level: 43, startValue: 625, targetValue: 5, maxMoves: 2, operations: ["√", "÷5", "-10"]),
    MathLevel(level: 44, startValue: 7, targetValue: 400, maxMoves: 3, operations: ["+13", "^2", "÷2", "-5"]),
    MathLevel(level: 45, startValue: 3, targetValue: 6561, maxMoves: 3, operations: ["^2", "+10", "x5"]),
    MathLevel(level: 46, startValue: 10000, targetValue: 10, maxMoves: 2, operations: ["√", "-90", "÷2"]),
    MathLevel(level: 47, startValue: 0, targetValue: 120, maxMoves: 5, operations: ["+11", "^2", "-1", "√"]), 
    MathLevel(level: 48, startValue: 8, targetValue: 4, maxMoves: 4, operations: ["x2", "^2", "√", "÷4"]),
    MathLevel(level: 49, startValue: 12, targetValue: 144, maxMoves: 4, operations: ["÷2", "+6", "^2", "√"]),
    MathLevel(level: 50, startValue: 0, targetValue: 1337, maxMoves: 5, operations: ["+36", "^2", "+41", "√"]), 
  ];

  int currentLevelIndex = 0; 
  late int currentValue;
  late int movesLeft;
  List<int> history = []; 

  // --- AUDIO & SETTING STATE ---
  final AudioPlayer _bgmPlayer = AudioPlayer(); // Khusus BGM
  bool isAudioOn = true;

  MathLevel get currentLevel => levels[currentLevelIndex];

  @override
  void initState() {
    super.initState();
    _loadSettingsAndProgress();
    _initializeLevel();
  }



  void _showTutorialPopup() {
    showDialog(
      context: context,
      barrierDismissible: true, // Player bisa klik di luar gambar untuk menutup
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent, // Latar belakang dialog transparan
        insetPadding: const EdgeInsets.all(20), // Jarak popup ke pinggir layar
        child: GestureDetector(
          onTap: () {
            // JIKA GAMBAR DIPENCET, POPUP TUTUP & LANJUT MAIN
            Navigator.pop(context);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min, // Sesuai ukuran konten
            children: [
              // Bungkus gambar agar sudutnya tumpul (biar rapi)
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/images/mathpopup.png', // MENGAMBIL DARI popup.png
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Tap gambar untuk menutup",
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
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
      _bgmPlayer.play(AssetSource('audio/math/bgm.mp3'));
    }


     int highestLevelSaved = prefs.getInt('math_best_level') ?? 0;

    // Jika highest level masih 0, berarti player baru pertama kali masuk game.
    if (highestLevelSaved == 0) {
      // Berikan jeda 500ms agar UI game muncul dulu, baru ditimpa popup.
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _showTutorialPopup();
        }
      });
    }
  }

  // ==========================================
  // AUDIO PLAYER HELPER (ANTI-CRASH)
  // ==========================================
  void _playSound(String fileName) async {
    if (!isAudioOn) return;

    try {
      // FIRE-AND-FORGET: Buat player sementara agar ketukan cepat tidak crash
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
    int currentBest = prefs.getInt('math_best_level') ?? 0; // Key khusus game ini
    
    if (levelToSave > currentBest) {
      await prefs.setInt('math_best_level', levelToSave);
    }
  }

  void _initializeLevel() {
    currentValue = currentLevel.startValue;
    movesLeft = currentLevel.maxMoves;
    history.clear();
    history.add(currentValue);
  }

  void _showError(String message) {
    _playSound('error.mp3'); // Putar suara error

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.redAccent.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void applyOperation(String op) {
    if (movesLeft <= 0) return;

    int newVal = currentValue;

    // LOGIKA OPERATOR BARU (AKAR & PANGKAT)
    if (op == '√') {
      if (newVal < 0) {
        _showError("Kangguru bingung! Tidak bisa akar angka negatif.");
        return;
      }
      double root = sqrt(newVal);
      if (root % 1 != 0) {
        _showError("Kangguru tersandung! Hasil akar harus bulat.");
        return;
      }
      newVal = root.toInt();
    } else if (op == '^2') {
      newVal = newVal * newVal;
    } else {
      // LOGIKA MATEMATIKA DASAR
      String operator = op.substring(0, 1);
      int number = int.parse(op.substring(1));

      if (operator == '+') newVal += number;
      if (operator == '-') newVal -= number;
      if (operator == 'x') newVal *= number;
      if (operator == '÷') {
        if (currentValue % number != 0) {
          _showError("Kangguru tersandung! Hasil bagi harus bulat.");
          return;
        }
        newVal = currentValue ~/ number;
      }
    }

    _playSound('jump.mp3'); // Putar efek saat melompat

    setState(() {
      currentValue = newVal;
      movesLeft--;
      history.add(currentValue);
    });

    checkWinCondition();
  }

  void undoMove() {
    if (history.length > 1) {
      _playSound('undo.mp3'); // Putar efek undo

      setState(() {
        history.removeLast();
        currentValue = history.last;
        movesLeft++;
      });
    }
  }

  void checkWinCondition() {
    if (currentValue == currentLevel.targetValue) {
      _playSound('win.mp3'); // Putar suara menang!
      _saveBestLevel(currentLevel.level); // Simpan progres

      Future.delayed(const Duration(milliseconds: 500), showWinDialog);
    } else if (movesLeft == 0 && currentValue != currentLevel.targetValue) {
      _playSound('error.mp3'); // Putar suara error kehabisan langkah

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Kehabisan Langkah!", style: TextStyle(fontWeight: FontWeight.bold)),
          action: SnackBarAction(label: "UNDO", onPressed: undoMove, textColor: Colors.yellowAccent),
          backgroundColor: Colors.orange.shade800,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(30.0),
          decoration: BoxDecoration(
            color: const Color(0xFF1E212D).withOpacity(0.9),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.5), width: 2),
            boxShadow: const [BoxShadow(color: Color(0xFF00E5FF), blurRadius: 20, spreadRadius: -5)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/kanggoro.png', height: 100),
              const SizedBox(height: 20),
              const Text("LUAR BIASA!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2)),
              const SizedBox(height: 10),
              const Text("Kamu berhasil mencapai Oase", style: TextStyle(fontSize: 14, color: Colors.white70)),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E5FF),
                    foregroundColor: const Color(0xFF0D1117),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 10,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    nextLevel();
                  },
                  child: Text(
                    currentLevelIndex < levels.length - 1 ? "LANJUTKAN" : "TAMAT!", 
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  void nextLevel() {
    setState(() {
      if (currentLevelIndex < levels.length - 1) {
        currentLevelIndex++;
        _initializeLevel();
      } else {
        currentLevelIndex = 0; 
        _initializeLevel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color panelBg = Color(0x9911141A); 
    const Color accentGlow = Color(0xFF00E5FF);

    double progress = (currentValue - currentLevel.startValue) / 
                      (currentLevel.targetValue - currentLevel.startValue == 0 ? 1 : currentLevel.targetValue - currentLevel.startValue);
    progress = progress.clamp(0.0, 1.0);

    // Hitung ukuran font tombol
    double btnFontSize = currentLevel.operations.length > 3 ? 24 : 32;

    return Scaffold(
      backgroundColor: Colors.black, 
      body: Stack(
        children: [
          // --- 1. BACKGROUND ---
          Positioned.fill(
            child: Image.asset('assets/images/oase_bg.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(0.5), Colors.transparent, Colors.black.withOpacity(0.7)],
                ),
              ),
            ),
          ),

          // --- 2. MAIN UI ---
          SafeArea(
            child: Column(
              children: [
                // --- HEADER ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("LEVEL ${currentLevel.level}", 
                            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 2, shadows: [Shadow(color: Colors.black54, blurRadius: 10, offset: Offset(0,3))])
                          ),
                          Text("Cari Sumber Air", style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16, fontWeight: FontWeight.w500)),
                        ],
                      ),
                      Row(
                        children: [
                          // Tombol X (Close/Keluar Game)
                          
                          Container(
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle, border: Border.all(color: Colors.white24)),
                            child: IconButton(
                              onPressed: () => Navigator.pop(context), 
                              icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28)
                            ),
                          ),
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
                          // Tombol Refresh Level
                          Container(
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle, border: Border.all(color: Colors.white24)),
                            child: IconButton(onPressed: () => setState(() => _initializeLevel()), icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 28)),
                          ),
                        ],
                      )
                    ],
                  ),
                ),

                // --- SISA LOMPATAN ---
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 24),
                      decoration: BoxDecoration(color: panelBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.15))),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Sisa Lompatan", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
                          Row(
                            children: List.generate(currentLevel.maxMoves, (index) {
                              bool isActive = index < movesLeft;
                              return Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Icon(Icons.pets, size: 20, color: isActive ? accentGlow : Colors.white.withOpacity(0.2), shadows: isActive ? [const BoxShadow(color: accentGlow, blurRadius: 10)] : []),
                              );
                            }),
                          )
                        ],
                      ),
                    ),
                  ),
                ),

                // --- AREA GAME (OASE & KANGGURU) ---
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: 20,
                        child: Column(
                          children: [
                            const Text("OASE", style: TextStyle(color: accentGlow, fontWeight: FontWeight.w900, letterSpacing: 4, fontSize: 16, shadows: [Shadow(color: Colors.black, blurRadius: 10)])),
                            const SizedBox(height: 8),
                            Container(
                              width: 90, height: 90,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle, color: const Color(0xFF003344).withOpacity(0.7),
                                border: Border.all(color: accentGlow, width: 3),
                                boxShadow: [BoxShadow(color: accentGlow.withOpacity(0.5), blurRadius: 25)],
                              ),
                              alignment: Alignment.center,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.water_drop, color: accentGlow, size: 24),
                                  Text("${currentLevel.targetValue}", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutBack, 
                        bottom: 20 + ((MediaQuery.of(context).size.height * 0.28) * progress),
                        left: 0, right: 0,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: currentValue.toDouble(), end: currentValue.toDouble()),
                          duration: const Duration(milliseconds: 300),
                          builder: (context, val, child) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF8B5A2B), borderRadius: BorderRadius.circular(25),
                                    border: Border.all(color: const Color(0xFFD2B48C), width: 2),
                                    boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 15, offset: Offset(0, 8)), BoxShadow(color: Color(0xFFD2B48C), blurRadius: 10, spreadRadius: -2)],
                                  ),
                                  alignment: Alignment.center, width: 100, 
                                  child: Text(val.toInt().toString(), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
                                ),
                                const SizedBox(height: 15),
                                Image.asset('assets/images/kanggoro.png', height: 130, fit: BoxFit.contain),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // --- TOMBOL OPERASI ---
                ClipRRect(
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      padding: const EdgeInsets.only(top: 30, bottom: 40, left: 16, right: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A0E17).withOpacity(0.85),
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
                        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1), width: 1.5)),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, -5))],
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("PILIH LOMPATAN", style: TextStyle(color: Colors.white54, fontSize: 13, letterSpacing: 2, fontWeight: FontWeight.w700)),
                                GestureDetector(
                                  onTap: undoMove,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(color: history.length > 1 ? Colors.white.withOpacity(0.1) : Colors.transparent, borderRadius: BorderRadius.circular(15)),
                                    child: Row(
                                      children: [
                                        Icon(Icons.undo_rounded, color: history.length > 1 ? Colors.white : Colors.white24, size: 16),
                                        const SizedBox(width: 6),
                                        Text("UNDO", style: TextStyle(color: history.length > 1 ? Colors.white : Colors.white24, fontWeight: FontWeight.bold, fontSize: 13)),
                                      ],
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                          const SizedBox(height: 25),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: currentLevel.operations.map((op) {
                              
                              Color opColor = Colors.white;
                              Color glowColor = Colors.white30;

                              if (op.startsWith('+')) { opColor = const Color(0xFF69F0AE); glowColor = const Color(0xFF69F0AE).withOpacity(0.3); }
                              else if (op.startsWith('-')) { opColor = const Color(0xFFFF5252); glowColor = const Color(0xFFFF5252).withOpacity(0.3); }
                              else if (op.startsWith('x') || op.startsWith('^')) { opColor = const Color(0xFFFFD740); glowColor = const Color(0xFFFFD740).withOpacity(0.3); }
                              else if (op.startsWith('÷') || op.startsWith('√')) { opColor = const Color(0xFF40C4FF); glowColor = const Color(0xFF40C4FF).withOpacity(0.3); }

                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6.0),
                                  child: GestureDetector(
                                    onTap: () => applyOperation(op),
                                    child: Container(
                                      height: 75,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1A1F2B), borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: opColor.withOpacity(0.5), width: 2),
                                        boxShadow: [BoxShadow(color: glowColor, blurRadius: 15, spreadRadius: 1), const BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 5))],
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(op, style: TextStyle(fontSize: btnFontSize, fontWeight: FontWeight.w900, color: opColor, shadows: [Shadow(color: opColor, blurRadius: 10)])),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}