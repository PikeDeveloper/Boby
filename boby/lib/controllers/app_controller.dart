import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'package:boby/services/storage_service.dart';
import 'package:boby/services/firebase_service.dart';
import 'dart:math';

class AppController extends GetxController {
  //------------General------------------------------

  var backGroundImage = "".obs;
  var currentPage = 4.obs;
  var cardSelected = "".obs;
  var bonusScreen = 7.obs;
  var gameSelected = "DragAndDrop".obs;
  var menuOpen = true.obs;
  var celebrationVisible = false.obs; // controls celebration overlay visibility
  var isTrainingMode = false.obs;
  
  // Firebase Stats Tracking
  var currentChildId = "".obs;
  var currentChildName = "".obs;
  var currentParentEmail = "".obs;
  var firebaseEnabled = false.obs;

  // Tales Randomization
  final List<int> _availableTalesIndices = [];

  //---------noShow------------------------------
  var noShow = "no".obs;

  //------------MatchIt settings flags------------------------------
  // Control which types of rounds are enabled in MatchItScreen
  var enableNumbers = true.obs;
  var enableColors = true.obs; // color matching round (shape+color)
  var enableObjects = true.obs; // figures from Constants.assets

  //------------Audio Players------------------------------
  final Map<String, AudioPlayer> _audioPlayers = {};
  final Set<String> _loadedSounds = {};
  AudioPlayer? _currentAudioPlayer;

  // Getter to access current audio player for external listeners
  AudioPlayer? get currentAudioPlayer => _currentAudioPlayer;

  // Sound paths
  final String winSound = "assets/sounds/winner-game.wav";
  final String bubblePopSound = "assets/sounds/bubble-pop.wav";
  final String gameBonusSound = "assets/sounds/game-bonus.wav";
  final String gameOverSound = "assets/sounds/game-over-trombone.wav";

  @override
  void onInit() {
    super.onInit();
    // Cargar background persistido
    final saved = StorageService.instance.getBackground();
    if (saved != null && saved.isNotEmpty) {
      backGroundImage.value = saved;
    }
    // Cargar scramble level persistido
    scrableLevel.value = StorageService.instance.getScrambleLevel();
  }

  @override
  void onClose() {
    for (final player in _audioPlayers.values) {
      player.dispose();
    }
    _audioPlayers.clear();
    super.onClose();
  }

  Future<void> _playSound(String soundPath, {String label = 'sound', VoidCallback? onSoundComplete}) async {
    try {
      if (!kIsWeb && Platform.isLinux) {
        debugPrint('Audio disabled on Linux');
        return;
      }
      // Pause any currently playing sound (keeps player ready so seek works)
      await _currentAudioPlayer?.pause();

      // Get or create audio player for this sound
      _currentAudioPlayer = _audioPlayers.putIfAbsent(soundPath, AudioPlayer.new);

      if (_currentAudioPlayer == null) return;

      // Load the sound if not already loaded
      if (!_loadedSounds.contains(soundPath)) {
        await _currentAudioPlayer!.setAsset(soundPath);
        _loadedSounds.add(soundPath);
      }

      // Seek to beginning to reset the audio
      await _currentAudioPlayer!.seek(Duration.zero);

      // Play the sound
      await _currentAudioPlayer!.play();
    } catch (e) {
      debugPrint('Error playing $label: $e');
    }
  }

  Future<void> playMenuSound(String soundPath) =>
      _playSound(soundPath, label: 'menu sound');

  Future<void> showCelebration({
    Duration duration = const Duration(seconds: 1),
  }) async {
    try {
      celebrationVisible.value = true;
      await Future.delayed(duration);
    } finally {
      celebrationVisible.value = false;
    }
  }

  // Play game sound effects
  Future<void> playGameSound(String soundPath, {VoidCallback? onSoundComplete}) =>
      _playSound(soundPath, label: 'game sound', onSoundComplete: onSoundComplete);

