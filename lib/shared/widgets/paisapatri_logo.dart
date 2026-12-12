import 'package:flutter/material.dart';

/// The full PaisaPatri logo: the "P" symbol with the name under it.
/// The image has a see-through background, so it sits on any colour.
class PaisaPatriLogo extends StatelessWidget {
  const PaisaPatriLogo({super.key, this.width = 220});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/brand/logo_full.png',
      width: width,
      semanticLabel: 'PaisaPatri logo',
    );
  }
}

/// Only the "P" symbol, for small places such as the top of a screen.
class PaisaPatriSymbol extends StatelessWidget {
  const PaisaPatriSymbol({super.key, this.height = 64});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/brand/logo_symbol.png',
      height: height,
      semanticLabel: 'PaisaPatri logo',
    );
  }
}
