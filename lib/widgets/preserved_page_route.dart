part of '../main.dart';

class _PreservedPageRoute<T> extends PageRouteBuilder<T> {
  _PreservedPageRoute({
    required super.pageBuilder,
    required super.transitionsBuilder,
    super.opaque = true,
    super.barrierDismissible = false,
    super.barrierColor,
    super.barrierLabel,
    super.transitionDuration = const Duration(milliseconds: 380),
    super.reverseTransitionDuration = const Duration(milliseconds: 280),
  }) : super(allowSnapshotting: false);

  @override
  AnimationController createAnimationController() => AnimationController(
        duration: transitionDuration,
        reverseDuration: reverseTransitionDuration,
        vsync: navigator!,
        animationBehavior: AnimationBehavior.preserve,
      );
}
