import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:audioplayers/audioplayers.dart'; // Import audioplayers


// HALAMAN SETTING
// ==========================================
class SettingScreen extends StatefulWidget {
  final AudioPlayer dashboardPlayer; // Menerima player dari Dashboard

  const SettingScreen({super.key, required this.dashboardPlayer});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final Color highlightColor = const Color(0xFFE07A25);
  final Color panelColor = Colors.black.withOpacity(0.6);

  bool isAudioOn = true;
  int bestKangarooLevel = 0; 
  int bestMathLevel = 0;     
  int bestPouchLevel = 0;    
  int bestSortLevel = 0;     

  @override
  void initState() {
    super.initState();
    _loadSettingsData();
  }

  Future<void> _loadSettingsData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isAudioOn = prefs.getBool('audio_on') ?? true;
      bestKangarooLevel = prefs.getInt('kangaroo_best_level') ?? 0;
      bestMathLevel = prefs.getInt('math_best_level') ?? 0;
      bestPouchLevel = prefs.getInt('pouch_best_level') ?? 0;
      bestSortLevel = prefs.getInt('sort_best_level') ?? 0;
    });
  }

  // ==========================================
  // FUNGSI TOGGLE AUDIO SECARA REAL-TIME
  // ==========================================
  Future<void> _toggleAudio(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isAudioOn = value;
    });
    await prefs.setBool('audio_on', isAudioOn);

    // KONTROL BGM DASHBOARD LANGSUNG DARI SINI
    if (isAudioOn) {
      widget.dashboardPlayer.resume(); // Nyalakan lagi
    } else {
      widget.dashboardPlayer.pause();  // Matikan seketika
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
              // --- APP BAR CUSTOM ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: panelColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Text(
                      "PENGATURAN",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: highlightColor,
                        letterSpacing: 2,
                        shadows: const [Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(1, 1))],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // --- PANEL PENGATURAN AUDIO ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  decoration: BoxDecoration(
                    color: panelColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isAudioOn ? Icons.music_note_rounded : Icons.music_off_rounded,
                            color: isAudioOn ? highlightColor : Colors.white54,
                            size: 28,
                          ),
                          const SizedBox(width: 15),
                          const Text(
                            "Musik & Suara",
                            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Switch(
                        value: isAudioOn,
                        onChanged: _toggleAudio, // Panggil fungsi yang mengontrol player
                        activeColor: highlightColor,
                        activeTrackColor: highlightColor.withOpacity(0.5),
                        inactiveThumbColor: Colors.grey,
                        inactiveTrackColor: Colors.white24,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // --- PANEL PROGRES GAME ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: panelColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD700), size: 24),
                          const SizedBox(width: 10),
                          Text(
                            "PROGRES TERBAIK",
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      _buildProgressRow("Word Picker", bestKangarooLevel, 50),
                      const Divider(color: Colors.white12, height: 30, thickness: 1),
                      _buildProgressRow("Kangaroo Math", bestMathLevel, 50),
                      const Divider(color: Colors.white12, height: 30, thickness: 1),
                      _buildProgressRow("Pouch Packer", bestPouchLevel, 50),
                      const Divider(color: Colors.white12, height: 30, thickness: 1),
                      _buildProgressRow("Gem Sorter", bestSortLevel, 50),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressRow(String gameName, int currentLevel, int maxLevel) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          gameName,
          style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
        ),
        Row(
          children: [
            Text(
              "Lv $currentLevel",
              style: TextStyle(
                color: currentLevel == maxLevel ? const Color(0xFFFFD700) : highlightColor, 
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              " / $maxLevel",
              style: const TextStyle(color: Colors.white38, fontSize: 14),
            ),
          ],
        )
      ],
    );
  }
}