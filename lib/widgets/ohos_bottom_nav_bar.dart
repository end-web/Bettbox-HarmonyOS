import 'dart:async';
import 'dart:convert';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/common.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class OhosBottomNavBar extends StatefulWidget {
  final List<NavigationItem> navigationItems;
  final int selectedIndex;
  final ValueChanged<int> onTabChange;
  final ValueChanged<int> onTabReselect;

  const OhosBottomNavBar({
    super.key,
    required this.navigationItems,
    required this.selectedIndex,
    required this.onTabChange,
    required this.onTabReselect,
  });

  @override
  State<OhosBottomNavBar> createState() => _OhosBottomNavBarState();
}

class _OhosBottomNavBarState extends State<OhosBottomNavBar> {
  static const _viewType = 'bettbox/immersive-tabs';
  MethodChannel? _channel;

  String get _configuration {
    final colors = context.colorScheme;
    return jsonEncode({
      'items': [
        for (final item in widget.navigationItems)
          {'id': item.label.name, 'title': item.label.localizedName},
      ],
      'selectedIndex': widget.selectedIndex,
      'darkMode': colors.brightness == Brightness.dark,
      'selectedColor': colors.primary.toARGB32(),
      'unselectedColor': colors.onSurfaceVariant.toARGB32(),
    });
  }

  Future<void> _syncConfiguration() async {
    await _channel?.invokeMethod<void>('configure', _configuration);
  }

  Future<void> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'select':
        final index = call.arguments as int;
        if (index == widget.selectedIndex) {
          widget.onTabReselect(index);
        } else {
          widget.onTabChange(index);
        }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(_syncConfiguration());
  }

  @override
  void didUpdateWidget(covariant OhosBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    unawaited(_syncConfiguration());
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      left: false,
      right: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        height: 72,
        child: PlatformViewLink(
          viewType: _viewType,
          surfaceFactory: (context, controller) => OhosViewSurface(
            controller: controller as OhosViewController,
            hitTestBehavior: PlatformViewHitTestBehavior.opaque,
            gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
          ),
          onCreatePlatformView: (params) {
            return PlatformViewsService.initExpensiveOhosView(
                id: params.id,
                viewType: _viewType,
                layoutDirection: Directionality.of(context),
                creationParams: _configuration,
                creationParamsCodec: const StandardMessageCodec(),
              )
              ..addOnPlatformViewCreatedListener(params.onPlatformViewCreated)
              ..addOnPlatformViewCreatedListener((_) {
                if (mounted) {
                  _channel = MethodChannel('$_viewType/${params.id}')
                    ..setMethodCallHandler(_handleMethodCall);
                  unawaited(_syncConfiguration());
                }
              })
              ..create();
          },
        ),
      ),
    );
  }
}
