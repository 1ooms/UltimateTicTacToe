import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_tic_tac_toe/controllers/audio_controller.dart';
import 'package:ultimate_tic_tac_toe/controllers/online_game_controller.dart';
import 'package:ultimate_tic_tac_toe/services/startup.dart';

void main() {
  group('runStartupStep', () {
    test('reports success when the step completes', () async {
      var ran = false;

      final succeeded = await runStartupStep('test', () async => ran = true);

      expect(succeeded, isTrue);
      expect(ran, isTrue);
    });

    test('reports failure instead of throwing when the step fails', () async {
      final succeeded = await runStartupStep(
        'test',
        () async => throw StateError('no audio device'),
      );

      expect(succeeded, isFalse);
    });

    test('gives up on a step that never finishes', () async {
      final succeeded = await runStartupStep(
        'test',
        () => Completer<void>().future,
        timeout: const Duration(milliseconds: 10),
      );

      expect(succeeded, isFalse);
    });
  });

  group('when a startup service failed', () {
    test('the sound setting has a default value', () {
      expect(AudioController().soundSetting, isTrue);
    });

    test('playing a sound does nothing instead of throwing', () {
      expect(
        () => AudioController().playSound('assets/sounds/tap.wav'),
        returnsNormally,
      );
    });

    test('online play reports that it cannot connect', () async {
      final controller = OnlineGameController();

      expect(await controller.initialize(), isFalse);
    });
  });
}
