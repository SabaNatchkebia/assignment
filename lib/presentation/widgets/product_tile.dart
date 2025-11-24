import 'package:assignment/data/models/product_model.dart';
import 'package:flutter/material.dart';

class ProductTile extends StatefulWidget {
  final ProductModel product;
  final bool isExpanded;
  final bool hasUpdate;
  final VoidCallback onTap;

  const ProductTile({
    super.key,
    required this.product,
    required this.isExpanded,
    required this.hasUpdate,
    required this.onTap,
  });

  @override
  State<ProductTile> createState() => _ProductTileState();
}

class _ProductTileState extends State<ProductTile> {
  final GlobalKey _tileKey = GlobalKey();

  @override
  void didUpdateWidget(ProductTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded && !oldWidget.isExpanded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 100), () {
          if (_tileKey.currentContext != null) {
            Scrollable.ensureVisible(
              _tileKey.currentContext!,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              alignment: 0.5,
            );
          }
        });
      });
    }
  }

  String _getDisplayTitle() {
    if (widget.product.name.contains(',')) {
      return widget.product.name.split(',').first.trim();
    }
    return widget.product.name;
  }

  Map<String, dynamic> _getDisplayData() {
    final Map<String, dynamic> finalData = widget.product.data != null
        ? Map.from(widget.product.data!)
        : {};

    if (widget.product.name.contains(',')) {
      final parts = widget.product.name.split(',');
      for (int i = 1; i < parts.length; i++) {
        final part = parts[i].trim();

        if (part.toUpperCase().contains('GB') ||
            part.toUpperCase().contains('TB')) {
          if (!_hasKey(finalData, 'capacity') &&
              !_hasKey(finalData, 'storage')) {
            finalData['Capacity'] = part;
          }
        } else if (_isColor(part)) {
          if (!_hasKey(finalData, 'color')) {
            finalData['Color'] = part;
          }
        } else {
          final bool valueExists = finalData.values.any(
            (v) => v.toString() == part,
          );
          if (!valueExists) {
            finalData['Option'] = part;
          }
        }
      }
    }
    return finalData;
  }

  bool _hasKey(Map<String, dynamic> map, String partialKey) {
    return map.keys.any(
      (k) => k.toLowerCase().contains(partialKey.toLowerCase()),
    );
  }

  bool _isColor(String s) {
    final lower = s.toLowerCase();
    return [
      'red',
      'blue',
      'green',
      'black',
      'white',
      'purple',
      'gold',
      'silver',
      'brown',
      'yellow',
    ].contains(lower);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: _tileKey,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: const Color.fromARGB(10, 62, 131, 131),

        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey, width: 0.39),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: Row(
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    color: Color.fromARGB(255, 69, 190, 211),
                    size: 28,
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      _getDisplayTitle(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Color.fromARGB(255, 10, 30, 74),
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.hasUpdate && !widget.isExpanded)
                        Container(
                          margin: const EdgeInsets.only(right: 10),
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      Icon(
                        widget.isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: const Color.fromARGB(255, 10, 30, 74),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity, height: 0),
            secondChild: _buildDetailsSection(),
            crossFadeState: widget.isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsSection() {
    final data = _getDisplayData();

    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text(
          "No details available",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1, thickness: 0.5),
          const SizedBox(height: 10),
          ...data.entries.map((entry) {
            return _AnimatedAttributeRow(
              key: ValueKey("${entry.key}-${entry.value}"),
              label: entry.key,
              value: entry.value.toString(),
            );
          }),
        ],
      ),
    );
  }
}

class _AnimatedAttributeRow extends StatelessWidget {
  final String label;
  final String value;

  const _AnimatedAttributeRow({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(
        begin: const Color.fromARGB(255, 255, 255, 255),
        end: Colors.transparent,
      ),
      duration: const Duration(milliseconds: 2000),
      builder: (context, color, child) {
        return Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color.fromARGB(255, 131, 131, 131),
                  fontWeight: FontWeight.w500,
                  fontSize: 15.4,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    color: Color.fromARGB(255, 10, 30, 74),
                    fontWeight: FontWeight.w600,
                    fontSize: 15.4,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
