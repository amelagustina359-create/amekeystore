import 'package:flutter/material.dart';

/// Scaffold responsif: isi dibatasi lebarnya dan dipusatkan, sehingga nyaman
/// di HP, tablet, maupun layar laptop (Chrome). AppBar tetap selebar layar.
class HalamanScaffold extends StatelessWidget {
  const HalamanScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottomNavigationBar,
    this.lebarMaks = 720,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  final double lebarMaks;

  @override
  Widget build(BuildContext context) {
    final bawah = bottomNavigationBar;
    return Scaffold(
      appBar: appBar,
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: lebarMaks),
          child: body,
        ),
      ),
      bottomNavigationBar:
          bawah == null
              ? null
              : Align(
                alignment: Alignment.topCenter,
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: lebarMaks),
                  child: bawah,
                ),
              ),
    );
  }
}
