import 'package:flutter/widgets.dart';

/// Все длительности и кривые демо в одном месте.
abstract final class Motion {
  static const short = Duration(milliseconds: 200);
  static const medium = Duration(milliseconds: 350);
  static const long = Duration(milliseconds: 900);

  static const enter = Curves.easeOutCubic;
  static const exit = Curves.easeInCubic;
  static const emphasized = Curves.easeInOutCubicEmphasized;
}

/// Переход на экран: появление со сдвигом снизу.
///
/// FadeTransition и SlideTransition не строят заново страницу:
/// [child] в `transitionsBuilder` приходит готовым.
Route<T> fadeSlideRoute<T>(WidgetBuilder builder) => PageRouteBuilder<T>(
  transitionDuration: Motion.medium,
  reverseTransitionDuration: Motion.short,
  pageBuilder: (context, animation, secondaryAnimation) => builder(context),
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: Motion.enter)),
      child: SlideTransition(
        position: animation.drive(
          Tween(
            begin: const Offset(0, 0.08),
            end: Offset.zero,
          ).chain(CurveTween(curve: Motion.enter)),
        ),
        child: child,
      ),
    );
  },
);
