import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'motion.dart';
import 'product.dart';
import 'product_details_screen.dart';

/// Список: строки появляются по очереди.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen>
    with SingleTickerProviderStateMixin {
  // vsync останавливает анимацию, когда экран не виден.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.long,
  );
  late final List<CurvedAnimation> _items = [
    for (var i = 0; i < demoProducts.length; i++)
      CurvedAnimation(
        parent: _controller,
        // Один контроллер, у каждой строки свой отрезок времени.
        curve: Interval(i * 0.2, 0.6 + i * 0.2, curve: Motion.enter),
      ),
  ];

  @override
  void initState() {
    super.initState();
    unawaited(_controller.forward());
  }

  @override
  void dispose() {
    for (final item in _items) {
      item.dispose();
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Продукты')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (index, product) in demoProducts.indexed)
            FadeTransition(
              opacity: _items[index],
              child: SlideTransition(
                position: _items[index].drive(
                  Tween(begin: const Offset(0, 0.3), end: Offset.zero),
                ),
                child: _ProductTile(product),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Hero(
          tag: product.id,
          child: ProductIcon(product: product, size: 40),
        ),
        title: Text(product.name),
        onTap: () => Navigator.of(context).push(
          fadeSlideRoute<void>(
            (context) => ProductDetailsScreen(product: product),
          ),
        ),
      ),
    );
  }
}

/// Общий элемент двух экранов: его перемещает Hero.
class ProductIcon extends StatelessWidget {
  const ProductIcon({super.key, required this.product, required this.size});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(color: product.color, shape: BoxShape.circle),
        child: Icon(product.icon, color: Colors.white, size: size / 2),
      ),
    );
  }
}