  // Preload animal sounds
  Future<void> preloadAnimalSounds(List<String> soundPaths) async {
    for (final soundPath in soundPaths) {
      if (!_loadedSounds.contains(soundPath)) {
        try {
          final player = _audioPlayers.putIfAbsent(soundPath, AudioPlayer.new);
          await player.setAsset(soundPath);
          _loadedSounds.add(soundPath);
        } catch (e) {
          debugPrint('Error preloading $soundPath: $e');
        }
      }
    }
  }

  // Get audio player for a specific sound path
  AudioPlayer? getAudioPlayer(String soundPath) {
    return _audioPlayers[soundPath];
  }

  // Play card tap sound
  Future<void> playCardTap(String soundPath) async {
    await playGameSound(soundPath);
  }

  // Play win sound
  Future<void> playWinSound() async {
    await playGameSound(winSound);
  }

  // Play bubble pop sound
  Future<void> playBubblePop() async {
    await playGameSound(bubblePopSound);
  }

  // Play game bonus sound
  Future<void> playGameBonus() async {
    await playGameSound(gameBonusSound);
  }

  // Play game over sound
  Future<void> playGameOver() async {
    await playGameSound(gameOverSound);
  }

  //scrable settings
  var scrableLevel = "medium".obs;

  int getNextTaleIndex(int totalTales) {
    if (_availableTalesIndices.isEmpty) {
      _availableTalesIndices.addAll(
        List.generate(totalTales, (index) => index),
      );
      _availableTalesIndices.shuffle();
    }
    return _availableTalesIndices.removeLast();
  }

  //functions for bonus screen
  //esta funcion guarda en bonusScreen un numero aleatorio entre 0 y 6
  void setBonusScreen() {
    Random rng = Random();
    if (bonusScreen.value <= 4) {
      bonusScreen.value = rng.nextInt(5);
    } else {
      bonusScreen.value = rng.nextInt(10);
    }
  }
  
  // Firebase Stats Tracking Methods
  void setupChildProfile(String childId, String childName, String parentEmail) {
    currentChildId.value = childId;
    currentChildName.value = childName;
    currentParentEmail.value = parentEmail;
    firebaseEnabled.value = true;
    
    // Guardar en storage local
    StorageService.instance.saveChildProfile(childId, childName, parentEmail);
  }
  
  Future<void> trackWordLearned(int count) async {
    if (!firebaseEnabled.value || currentChildId.value.isEmpty) return;
    
    try {
      await FirebaseService().updateStats(
        currentChildId.value,
        wordsLearned: count,
      );
    } catch (e) {
      debugPrint('Error tracking word learned: $e');
    }
  }
  
  Future<void> trackLevelCompleted(String gameType, String newLevel) async {
    if (!firebaseEnabled.value || currentChildId.value.isEmpty) return;
    
    try {
      await FirebaseService().updateStats(
        currentChildId.value,
        levelsCompleted: 1,
        currentLevel: newLevel,
      );
    } catch (e) {
      debugPrint('Error tracking level completed: $e');
    }
  }
  
  Future<void> trackScore(int score) async {
    if (!firebaseEnabled.value || currentChildId.value.isEmpty) return;
    
    try {
      await FirebaseService().updateStats(
        currentChildId.value,
        score: score,
      );
    } catch (e) {
      debugPrint('Error tracking score: $e');
    }
  }
  
  Future<void> trackAchievement(String achievement) async {
    if (!firebaseEnabled.value || currentChildId.value.isEmpty) return;
    
    try {
      // This would need to be implemented in FirebaseService
      // For now, we'll just log it
      debugPrint('Achievement unlocked: $achievement');
    } catch (e) {
      debugPrint('Error tracking achievement: $e');
    }
  }
  
  void loadChildProfile() {
    final profile = StorageService.instance.getChildProfile();
    if (profile != null) {
      currentChildId.value = profile['childId'] ?? '';
      currentChildName.value = profile['childName'] ?? '';
      currentParentEmail.value = profile['parentEmail'] ?? '';
      firebaseEnabled.value = profile['childId'] != null && profile['childId']!.isNotEmpty;
    }
  }
}
