class RideRequest {
  final int id;  // Changed from String to int for PostgreSQL
  final int userId;  // Changed from String to int for PostgreSQL
  final String phoneNumber;
  final String pickup;
  final String destination;
  final String carType;
  final String? notes;
  final String status;
  final DateTime createdAt;

  RideRequest({
    required this.id,
    required this.userId,
    required this.phoneNumber,
    required this.pickup,
    required this.destination,
    required this.carType,
    this.notes,
    required this.status,
    required this.createdAt,
  });

  factory RideRequest.fromJson(Map<String, dynamic> json) {
    return RideRequest(
      id: json['id'] ?? 0,  // PostgreSQL returns 'id' not '_id'
      userId: json['userId'] ?? 0,  // Handle both camelCase and snake_case
      phoneNumber: json['phoneNumber'] ?? json['phone_number'] ?? '',
      pickup: json['pickup'] ?? '',
      destination: json['destination'] ?? '',
      carType: json['carType'] ?? json['car_type'] ?? '',
      notes: json['notes'],
      status: json['status'] ?? 'pending',
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'])
          : (json['created_at'] != null 
              ? DateTime.parse(json['created_at'])
              : DateTime.now()),
    );
  }
}
