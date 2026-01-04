class AppSettings {
  final int maxWishesOnHome;
  final int maxHighIntensityWishes;
  final bool isDarkMode;

  AppSettings({
    this.maxWishesOnHome = 3,
    this.maxHighIntensityWishes = 3,
    this.isDarkMode = false,
  }) : assert(
         maxWishesOnHome >= 1 && maxWishesOnHome <= 10,
         'maxWishesOnHome must be between 1 and 10',
       ),
       assert(
         maxHighIntensityWishes >= 0,
         'maxHighIntensityWishes must be >= 0',
       );

  Map<String, dynamic> toMap() {
    return {
      'maxWishesOnHome': maxWishesOnHome,
      'maxHighIntensityWishes': maxHighIntensityWishes,
      'isDarkMode': isDarkMode,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      maxWishesOnHome: map['maxWishesOnHome'] as int? ?? 3,
      maxHighIntensityWishes: map['maxHighIntensityWishes'] as int? ?? 3,
      isDarkMode: map['isDarkMode'] as bool? ?? false,
    );
  }

  AppSettings copyWith({
    int? maxWishesOnHome,
    int? maxHighIntensityWishes,
    bool? isDarkMode,
  }) {
    return AppSettings(
      maxWishesOnHome: maxWishesOnHome ?? this.maxWishesOnHome,
      maxHighIntensityWishes:
          maxHighIntensityWishes ?? this.maxHighIntensityWishes,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
}
