class ServiceModel {
  final String id;
  final String title;
  final String category;
  final String description;
  final String price;
  final List<String> images;
  final String location;
  final String workerId;
  final String workerName;
  final DateTime createdAt;
  final DateTime updatedAt;

  ServiceModel({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.price,
    required this.images,
    required this.location,
    required this.workerId,
    required this.workerName,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category_chip.dart': category,
    'description': description,
    'price': price,
    'images': images,
    'location': location,
    'workerId': workerId,
    'workerName': workerName,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory ServiceModel.fromJson(Map<String, dynamic> json) => ServiceModel(
    id: json['id'],
    title: json['title'],
    category: json['category_chip.dart'],
    description: json['description'],
    price: json['price'],
    images: List<String>.from(json['images']),
    location: json['location'],
    workerId: json['workerId'],
    workerName: json['workerName'],
    createdAt: DateTime.parse(json['createdAt']),
    updatedAt: DateTime.parse(json['updatedAt']),
  );

  ServiceModel copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    String? price,
    List<String>? images,
    String? location,
    String? workerId,
    String? workerName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ServiceModel(
    id: id ?? this.id,
    title: title ?? this.title,
    category: category ?? this.category,
    description: description ?? this.description,
    price: price ?? this.price,
    images: images ?? this.images,
    location: location ?? this.location,
    workerId: workerId ?? this.workerId,
    workerName: workerName ?? this.workerName,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
