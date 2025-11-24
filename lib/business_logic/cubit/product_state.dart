import 'package:assignment/data/models/product_model.dart';

abstract class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<ProductModel> products;
  final String? expandedProductId;
  final Set<String> updatedProductIds;

  ProductLoaded({
    required this.products,
    this.expandedProductId,
    this.updatedProductIds = const {},
  });

  ProductLoaded copyWith({
    List<ProductModel>? products,
    String? expandedProductId,
    Set<String>? updatedProductIds,
  }) {
    return ProductLoaded(
      products: products ?? this.products,
      expandedProductId: expandedProductId,
      updatedProductIds: updatedProductIds ?? this.updatedProductIds,
    );
  }
}

class ProductError extends ProductState {
  final String message;
  ProductError(this.message);
}
