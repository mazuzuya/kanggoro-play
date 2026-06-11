import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

class LevelData {
  final int level;
  final String parentWord;
  final String targetWord;
  final String clue;

  LevelData({
    required this.level,
    required this.parentWord,
    required this.targetWord,
    required this.clue,
  });
}

// ==========================================
// SCREEN UTAMA GAME
// ==========================================
class KangarooGameScreen extends StatefulWidget {
  const KangarooGameScreen({super.key});

  @override
  State<KangarooGameScreen> createState() => _KangarooGameScreenState();
}

class _KangarooGameScreenState extends State<KangarooGameScreen> {
  // Sistem Koin & Skor
  int coins = 50;
  final int hintCost = 10;
  final int levelReward = 15;

  int currentLevelIndex = 0;
  List<int> selectedIndices = [];
  bool isError = false;
  bool isSuccess = false;

  // --- AUDIO & SETTINGS STATE ---
  final AudioPlayer _bgmPlayer = AudioPlayer(); // Khusus untuk BGM
  bool isAudioOn = true;

  LevelData get currentLevel => levels[currentLevelIndex];

  // ==========================================
  // DATABASE 50 LEVEL KANGAROO WORDS
  // ==========================================
  final List<LevelData> levels = [
    LevelData(
      level: 1,
      parentWord: "MASCULINE",
      targetWord: "MALE",
      clue: "Sifat laki-laki / Jantan",
    ),
    LevelData(
      level: 2,
      parentWord: "OBSERVE",
      targetWord: "SEE",
      clue: "Melihat atau memperhatikan",
    ),
    LevelData(
      level: 3,
      parentWord: "SALVAGE",
      targetWord: "SAVE",
      clue: "Menyelamatkan dari kerusakan",
    ),
    LevelData(
      level: 4,
      parentWord: "BLOSSOM",
      targetWord: "BLOOM",
      clue: "Bunga yang sedang merekah",
    ),
    LevelData(
      level: 5,
      parentWord: "DECEASED",
      targetWord: "DEAD",
      clue: "Sudah tidak bernyawa",
    ),
    LevelData(
      level: 6,
      parentWord: "ENCOURAGE",
      targetWord: "URGE",
      clue: "Mendorong atau mendesak",
    ),
    LevelData(
      level: 7,
      parentWord: "DESTRUCTION",
      targetWord: "RUIN",
      clue: "Kehancuran total",
    ),
    LevelData(
      level: 8,
      parentWord: "APPROPRIATE",
      targetWord: "APT",
      clue: "Tepat atau cocok",
    ),
    LevelData(
      level: 9,
      parentWord: "BARREN",
      targetWord: "BARE",
      clue: "Kosong atau tandus",
    ),
    LevelData(
      level: 10,
      parentWord: "CAPABLE",
      targetWord: "ABLE",
      clue: "Mampu melakukan sesuatu",
    ),
    LevelData(
      level: 11,
      parentWord: "CATALOGUE",
      targetWord: "LOG",
      clue: "Daftar atau catatan",
    ),
    LevelData(
      level: 12,
      parentWord: "CONTAINER",
      targetWord: "CAN",
      clue: "Wadah atau kaleng",
    ),
    LevelData(
      level: 13,
      parentWord: "CURTAIL",
      targetWord: "CUT",
      clue: "Memotong atau mengurangi",
    ),
    LevelData(
      level: 14,
      parentWord: "DELIBERATE",
      targetWord: "DEBATE",
      clue: "Membahas atau berdebat",
    ),
    LevelData(
      level: 15,
      parentWord: "EVACUATE",
      targetWord: "VACATE",
      clue: "Mengosongkan tempat",
    ),
    LevelData(
      level: 16,
      parentWord: "EXISTS",
      targetWord: "IS",
      clue: "Ada / Eksis",
    ),
    LevelData(
      level: 17,
      parentWord: "EXULTATION",
      targetWord: "ELATION",
      clue: "Kegembiraan luar biasa",
    ),
    LevelData(
      level: 18,
      parentWord: "FACADE",
      targetWord: "FACE",
      clue: "Wajah atau tampilan depan",
    ),
    LevelData(
      level: 19,
      parentWord: "FRAGILE",
      targetWord: "FRAIL",
      clue: "Rapuh / Mudah patah",
    ),
    LevelData(
      level: 20,
      parentWord: "HONOURABLE",
      targetWord: "NOBLE",
      clue: "Mulia atau terhormat",
    ),
    LevelData(
      level: 21,
      parentWord: "HOSTELRY",
      targetWord: "HOTEL",
      clue: "Tempat penginapan",
    ),
    LevelData(
      level: 22,
      parentWord: "ILLUMINATE",
      targetWord: "LIT",
      clue: "Diterangi cahaya",
    ),
    LevelData(
      level: 23,
      parentWord: "INDOLENT",
      targetWord: "IDLE",
      clue: "Berdiam diri / Malas",
    ),
    LevelData(
      level: 24,
      parentWord: "INFLAMMABLE",
      targetWord: "FLAME",
      clue: "Berhubungan dengan api",
    ),
    LevelData(
      level: 25,
      parentWord: "INSTRUCTOR",
      targetWord: "TUTOR",
      clue: "Pengajar atau pembimbing",
    ),
    LevelData(
      level: 26,
      parentWord: "JOVIALITY",
      targetWord: "JOY",
      clue: "Rasa suka cita",
    ),
    LevelData(
      level: 27,
      parentWord: "LIONESS",
      targetWord: "LION",
      clue: "Kucing besar Afrika",
    ),
    LevelData(
      level: 28,
      parentWord: "MUNICIPALITY",
      targetWord: "CITY",
      clue: "Kawasan perkotaan",
    ),
    LevelData(
      level: 29,
      parentWord: "PANTALOONS",
      targetWord: "PANTS",
      clue: "Pakaian penutup kaki",
    ),
    LevelData(
      level: 30,
      parentWord: "PERIMETER",
      targetWord: "RIM",
      clue: "Tepi atau batas luar",
    ),
    LevelData(
      level: 31,
      parentWord: "PLAGIARIST",
      targetWord: "LIAR",
      clue: "Seorang pembohong / penipu",
    ),
    LevelData(
      level: 32,
      parentWord: "PRECIPITATION",
      targetWord: "RAIN",
      clue: "Air yang turun dari langit",
    ),
    LevelData(
      level: 33,
      parentWord: "PROSECUTE",
      targetWord: "SUE",
      clue: "Menuntut ke pengadilan",
    ),
    LevelData(
      level: 34,
      parentWord: "RAMBUNCTIOUS",
      targetWord: "RAUCOUS",
      clue: "Sangat riuh / berisik",
    ),
    LevelData(
      level: 35,
      parentWord: "REGULATE",
      targetWord: "RULE",
      clue: "Aturan atau mengendalikan",
    ),
    LevelData(
      level: 36,
      parentWord: "RESPITE",
      targetWord: "REST",
      clue: "Waktu istirahat sejenak",
    ),
    LevelData(
      level: 37,
      parentWord: "REVOLUTION",
      targetWord: "REVOLT",
      clue: "Pemberontakan / Perubahan",
    ),
    LevelData(
      level: 38,
      parentWord: "SATISFIED",
      targetWord: "SATED",
      clue: "Terpuaskan",
    ),
    LevelData(
      level: 39,
      parentWord: "SCION",
      targetWord: "SON",
      clue: "Anak atau keturunan",
    ),
    LevelData(
      level: 40,
      parentWord: "SEPARATE",
      targetWord: "PART",
      clue: "Bagian yang terpisah",
    ),
    LevelData(
      level: 41,
      parentWord: "SUPERVISOR",
      targetWord: "SUPERIOR",
      clue: "Atasan dalam pekerjaan",
    ),
    LevelData(
      level: 42,
      parentWord: "SURFACE",
      targetWord: "FACE",
      clue: "Bagian paling luar / Permukaan",
    ),
    LevelData(
      level: 43,
      parentWord: "SURROUND",
      targetWord: "ROUND",
      clue: "Mengelilingi / Membulati",
    ),
    LevelData(
      level: 44,
      parentWord: "ACTION",
      targetWord: "ACT",
      clue: "Sebuah tindakan",
    ),
    LevelData(
      level: 45,
      parentWord: "ADVERTISE",
      targetWord: "ADVISE",
      clue: "Memberitahu / Menyarankan",
    ),
    LevelData(
      level: 46,
      parentWord: "ALONE",
      targetWord: "LONE",
      clue: "Sendirian",
    ),
    LevelData(
      level: 47,
      parentWord: "AMICABILITY",
      targetWord: "AMIABILITY",
      clue: "Sifat ramah dan bersahabat",
    ),
    LevelData(
      level: 48,
      parentWord: "ARENA",
      targetWord: "AREA",
      clue: "Tempat pertunjukan",
    ),
    LevelData(
      level: 49,
      parentWord: "CARRIAGE",
      targetWord: "CAR",
      clue: "Alat transportasi",
    ),
    LevelData(
      level: 50,
      parentWord: "CHARIOT",
      targetWord: "CART",
      clue: "Kereta beroda",
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadSettingsAndProgress();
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
      _bgmPlayer.play(AssetSource('audio/kangooro_game/bgm.mp3'));
    }

    // --- LOGIKA POPUP TUTORIAL OLEH BRO ---
    // Ambil highest level tersimpan. Default 0 jika belum ada.
    int highestLevelSaved = prefs.getInt('kangaroo_best_level') ?? 0;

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
                  'assets/images/wordpopup.png', // MENGAMBIL DARI popup.png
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

  // ==========================================
  // AUDIO PLAYER HELPER (ANTI-CRASH)
  // ==========================================
  void _playSound(String fileName) async {
    if (!isAudioOn) return;

    try {
      // FIRE-AND-FORGET: Buat player sementara agar ketukan cepat tidak crash (IllegalStateException)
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
    int currentBest = prefs.getInt('kangaroo_best_level') ?? 0;

    if (levelToSave > currentBest) {
      await prefs.setInt('kangaroo_best_level', levelToSave);
    }
  }

  // ==========================================
  // GAME LOGIC
  // ==========================================
  void onLetterTap(int index) {
    if (selectedIndices.contains(index) || isSuccess) return;

    _playSound('jump.mp3'); // Play tap sound

    setState(() {
      selectedIndices.add(index);
      isError = false;
    });

    if (selectedIndices.length == currentLevel.targetWord.length) {
      checkAnswer();
    }
  }

  void onUndoTap(int indexInSelected) {
    if (isSuccess) return;

    _playSound('undo.mp3'); // Play undo sound

    setState(() {
      selectedIndices.removeAt(indexInSelected);
    });
  }

  void useHint() {
    if (coins < hintCost ||
        selectedIndices.length == currentLevel.targetWord.length) {
      _playSound('error.mp3'); // Play error if can't use hint
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            coins < hintCost
                ? "Koin tidak cukup! Butuh $hintCost koin."
                : "Kotak sudah penuh!",
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    _playSound('jump.mp3'); // Atau gunakan hint.mp3 jika punya

    int nextTargetIndex = selectedIndices.length;
    String nextLetterNeeded = currentLevel.targetWord[nextTargetIndex];
    int searchStartIndex = selectedIndices.isEmpty
        ? 0
        : selectedIndices.last + 1;

    for (int i = searchStartIndex; i < currentLevel.parentWord.length; i++) {
      if (currentLevel.parentWord[i] == nextLetterNeeded &&
          !selectedIndices.contains(i)) {
        setState(() {
          coins -= hintCost;
        });
        onLetterTap(i);
        break;
      }
    }
  }

  void checkAnswer() {
    String formedWord = selectedIndices
        .map((index) => currentLevel.parentWord[index])
        .join('');

    if (formedWord == currentLevel.targetWord) {
      bool isChronological = true;
      for (int i = 0; i < selectedIndices.length - 1; i++) {
        if (selectedIndices[i] > selectedIndices[i + 1]) {
          isChronological = false;
          break;
        }
      }

      if (isChronological) {
        _playSound('win.mp3'); // Play WIN sound!

        // Simpan progress ke setting saat level berhasil dijawab
        _saveBestLevel(currentLevel.level);

        setState(() => isSuccess = true);
        showSuccessDialog();
      } else {
        triggerError();
      }
    } else {
      triggerError();
    }
  }

  void triggerError() {
    _playSound('error.mp3'); // Play ERROR sound!

    setState(() => isError = true);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          selectedIndices.clear();
          isError = false;
        });
      }
    });
  }

  void showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFF1E1E2C),
        elevation: 20,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.stars_rounded,
                color: Color(0xFFD4AF37),
                size: 60,
              ),
              const SizedBox(height: 16),
              const Text(
                "TEPAT SEKALI!",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Kamu menemukan kata\n'${currentLevel.targetWord}'\ndi dalam '${currentLevel.parentWord}'",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.monetization_on,
                      color: Colors.greenAccent,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "+$levelReward Koin",
                      style: const TextStyle(
                        color: Colors.greenAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: Colors.black87,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    nextLevel();
                  },
                  child: const Text(
                    "LANJUTKAN",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void nextLevel() {
    setState(() {
      coins += levelReward;
      if (currentLevelIndex < levels.length - 1) {
        currentLevelIndex++;
      } else {
        currentLevelIndex = 0;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Luar Biasa! Semua level selesai!")),
        );
      }
      selectedIndices.clear();
      isSuccess = false;
    });
  }

  // ==========================================
  // BUILD UI
  // ==========================================
  @override
  Widget build(BuildContext context) {
    const Color bgDark = Color(0xFF0F1015);
    const Color cardColor = Color(0xFF1B1D26);
    const Color accentGold = Color(0xFFD4AF37);
    const Color accentError = Color(0xFFFF4C4C);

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
              // --- CUSTOM APP BAR ---
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 15.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "LEVEL ${currentLevel.level}",
                          style: const TextStyle(
                            color: accentGold,
                            fontWeight: FontWeight.w900,
                            fontSize: 26,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Dari ${levels.length} Level",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        // Tombol kembali (keluar dari game)
                        Container(
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                            },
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: accentGold.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.monetization_on_rounded,
                                color: accentGold,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "$coins",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // --- PROGRESS BAR ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: LinearProgressIndicator(
                  value: currentLevel.level / levels.length,
                  backgroundColor: cardColor,
                  valueColor: const AlwaysStoppedAnimation<Color>(accentGold),
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              const SizedBox(height: 40),

              // --- CLUE CARD & HINT BUTTON ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 10),
                            ),
                          ],
                          border: Border.all(
                            color: Colors.white.withOpacity(0.05),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.lightbulb_outline,
                                  color: accentGold,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "PETUNJUK",
                                  style: TextStyle(
                                    color: accentGold.withOpacity(0.8),
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              currentLevel.clue,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    GestureDetector(
                      onTap: useHint,
                      child: Container(
                        height: 90,
                        width: 70,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2A2D3E), cardColor],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: accentGold.withOpacity(0.2),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.search_rounded, color: accentGold),
                            const SizedBox(height: 6),
                            Text(
                              "-$hintCost",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 50),

              // --- TARGET WORD SLOTS (JOEY WORD) ---
              Center(
                child: Wrap(
                  spacing: 12,
                  children: List.generate(currentLevel.targetWord.length, (
                    index,
                  ) {
                    bool hasLetter = index < selectedIndices.length;
                    String letter = hasLetter
                        ? currentLevel.parentWord[selectedIndices[index]]
                        : "";

                    return GestureDetector(
                      onTap: () {
                        if (hasLetter) onUndoTap(index);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutBack,
                        width: 55,
                        height: 65,
                        decoration: BoxDecoration(
                          color: isError
                              ? accentError.withOpacity(0.2)
                              : hasLetter
                              ? accentGold
                              : cardColor,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: isError
                                ? accentError
                                : hasLetter
                                ? accentGold
                                : Colors.white.withOpacity(0.1),
                            width: 2,
                          ),
                          boxShadow: hasLetter
                              ? [
                                  BoxShadow(
                                    color: accentGold.withOpacity(0.4),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ]
                              : [
                                  const BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                  ),
                                ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          letter,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: isError
                                ? accentError
                                : hasLetter
                                ? bgDark
                                : Colors.transparent,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const Spacer(),

              // --- PARENT WORD TILES (KANGAROO) ---
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 30,
                  horizontal: 15,
                ),
                decoration: BoxDecoration(
                  color: cardColor.withOpacity(0.5),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                  border: Border(
                    top: BorderSide(color: Colors.white.withOpacity(0.05)),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      "TAP HURUF SESUAI URUTAN",
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 15,
                        alignment: WrapAlignment.center,
                        children: List.generate(
                          currentLevel.parentWord.length,
                          (index) {
                            bool isSelected = selectedIndices.contains(index);

                            return GestureDetector(
                              onTap: () => onLetterTap(index),
                              child: AnimatedScale(
                                scale: isSelected ? 0.85 : 1.0,
                                duration: const Duration(milliseconds: 150),
                                child: AnimatedOpacity(
                                  duration: const Duration(milliseconds: 200),
                                  opacity: isSelected ? 0.2 : 1.0,
                                  child: Container(
                                    width: 50,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF383C4A),
                                          Color(0xFF262933),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black54,
                                          blurRadius: 6,
                                          offset: Offset(2, 4),
                                        ),
                                        BoxShadow(
                                          color: Colors.white12,
                                          blurRadius: 2,
                                          offset: Offset(-1, -1),
                                        ),
                                      ],
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.08),
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      currentLevel.parentWord[index],
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
