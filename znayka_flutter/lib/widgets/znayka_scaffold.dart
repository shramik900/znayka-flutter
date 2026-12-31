import 'package:flutter/material.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';

/// ZnaykaScaffold — единоверный рабочий каталог Flutter для проекта «Знайка».
///
/// Args:
///   body: основной контент (Widget)
///   drawer: Drawer (опционально), оборачивает контент под выпадающее меню
///   appBar: AppBar (опционально)
///   scrollable: если true, оборачивать body в SingleChildScrollView(physics: const BouncingScrollPhysics())
class ZnaykaScaffold extends StatelessWidget {
  final Widget body;
  final Widget? drawer;
  final PreferredSizeWidget? appBar;
  final bool scrollable;

  const ZnaykaScaffold({
    super.key,
    required this.body,
    this.drawer,
    this.appBar,
    this.scrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    final content = scrollable
        ? SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: body,
          )
        : body;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: appBar,
      drawer: drawer,
      body: content,
    );
  }
}
