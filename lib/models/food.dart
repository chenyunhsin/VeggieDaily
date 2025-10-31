class Food {
  final String name;
  final List<String> season;
  final String type;
  final String message;
  final String benefits;

  Food({
    required this.name,
    required this.season,
    required this.type,
    required this.message,
    required this.benefits,
  });

  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      name: json['name'],
      season: List<String>.from(json['season']),
      type: json['type'],
      message: json['message'],
      benefits: json['benefits'],
    );
  }
}