
class UserProfile {
  final String name;
  final int age;
  final double weight; // kg
  final double height; // inches
  final String gender; // Male, Female, Other

  UserProfile({
    required this.name,
    required this.age,
    required this.weight,
    required this.height,
    required this.gender,
  });

  /// Harris-Benedict BMR formula
  double get bmr {
    // Convert height to cm
    final heightCm = height * 2.54;
    if (gender.toLowerCase() == 'female') {
      return 655.1 + (9.563 * weight) + (1.850 * heightCm) - (4.676 * age);
    } else {
      return 66.47 + (13.75 * weight) + (5.003 * heightCm) - (6.755 * age);
    }
  }

  /// Recommended daily calorie burn (moderately active)
  int get recommendedCalories => (bmr * 1.55).round();

  /// Stride length in meters based on height
  double get strideLength {
    // Average: height (m) × 0.414 for female, × 0.415 for male
    final heightM = (height * 2.54) / 100;
    return gender.toLowerCase() == 'female'
        ? heightM * 0.413
        : heightM * 0.415;
  }

  /// Convert steps to distance in km
  double stepsToKm(double steps) {
    return (steps * strideLength) / 1000;
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'age': age,
      'weight': weight,
      'height': height,
      'gender': gender,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'] ?? '',
      age: map['age']?.toInt() ?? 0,
      weight: map['weight']?.toDouble() ?? 0.0,
      height: map['height']?.toDouble() ?? 0.0,
      gender: map['gender'] ?? 'Other',
    );
  }
}
