import 'dart:async';
import 'dart:math';
import 'package:assignment/data/models/product_model.dart';
import 'package:assignment/data/repositories/product_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final ProductRepository productRepository;
  Timer? _simulationTimer;

  ProductCubit(this.productRepository) : super(ProductInitial());

  void fetchProducts() async {
    emit(ProductLoading());
    try {
      final products = await productRepository.getProducts();
      emit(ProductLoaded(products: products));
      _startSimulation();
    } catch (e) {
      emit(ProductError("Error: $e"));
    }
  }

  void toggleProductExpansion(String productId) {
    if (state is ProductLoaded) {
      final currentState = state as ProductLoaded;

      final isCurrentlyExpanded = currentState.expandedProductId == productId;
      final newExpandedId = isCurrentlyExpanded ? null : productId;

      // Clear the "red dot" if we are expanding this item
      final newUpdatedIds = Set<String>.from(currentState.updatedProductIds);
      if (newExpandedId != null) {
        newUpdatedIds.remove(newExpandedId);
      }

      emit(
        currentState.copyWith(
          expandedProductId: newExpandedId,
          updatedProductIds: newUpdatedIds,
        ),
      );
    }
  }

  void _startSimulation() {
    _simulationTimer?.cancel();

    // FIX 1: Update exactly every 40 seconds
    _simulationTimer = Timer.periodic(const Duration(seconds: 40), (_) {
      if (state is ProductLoaded) {
        _simulateSimpleUpdate();
      }
    });
  }

  void _simulateSimpleUpdate() {
    final currentState = state as ProductLoaded;
    if (currentState.products.isEmpty) return;

    // Filter valid products to simulate
    final validProducts = currentState.products.where((p) {
      if (p.data == null) return false;
      final keys = p.data!.keys.map((k) => k.toLowerCase()).toList();
      return keys.any(
        (k) =>
            k.contains('color') ||
            k.contains('colour') ||
            k.contains('year') ||
            k.contains('price'),
      );
    }).toList();

    if (validProducts.isEmpty) return;

    final random = Random();
    final productToUpdate = validProducts[random.nextInt(validProducts.length)];

    // Clone data map
    final newData = Map<String, dynamic>.from(productToUpdate.data!);

    // Find keys to update
    final validKeys = newData.keys.where((k) {
      final lowerK = k.toLowerCase();
      return lowerK.contains('color') ||
          lowerK.contains('colour') ||
          lowerK.contains('year') ||
          lowerK.contains('price');
    }).toList();

    if (validKeys.isEmpty) return;

    final keyToUpdate = validKeys[random.nextInt(validKeys.length)];
    final currentValue = newData[keyToUpdate];

    // Apply Random Changes
    if (keyToUpdate.toLowerCase().contains('year')) {
      int year = int.tryParse(currentValue.toString()) ?? 2022;
      newData[keyToUpdate] = year + (random.nextBool() ? 1 : -1);
    } else if (keyToUpdate.toLowerCase().contains('price')) {
      double price = double.tryParse(currentValue.toString()) ?? 100.0;
      newData[keyToUpdate] = double.parse(
        (price + (random.nextBool() ? 5 : -5)).toStringAsFixed(2),
      );
    } else {
      const colors = [
        'Black',
        'White',
        'Silver',
        'Gold',
        'Purple',
        'Red',
        'Blue',
        'Green',
      ];
      newData[keyToUpdate] = colors[random.nextInt(colors.length)];
    }

    // Save
    final index = currentState.products.indexWhere(
      (p) => p.id == productToUpdate.id,
    );
    final updatedList = List<ProductModel>.from(currentState.products);

    final updatedProduct = productToUpdate.copyWith(data: newData);
    updatedList[index] = updatedProduct;

    // Update Badges
    final updatedIds = Set<String>.from(currentState.updatedProductIds);
    if (currentState.expandedProductId != updatedProduct.id) {
      updatedIds.add(updatedProduct.id);
    }

    emit(
      currentState.copyWith(
        products: updatedList,
        updatedProductIds: updatedIds,
        // FIX 2: PRESERVE the currently expanded ID so tiles don't close
        expandedProductId: currentState.expandedProductId,
      ),
    );
  }

  @override
  Future<void> close() {
    _simulationTimer?.cancel();
    return super.close();
  }
}
