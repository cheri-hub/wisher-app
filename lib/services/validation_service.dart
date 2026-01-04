import '../repositories/wish_repository.dart';
import '../repositories/settings_repository.dart';
import '../models/wish.dart';

class ValidationService {
  final WishRepository wishRepository;
  final SettingsRepository settingsRepository;

  ValidationService({
    required this.wishRepository,
    required this.settingsRepository,
  });

  Future<ValidationResult> canAddHighIntensityWish({
    String? excludeWishId,
  }) async {
    final settings = await settingsRepository.getSettings();
    final allWishes = await wishRepository.getAllWishes();

    // Count wishes with intensity >= 8, excluding the current one if editing
    final highIntensityCount = allWishes
        .where((wish) => wish.intensity >= 8 && wish.id != excludeWishId)
        .length;

    final canAdd = highIntensityCount < settings.maxHighIntensityWishes;

    return ValidationResult(
      isValid: canAdd,
      message: canAdd
          ? null
          : 'Limite de desejos de alta intensidade atingido (${settings.maxHighIntensityWishes}). '
                'Atualmente você tem $highIntensityCount desejo(s) com intensidade ≥ 8.',
    );
  }

  Future<ValidationResult> validateWish(
    Wish wish, {
    bool isEditing = false,
  }) async {
    // Validate title
    if (wish.title.trim().isEmpty) {
      return ValidationResult(
        isValid: false,
        message: 'O título é obrigatório.',
      );
    }

    // Validate intensity range
    if (wish.intensity < 1 || wish.intensity > 10) {
      return ValidationResult(
        isValid: false,
        message: 'A intensidade deve estar entre 1 e 10.',
      );
    }

    // Validate high intensity limit if wish has intensity >= 8
    if (wish.intensity >= 8) {
      final highIntensityValidation = await canAddHighIntensityWish(
        excludeWishId: isEditing ? wish.id : null,
      );

      if (!highIntensityValidation.isValid) {
        return highIntensityValidation;
      }
    }

    return ValidationResult(isValid: true);
  }
}

class ValidationResult {
  final bool isValid;
  final String? message;

  ValidationResult({required this.isValid, this.message});
}
