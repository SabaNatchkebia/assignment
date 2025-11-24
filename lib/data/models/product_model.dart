class ProductModel {
  final String id;
  final String name;
  final Map<String, dynamic>? data;

  ProductModel({required this.id, required this.name, this.data});

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unknown Product',
      data: json['data'] != null
          ? Map<String, dynamic>.from(json['data'])
          : null,
    );
  }

  ProductModel copyWith({
    String? id,
    String? name,
    Map<String, dynamic>? data,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      data: data ?? this.data,
    );
  }
}
