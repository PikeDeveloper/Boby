import 'package:boby/controllers/app_controller.dart';

import 'package:boby/ui/screens/bonus_sreen/complete_sentence/complete_sentence.dart';
import 'package:boby/ui/screens/bonus_sreen/float_words/bonus_screen.dart';
import 'package:boby/ui/screens/bonus_sreen/match_it/match_it.dart';
import 'package:boby/ui/screens/bonus_sreen/to_be_bonus_screen/to_be_bonus_screen.dart';
import 'package:boby/ui/screens/bonus_sreen/true_or_false_bonus/true_or_false.dart';
import 'package:boby/ui/screens/color_match/color_match_screen.dart';
import 'package:boby/ui/screens/discover/discover_screen.dart';
import 'package:boby/ui/screens/drag_and_drop_screen/drag_and_drop_screen.dart';
import 'package:boby/ui/screens/letter_match/letter_match_screen.dart';
import 'package:boby/ui/screens/puzzle_piece/puzzle_piece_screen.dart';
import 'package:boby/ui/screens/letters_soup/letters_soup.dart';
import 'package:boby/ui/screens/main_screen/widgets/background.dart';
import 'package:boby/ui/screens/drag_and_drop_screen/widgets/name_screen.dart';
import 'package:boby/ui/screens/memory_screen/memory_screen.dart';
import 'package:boby/ui/screens/number_match/number_match_screen.dart';
import 'package:boby/ui/screens/scramble_word/scramble_screen.dart';
import 'package:boby/ui/screens/shadow/shadow_screen.dart';
import 'package:boby/ui/screens/tales_scrren/tales.dart';
import 'package:boby/ui/screens/word_guess/word_guess_screen.dart';
import 'package:boby/ui/shared/explanation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../shared/main_menu.dart';

import '../setting_screen/setting_sacreen.dart';

class MainScreen extends StatefulWidget {
  static const String route = '/main_screen';

  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final AppController appController;
  bool _allowBackgroundGame = false;
  Worker? _menuOpenWorker;

  @override
  void initState() {
    super.initState();
    appController = Get.isRegistered<AppController>()
        ? Get.find<AppController>()
        : Get.put<AppController>(AppController());

    if (!appController.menuOpen.value) {
      _allowBackgroundGame = true;
    } else {
      _menuOpenWorker = ever<bool>(appController.menuOpen, (isOpen) {
        if (!isOpen && mounted && !_allowBackgroundGame) {
          setState(() {
            _allowBackgroundGame = true;
          });
        }
      });
    }
  }

