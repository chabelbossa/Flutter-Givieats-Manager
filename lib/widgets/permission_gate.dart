import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/permission_provider.dart';
import 'read_only_banner.dart';

class PermissionGate extends ConsumerWidget {
  final String routePath;
  final Widget child;

  const PermissionGate({
    super.key,
    required this.routePath,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permState = ref.watch(permissionProvider);
    final permNotifier = ref.read(permissionProvider.notifier);

    if (!permState.isLoaded) return child;

    final isReadOnly = permNotifier.isReadOnlyRoute(routePath);

    if (!isReadOnly) {
      return ReadOnlyScope(isReadOnly: false, child: child);
    }

    return ReadOnlyScope(
      isReadOnly: true,
      child: Column(
        children: [
          const ReadOnlyBanner(),
          Expanded(
            child: AbsorbPointer(
              absorbing: true,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class ReadOnlyScope extends InheritedWidget {
  final bool isReadOnly;

  const ReadOnlyScope({
    super.key,
    required this.isReadOnly,
    required super.child,
  });

  static bool of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ReadOnlyScope>();
    return scope?.isReadOnly ?? false;
  }

  @override
  bool updateShouldNotify(ReadOnlyScope oldWidget) => isReadOnly != oldWidget.isReadOnly;
}
