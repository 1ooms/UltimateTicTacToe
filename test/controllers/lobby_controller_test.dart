import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_tic_tac_toe/controllers/lobby_controller.dart';
import 'package:ultimate_tic_tac_toe/models/enum/lobby_state.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late DateTime now;
  late String userId;
  late LobbyController controller;

  Future<DateTime> expiryOf(String lobbyCode) async {
    final doc = await firestore.collection('lobbies').doc(lobbyCode).get();
    return (doc.data()!['expiresAt'] as Timestamp).toDate().toUtc();
  }

  setUp(() {
    firestore = FakeFirebaseFirestore();
    now = DateTime.utc(2026, 12, 23, 12);
    userId = 'host';
    controller = LobbyController(
      instance: firestore,
      currentUserId: () => userId,
      clock: () => now,
    );
  });

  test('a new lobby expires one lifetime after it is created', () async {
    final lobbyCode = await controller.createLobby();

    expect(await expiryOf(lobbyCode), now.add(LobbyController.lobbyLifetime));
  });

  test('joining a lobby moves its expiry forward', () async {
    final lobbyCode = await controller.createLobby();
    now = now.add(const Duration(hours: 2));
    userId = 'guest';

    final joined = await controller.joinLobby(lobbyCode);

    expect(joined, isTrue);
    expect(await expiryOf(lobbyCode), now.add(LobbyController.lobbyLifetime));
  });

  test('changing the game state moves the expiry forward', () async {
    final lobbyCode = await controller.createLobby();
    now = now.add(const Duration(hours: 5));

    await controller.setGameState(lobbyCode, LobbyState.ready.name);

    expect(await expiryOf(lobbyCode), now.add(LobbyController.lobbyLifetime));
  });

  test('a guest leaving moves the expiry forward', () async {
    final lobbyCode = await controller.createLobby();
    userId = 'guest';
    await controller.joinLobby(lobbyCode);
    now = now.add(const Duration(minutes: 30));

    await controller.leaveLobby(lobbyCode);

    expect(await expiryOf(lobbyCode), now.add(LobbyController.lobbyLifetime));
  });
}
