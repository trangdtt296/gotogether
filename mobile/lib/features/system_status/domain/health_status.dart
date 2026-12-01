/// Kết quả health của backend.
class HealthStatus {
  const HealthStatus({required this.status, required this.env, required this.version});

  factory HealthStatus.fromJson(Map<String, dynamic> json) => HealthStatus(
        status: json['status'] as String? ?? 'UNKNOWN',
        env: json['env'] as String? ?? '',
        version: json['version'] as String? ?? '',
      );

  final String status;
  final String env;
  final String version;

  bool get isUp => status == 'UP';
}
