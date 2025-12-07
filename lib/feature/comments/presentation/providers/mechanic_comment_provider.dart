import 'package:flutter/material.dart';

import '../../domain/usecases/get_mechanic_stats_usecase.dart';
import '../../domain/usecases/get_rehire_probability_usecase.dart';
import '../../domain/usecases/get_mechanic_evolution_usecase.dart';

import '../../domain/repositories/mechanic_comment_repository.dart';

import '../../data/datasources/mechanic_comment_remote_ds.dart';
import '../../data/repositories/mechanic_comment_repository_impl.dart';

class MechanicCommentProvider extends ChangeNotifier {
  final MechanicCommentRepository repo = MechanicCommentRepositoryImpl(
    MechanicCommentRemoteDS(),
  );

  // ==============================
  // ✅ USE CASES
  // ==============================
  late final GetMechanicStatsUseCase statsUseCase = GetMechanicStatsUseCase(
    repo,
  );

  late final GetRehireProbabilityUseCase probabilityUseCase =
      GetRehireProbabilityUseCase(repo);

  late final GetMechanicEvolutionUseCase evolutionUseCase =
      GetMechanicEvolutionUseCase(repo);

  // ==============================
  // ✅ ESTADOS
  // ==============================
  Map<String, dynamic>? stats;
  List<dynamic> comments = [];
  List<dynamic> evolution = [];

  bool loading = false;

  // ==============================
  // 📊 Cargar estadísticas
  // ==============================
  Future<void> loadStats(String mechanicUuid) async {
    try {
      loading = true;
      notifyListeners();

      stats = await statsUseCase.call(mechanicUuid);
    } catch (e) {
      debugPrint("ERROR loadStats: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // ==============================
  // 💬 Cargar comentarios con toxicidad
  // ==============================
  Future<void> loadComments(String mechanicUuid) async {
    try {
      loading = true;
      notifyListeners();

      comments = await repo.getMechanicComments(mechanicUuid);
    } catch (e) {
      debugPrint("ERROR loadComments: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // ==============================
  // 📈 Cargar evolución (Clustering)
  // ==============================
  Future<void> loadEvolution(String mechanicUuid) async {
    try {
      loading = true;
      notifyListeners();

      evolution = await evolutionUseCase.call(mechanicUuid);
    } catch (e) {
      debugPrint("ERROR loadEvolution: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // ==============================
  // ⭐ Probabilidad de recontratación
  // ==============================
  Future<Map<String, dynamic>> getRehireProbability(String mechanicUuid) async {
    try {
      return await probabilityUseCase.call(mechanicUuid);
    } catch (e) {
      debugPrint("ERROR getRehireProbability: $e");
      rethrow;
    }
  }
}
