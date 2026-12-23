import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/enum/lobby_state.dart';
import '../models/game_setup.dart';
import '../models/game_data.dart';
import '../models/lobby_data.dart';

/// Creates, joins and updates online game lobbies in Firestore.
class LobbyController {
  LobbyController({
    required this.instance,
    String? Function()? currentUserId,
    DateTime Function()? clock,
  }) : _currentUserId =
           currentUserId ?? (() => FirebaseAuth.instance.currentUser?.uid),
       _clock = clock ?? DateTime.now;

  /// How long a lobby is kept after its last change.
  /// Each move refreshes the expiry, so this only removes abandoned lobbies.
  static const Duration lobbyLifetime = Duration(days: 1);

  final FirebaseFirestore instance;
  final String lobbies = 'lobbies';
  final String? Function() _currentUserId;
  final DateTime Function() _clock;

  Map<String, dynamic> _withExpiry(Map<String, dynamic> data) => {
    ...data,
    'expiresAt': Timestamp.fromDate(_clock().add(lobbyLifetime)),
  };

  void dispose() {}

  Future<String> createLobby() async {
    final lobbyCode = generatePassCode();
    final lobbyRef = instance.collection(lobbies).doc(lobbyCode);

    await lobbyRef.set(
      _withExpiry(
        LobbyData(
          state: LobbyState.waiting.name,
          hostId: _currentUserId(),
        ).toJson(),
      ),
    );

    return lobbyCode;
  }

  Future<bool> joinLobby(String lobbyCode) async {
    final lobbyRef = instance.collection(lobbies).doc(lobbyCode);

    final doc = await lobbyRef.get();

    if (!doc.exists) {
      return false;
    }

    final result = await instance.runTransaction<bool>((transaction) async {
      final snapShot = await transaction.get(lobbyRef);

      if (!snapShot.exists) return false;

      final lobbyData = LobbyData.fromJson(
        snapShot.data() as Map<String, dynamic>,
      );

      if (lobbyData.guestId != null ||
          lobbyData.state != LobbyState.waiting.name) {
        return false;
      }

      transaction.update(
        lobbyRef,
        _withExpiry(
          LobbyData(
            guestId: _currentUserId(),
            state: LobbyState.ready.name,
          ).toJson(),
        ),
      );

      return true;
    });

    return result;
  }

  Future<void> deleteLobby(String lobbyCode) async {
    await instance.collection(lobbies).doc(lobbyCode).delete();
  }

  Future<void> leaveLobby(String lobbyCode) async {
    final lobbyRef = instance.collection(lobbies).doc(lobbyCode);
    await lobbyRef.update(
      _withExpiry({
        'guestId': FieldValue.delete(),
        'state': LobbyState.waiting.name,
      }),
    );
  }

  String generatePassCode() {
    var random = Random();
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890';

    return String.fromCharCodes(
      Iterable.generate(
        4,
        (_) => chars.codeUnitAt(random.nextInt(chars.length)),
      ),
    );
  }

  Stream<DocumentSnapshot> getLobbyStream(String lobbyCode) {
    return FirebaseFirestore.instance
        .collection(lobbies)
        .doc(lobbyCode)
        .snapshots();
  }

  Future<void> setGameState(String lobbyCode, String state) async {
    await instance
        .collection(lobbies)
        .doc(lobbyCode)
        .update(_withExpiry(LobbyData(state: state).toJson()));
  }

  Future<void> startGame(String lobbyCode, GameSetup setup) async {
    await instance
        .collection(lobbies)
        .doc(lobbyCode)
        .update(
          _withExpiry({
            'state': LobbyState.playing.name,
            'gameSetup': setup.toJson(),
            'gameData': FieldValue.delete(),
          }),
        );
  }

  Future<void> updateGameData(String lobbyCode, GameData gameData) async {
    await instance
        .collection(lobbies)
        .doc(lobbyCode)
        .update(_withExpiry(LobbyData(gameData: gameData).toJson()));
  }

  Future<GameSetup?> getGameSetup(String lobbyCode) async {
    final doc = await instance.collection(lobbies).doc(lobbyCode).get();
    final data = LobbyData.fromJson(doc.data() as Map<String, dynamic>);
    if (data.gameSetup != null) {
      return data.gameSetup;
    }
    return null;
  }
}
