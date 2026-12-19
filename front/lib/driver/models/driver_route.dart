class DriverRoute {
  final String id;
  final String number;
  final String name;
  final String direction;
  final List<String> stops;
  final bool published;

  const DriverRoute({
    required this.id,
    required this.number,
    required this.name,
    required this.direction,
    required this.stops,
    required this.published,
  });

  DriverRoute copyWith({
    String? number,
    String? name,
    String? direction,
    List<String>? stops,
    bool? published,
  }) {
    return DriverRoute(
      id: id,
      number: number ?? this.number,
      name: name ?? this.name,
      direction: direction ?? this.direction,
      stops: stops ?? this.stops,
      published: published ?? this.published,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'number': number,
      'name': name,
      'direction': direction,
      'stops': stops,
      'published': published,
    };
  }

  factory DriverRoute.fromJson(
    Map<String, dynamic> json,
  ) {
    return DriverRoute(
      id: json['id'] as String,
      number: json['number'] as String,
      name: json['name'] as String,
      direction: json['direction'] as String,

      stops: List<String>.from(
        json['stops'] as List,
      ),

      published: json['published'] as bool,
    );
  }
}