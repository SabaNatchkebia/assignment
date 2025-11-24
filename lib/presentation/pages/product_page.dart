import 'package:assignment/business_logic/cubit/product_cubit.dart';
import 'package:assignment/business_logic/cubit/product_state.dart';
import 'package:assignment/data/repositories/product_repository.dart';
import 'package:assignment/presentation/widgets/product_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductPage extends StatelessWidget {
  const ProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductCubit(ProductRepository())..fetchProducts(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            "Products",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Color.fromARGB(255, 10, 30, 74),
            ),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
            child: BlocBuilder<ProductCubit, ProductState>(
              builder: (context, state) {
                if (state is ProductLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is ProductError) {
                  return Center(child: Text(state.message));
                }

                if (state is! ProductLoaded) {
                  return const SizedBox.shrink();
                }

                return ListView.builder(
                  itemCount: state.products.length,
                  itemBuilder: (_, index) {
                    final product = state.products[index];
                    final isExpanded = product.id == state.expandedProductId;
                    final hasUpdate = state.updatedProductIds.contains(
                      product.id,
                    );

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: ProductTile(
                        key: ValueKey(product.id),
                        product: product,
                        isExpanded: isExpanded,
                        hasUpdate: hasUpdate,
                        onTap: () {
                          context.read<ProductCubit>().toggleProductExpansion(
                            product.id,
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
