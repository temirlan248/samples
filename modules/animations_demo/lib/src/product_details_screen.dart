import 'package:material_ui/material_ui.dart';

import 'checkout_button.dart';
import 'flip_card.dart';
import 'motion.dart';
import 'product.dart';
import 'products_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({
    super.key,
    required this.product,
    this.onCheckout = _demoCheckout,
  });

  final Product product;
  final Future<void> Function() onCheckout;

  static Future<void> _demoCheckout() =>
      Future<void>.delayed(const Duration(seconds: 2));

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 24,
          children: [
            FlipCard(
              front: _CardSide(
                color: product.color.withValues(alpha: 0.15),
                child: Hero(
                  tag: product.id,
                  child: ProductIcon(product: product, size: 96),
                ),
              ),
              back: _CardSide(
                color: product.color.withValues(alpha: 0.15),
                child: Text(product.description, textAlign: TextAlign.center),
              ),
            ),
            const Text('Потяните карточку в сторону, чтобы перевернуть'),
            // Implicit-анимация: меняем child, остальное делает виджет.
            AnimatedSwitcher(
              duration: Motion.medium,
              switchInCurve: Motion.enter,
              switchOutCurve: Motion.exit,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: Text(
                _done ? 'Заявка отправлена' : 'Заявка займёт минуту',
                // Без разных ключей AnimatedSwitcher увидит тот же Text.
                key: ValueKey(_done),
              ),
            ),
            const Spacer(),
            CheckoutButton(
              onPressed: widget.onCheckout,
              onSuccess: () => setState(() => _done = true),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardSide extends StatelessWidget {
  const _CardSide({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }
}