  void _onMenuEntranceComplete() {
    if (!mounted || _allowBackgroundGame) return;
    // Wait one post-frame tick so the final menu animation frame paints before mounting the game
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_allowBackgroundGame) {
        setState(() {
          _allowBackgroundGame = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _menuOpenWorker?.dispose();
    super.dispose();
  }

  Widget _buildScreen(int index) {
    switch (index) {
      case 0:
        return ListCardSounds();
      case 1:
        return MemoryScreen();
      case 2:
        return LettersSoup();
      case 3:
        return TalesScreen();
      case 4:
        return const WordGuessScreen();
      case 5:
        return ScrambleScreen();
      case 6:
        return SettingScreen();
      case 7:
        return NameScreen();
      case 8:
        return const ColorMatchScreen();
      case 9:
        return const NumberMatchScreen();
      case 10:
        return const LetterMatchScreen();
      case 11:
        return const ShadowScreen();
      case 12:
        return const DiscoverScreen();
      case 13:
        return const PuzzlePieceScreen();
      default:
        return const WordGuessScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final appBarIconCache = (48 * dpr).round().clamp(48, 160);
    final logoCacheWidth = (80 * dpr).round().clamp(80, 240);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            appController.menuOpen.value = false;
            appController.currentPage.value = 6;
          },
          icon: Image.asset(
            "assets/settings_icon.png",
            cacheWidth: appBarIconCache,
            cacheHeight: appBarIconCache,
            gaplessPlayback: true,
          ),
        ),
        actions: [
          Obx(
            () => getBonusButton(
              appController.bonusScreen.value,
              appController.currentPage.value,
            ),
          ),
          Obx(() => getExplanationButton(appController.currentPage.value)),
          IconButton(
            onPressed: () {
              appController.menuOpen.value = !appController.menuOpen.value;
            },
            icon: Image.asset(
              "assets/icon_burger.png",
              cacheWidth: appBarIconCache,
              cacheHeight: appBarIconCache,
              gaplessPlayback: true,
            ),
          ),
        ],
        title: Image.asset(
          "assets/boby_app_logo.png",
          width: 80,
          cacheWidth: logoCacheWidth,
          gaplessPlayback: true,
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(222, 113, 178, 235),
      ),
      body: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Background(),
            Obx(() {
              final menuIsOpen = appController.menuOpen.value;
              final currentPage = appController.currentPage.value;
              if (menuIsOpen && !_allowBackgroundGame) {
                return const SizedBox.shrink();
              }
              return _buildScreen(currentPage);
            }),
            Obx(
              () => appController.menuOpen.value
                  ? MainMenu(onEntranceComplete: _onMenuEntranceComplete)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget getExplanationButton(int screen) {
    switch (screen) {
      case 0:
        return Explanation(
          text: "Drag names onto cards.",
          audioPath: "assets/explanation/drag_name.mp3",
        );
      case 1:
        return Explanation(
          text: "Flip the cards to find the pairs.",
          audioPath: "assets/explanation/flip_the_cards.mp3",
        );
      case 2:
        return Explanation(
          text: "Find the hidden words in the grid.",
          audioPath: "assets/explanation/find_the_hidden_words.mp3",
        );
      case 3:
        return Explanation(
          text: "Read the story, then answer the question.",
          audioPath: "assets/explanation/read_the_story.mp3",
        );
      case 4:
        return Explanation(
          text: "Guess the word by choosing letters.",
          audioPath: "assets/explanation/guess_the_words.mp3",
        );
      case 5:
        return Explanation(
          text: "Arrange the words to make a sentence.",
          audioPath: "assets/explanation/arrange_the_words.mp3",
        );
      case 8:
        return Explanation(
          text:
              "Drag each colored circle onto the matching colored box.",
        );
      case 9:
        return Explanation(
          text: "Drag the group of animals onto the matching number.",
        );
      case 10:
        return Explanation(
          text: "Drag each letter onto the matching animal.",
        );
      case 11:
        return Explanation(
          text: "Drag the colored image onto its matching shadow.",
        );
      case 12:
        return Explanation(
          text: "Wipe the mist with your finger to discover the animal, then tap its name!",
        );
      case 13:
        return Explanation(
          text: "Drag a piece to its place in the puzzle.",
        );

      default:
        return SizedBox();
    }
  }

  Widget getBonusButton(int bonusScreen, int currentPage) {
    final appController = Get.find<AppController>();
    if (currentPage == 1 || currentPage == 2 || currentPage == 4) {
      debugPrint("Bonus button hidden");
      return SizedBox();
    }
    switch (bonusScreen) {
      case 0:
        return IconButton(
          onPressed: () {
            appController.isTrainingMode.value = false;
            Get.toNamed(CompleteSentence.route);
          },
          icon: Image.asset("assets/bonus_purple.png"),
        );
      case 1:
        return IconButton(
          onPressed: () {
            appController.isTrainingMode.value = false;
            Get.toNamed(BonusScreenFloatWords.route);
          },
          icon: Image.asset("assets/bonus_blue.png"),
        );
      case 2:
        return IconButton(
          onPressed: () {
            appController.isTrainingMode.value = false;
            Get.toNamed(MatchItScreen.route);
          },
          icon: Image.asset("assets/bonus_yellow.png"),
        );
      case 3:
        return IconButton(
          onPressed: () {
            appController.isTrainingMode.value = false;
            Get.toNamed(ToBeBonusScreen.routeName);
          },
          icon: Image.asset("assets/bonus_green.png"),
        );
      case 4:
        return IconButton(
          onPressed: () {
            appController.isTrainingMode.value = false;
            Get.toNamed(TrueOrFalseBonusScreen.routeName);
          },
          icon: Image.asset("assets/bonus_true_or_false.png"),
        );

      default:
        return SizedBox();
    }
  }
}
