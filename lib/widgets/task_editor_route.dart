part of '../main.dart';

class _TaskEditorRoute extends PageRouteBuilder<PlannerTask> {
  _TaskEditorRoute({required PlannerTask? task, required List<String> labels})
      : super(
          opaque: false,
          barrierDismissible: true,
          barrierColor: Colors.black54,
          transitionDuration: const Duration(milliseconds: 450),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (routeContext, _, __) => Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(routeContext).width,
                maxHeight: MediaQuery.sizeOf(routeContext).height * 0.68,
              ),
              child: Material(
                color: Theme.of(routeContext).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                clipBehavior: Clip.antiAlias,
                child: SafeArea(child: TaskEditor(task: task, labels: labels)),
              ),
            ),
          ),
          transitionsBuilder: (_, animation, __, child) => SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                .animate(CurvedAnimation(
                    parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
        );

  @override
  AnimationController createAnimationController() => AnimationController(
        duration: transitionDuration,
        reverseDuration: reverseTransitionDuration,
        vsync: navigator!,
        animationBehavior: AnimationBehavior.preserve,
      );
}
