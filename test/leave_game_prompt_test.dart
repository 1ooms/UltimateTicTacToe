import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimate_tic_tac_toe/controllers/ad_controller.dart';
import 'package:ultimate_tic_tac_toe/controllers/audio_controller.dart';
import 'package:ultimate_tic_tac_toe/models/enum/game_mode.dart';
import 'package:ultimate_tic_tac_toe/models/enum/player.dart';
import 'package:ultimate_tic_tac_toe/models/enum/player_shape.dart';
import 'package:ultimate_tic_tac_toe/models/game_data.dart';
import 'package:ultimate_tic_tac_toe/models/game_setup.dart';
import 'package:ultimate_tic_tac_toe/models/move.dart';
import 'package:ultimate_tic_tac_toe/models/player_config.dart';
import 'package:ultimate_tic_tac_toe/models/saved_game.dart';
import 'package:ultimate_tic_tac_toe/screens/game_screen/end_dialogs/leave_game_dialog.dart';
import 'package:ultimate_tic_tac_toe/screens/game_screen/game_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AdController().adSettingNotifier.value = false;
    AudioController().soundSetting = false;
  });

  SavedGame createSavedLocalGame({required bool gameFinished}) {
    final subBoards = List.generate(9, (_) => List<Player?>.filled(9, null));
    subBoards[0][4] = Player.one;

    return SavedGame(
      gameMode: GameMode.local,
      gameSetup: GameSetup(
        player1: PlayerConfig(shape: PlayerShape.cross, color: Colors.red),
        player2: PlayerConfig(shape: PlayerShape.circle, color: Colors.blue),
        player1Starts: true,
      ),
      gameData: GameData(
        currentPlayer: Player.two,
        activeSubBoardIndex: 4,
        subBoardWinners: List<Player?>.filled(9, null),
        subBoards: subBoards,
        moveHistory: [Move(0, 4, Player.one, null)],
        gameFinished: gameFinished,
      ),
      savedAt: DateTime.now(),
    );
  }

  /// Opens a [GameScreen] for [savedGame] on top of a plain home route.
  Future<void> openGameScreen(WidgetTester tester, SavedGame savedGame) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => GameScreen(
                  gameMode: savedGame.gameMode,
                  initialSavedGame: savedGame,
                ),
              ),
            ),
            child: const Text('Open game'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open game'));
    await tester.pumpAndSettle();
  }

  testWidgets('leaving an unfinished game asks for confirmation', (
    tester,
  ) async {
    await openGameScreen(tester, createSavedLocalGame(gameFinished: false));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(LeaveGameDialog), findsOneWidget);
    expect(find.byType(GameScreen), findsOneWidget);
  });

  testWidgets('leaving a finished game does not ask for confirmation', (
    tester,
  ) async {
    await openGameScreen(tester, createSavedLocalGame(gameFinished: true));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(LeaveGameDialog), findsNothing);
    expect(find.byType(GameScreen), findsNothing);
  });
}
