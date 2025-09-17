class SensorData {
  final String id;
  final double temperature;
  final double humidity;
  final String relay;
  final String? deviceId;
  final String? location;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? version;

  SensorData({
    required this.id,
    required this.temperature,
    required this.humidity,
    required this.relay,
    this.deviceId,
    this.location,
    this.createdAt,
    this.updatedAt,
    this.version,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      id: json['_id'] as String,
      temperature: (json['temperature'] as num).toDouble(),
      humidity: (json['humidity'] as num).toDouble(),
      relay: json['relay'] as String,
      deviceId: json['device_id'] as String?,
      location: json['location'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      version: json['__v'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'temperature': temperature,
      'humidity': humidity,
      'relay': relay,
      'device_id': deviceId,
      'location': location,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': version,
    };
  }

  bool get isAirConditioningOn => relay.toUpperCase() == 'ON';

  String get airConditioningStatus => isAirConditioningOn
      ? 'Air conditioning is working'
      : 'Air conditioning not working';
}
