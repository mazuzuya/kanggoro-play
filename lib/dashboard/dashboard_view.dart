import 'package:flutter/material.dart';
import 'package:kanggoro/kangoroo%20words/kangooro_words_view.dart';
import 'package:kanggoro/math%20game/math_game_view.dart';
import 'package:kanggoro/pouch%20packer/pouch_packer_view.dart';
import 'package:kanggoro/setting/setting_view.dart';
import 'package:kanggoro/sort%20puzzle/sort_puzzle.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart'; 

// Sesuaikan import ini dengan struktur folder kamu
// import 'package:kanggoro/kangoroo%20words/kangooro_words_view.dart';
// import 'package:kanggoro/math%20game/math_game_view.dart';
// import 'package:kanggoro/pouch%20packer/pouch_packer_view.dart';
// import 'package:kanggoro/setting/setting_view.dart';
// import 'package:kanggoro/sort%20puzzle/sort_puzzle.dart';

// ==========================================
// DASHBOARD SCREEN (Hanya ada satu class ini)
// ==========================================
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AudioPlayer _dashboardBgmPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _initDashboardAudio();
  }

  @override
  void dispose() {
    _dashboardBgmPlayer.stop();
    _dashboardBgmPlayer.dispose();
    super.dispose();
  }

  // ==========================================
  // INISIALISASI AUDIO DASHBOARD
  // ==========================================
  Future<void> _initDashboardAudio() async {
    final prefs = await SharedPreferences.getInstance();
    bool isAudioOn = prefs.getBool('audio_on') ?? true;

    await _dashboardBgmPlayer.setReleaseMode(ReleaseMode.loop);
    await _dashboardBgmPlayer.setSource(AssetSource('audio/bgm.mp3'));

    if (isAudioOn) {
      await _dashboardBgmPlayer.resume(); 
    }
  }

  // ==========================================
  // FUNGSI NAVIGASI KHUSUS KE GAME (PAUSE/RESUME BGM)
  // ==========================================
  // ==========================================
  // FUNGSI NAVIGASI KHUSUS KE GAME (PAUSE/RESUME BGM)
  // ==========================================
  void _navigateToGame(Widget gameScreen) async {
    // 1. Pause lagu dashboard dengan Try-Catch (Jaring Pengaman)
    try {
      await _dashboardBgmPlayer.pause();
    } catch (e) {
      debugPrint("Gagal mem-pause audio: $e");
    }

    if (!mounted) return;
    
    // 2. Pindah ke layar Game (Pasti akan tereksekusi sekarang)
    await Navigator.push(context, MaterialPageRoute(builder: (_) => gameScreen));

    // 3. Pas balik ke Dashboard, cek apakah audio setting On
    try {
      final prefs = await SharedPreferences.getInstance();
      bool isAudioOn = prefs.getBool('audio_on') ?? true;
      
      if (isAudioOn && mounted) {
        await _dashboardBgmPlayer.resume(); 
      }
    } catch (e) {
      debugPrint("Gagal me-resume audio: $e");
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/dashboard/bg.png'),
            fit: BoxFit.cover, 
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 15),

              // --- TOMBOL SETTINGS DI POJOK KANAN ATAS ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: BouncingImageButton(
                    imagePath: 'assets/images/dashboard/setting.png',
                    width: 40,  
                    height: 50,
                    onTap: () async {
                      // Buka Setting, jangan di-pause biar kedengeran saat On/Off
                      await Navigator.push(
                        context, 
                        MaterialPageRoute(builder: (_) => SettingScreen(dashboardPlayer: _dashboardBgmPlayer))
                      );
                    },
                  ),
                ),
              ),

              // --- PAPAN TAG PALING ATAS ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40.0),
                child: Image.asset(
                  'assets/images/dashboard/tag.png',
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 40), 

              // --- 4 TOMBOL GAME (GRID) ---
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: GridView.count(
                    physics: const BouncingScrollPhysics(),
                    crossAxisCount: 2, 
                    crossAxisSpacing: 25, 
                    mainAxisSpacing: 25, 
                    childAspectRatio: 1.0, 
                    children: [
                      // Tombol 1: Pakai fungsi khusus _navigateToGame
                      BouncingImageButton(
                        imagePath: 'assets/images/dashboard/1.png',
                        onTap: () {
                          // Jangan pakai Navigator.push di sini lagi!
                          _navigateToGame(const GemSortPuzzleScreen());
                        },
                      ),
                      
                      // Tombol 2
                      BouncingImageButton(
                        imagePath: 'assets/images/dashboard/2.png',
                        onTap: () {
                          _navigateToGame(const PouchPackerGame());
                        },
                      ),

                      // Tombol 3
                      BouncingImageButton(
                        imagePath: 'assets/images/dashboard/3.png',
                        onTap: () {
                          _navigateToGame(const KangarooGameScreen());
                        },
                      ),

                      // Tombol 4
                      BouncingImageButton(
                        imagePath: 'assets/images/dashboard/4.png',
                        onTap: () {
                          _navigateToGame(const NeonOaseMathScreen());
                        },
                      ),
                    ],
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
}

// ==========================================
// CUSTOM WIDGET: TOMBOL GAMBAR MANTUL
// ==========================================
class BouncingImageButton extends StatefulWidget {
  final String imagePath;
  final VoidCallback onTap;
  final double? width;  
  final double? height; 

  const BouncingImageButton({
    super.key,
    required this.imagePath,
    required this.onTap,
    this.width,
    this.height,
  });

  @override
  State<BouncingImageButton> createState() => _BouncingImageButtonState();
}

class _BouncingImageButtonState extends State<BouncingImageButton> with SingleTickerProviderStateMixin {
  late double _scale;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 0.1,
    )..addListener(() {
        setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _tapDown(TapDownDetails details) => _controller.forward();
  void _tapCancel() => _controller.reverse();

  void _tapUp(TapUpDetails details) {
    _controller.reverse();
    Future.delayed(const Duration(milliseconds: 100), widget.onTap);
  }

  @override
  Widget build(BuildContext context) {
    _scale = 1 - _controller.value;

    return GestureDetector(
      onTapDown: _tapDown,
      onTapUp: _tapUp,
      onTapCancel: _tapCancel,
      child: Transform.scale(
        scale: _scale,
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 6))
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(widget.imagePath, fit: BoxFit.cover),
            ),
          ),
        ),
      ),
    );
  }
}