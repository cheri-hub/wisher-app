import 'package:flutter/foundation.dart';
import '../models/wish.dart';
import '../repositories/wish_repository.dart';
import '../services/validation_service.dart';

class WishProvider with ChangeNotifier {
  final WishRepository _repository;
  final ValidationService _validationService;

  List<Wish> _wishes = [];
  bool _isLoading = false;

  List<Wish> get wishes => _wishes;
  bool get isLoading => _isLoading;

  WishProvider({
    required WishRepository repository,
    required ValidationService validationService,
  }) : _repository = repository,
       _validationService = validationService;

  Future<void> loadWishes() async {
    _isLoading = true;
    notifyListeners();

    try {
      _wishes = await _repository.getAllWishes();
    } catch (e) {
      debugPrint('Error loading wishes: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Wish>> getTopWishes(int limit) async {
    return await _repository.getTopWishesByIntensity(limit);
  }

  Future<List<Wish>> getAllWishes() async {
    return await _repository.getAllWishes();
  }

  Future<ValidationResult> addWish(Wish wish) async {
    final validationResult = await _validationService.validateWish(wish);

    if (!validationResult.isValid) {
      return validationResult;
    }

    try {
      await _repository.addWish(wish);
      await loadWishes();
      return ValidationResult(isValid: true);
    } catch (e) {
      debugPrint('Error adding wish: $e');
      return ValidationResult(
        isValid: false,
        message: 'Erro ao adicionar desejo: $e',
      );
    }
  }

  Future<ValidationResult> updateWish(Wish wish) async {
    final validationResult = await _validationService.validateWish(
      wish,
      isEditing: true,
    );

    if (!validationResult.isValid) {
      return validationResult;
    }

    try {
      await _repository.updateWish(wish);
      await loadWishes();
      return ValidationResult(isValid: true);
    } catch (e) {
      debugPrint('Error updating wish: $e');
      return ValidationResult(
        isValid: false,
        message: 'Erro ao atualizar desejo: $e',
      );
    }
  }

  Future<void> deleteWish(String id) async {
    try {
      await _repository.deleteWish(id);
      await loadWishes();
    } catch (e) {
      debugPrint('Error deleting wish: $e');
    }
  }
}
