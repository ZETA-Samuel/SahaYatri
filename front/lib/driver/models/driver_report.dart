class DriverReport {
  final String id;
  final String title;
  final String type;
  final String passenger;
  final String busNumber;
  final String route;
  final String message;
  final String time;

  String status;
  String reply;

  DriverReport({
    required this.id,
    required this.title,
    required this.type,
    required this.passenger,
    required this.busNumber,
    required this.route,
    required this.message,
    required this.time,
    this.status = 'New',
    this.reply = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'passenger': passenger,
      'busNumber': busNumber,
      'route': route,
      'message': message,
      'time': time,
      'status': status,
      'reply': reply,
    };
  }

  factory DriverReport.fromJson(
    Map<String, dynamic> json,
  ) {
    return DriverReport(
      id: json['id'] as String,
      title: json['title'] as String,
      type: json['type'] as String,
      passenger: json['passenger'] as String,
      busNumber: json['busNumber'] as String,
      route: json['route'] as String,
      message: json['message'] as String,
      time: json['time'] as String,
      status: json['status'] as String? ?? 'New',
      reply: json['reply'] as String? ?? '',
    );
  }
}