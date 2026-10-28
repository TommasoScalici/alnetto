import 'package:flutter/material.dart';

/// 512x512 High-Resolution App Icon canvas for Google Play Store.
class StoreAppIcon extends StatelessWidget {
  /// Creates a [StoreAppIcon].
  const StoreAppIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 512,
      height: 512,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF00C853), Color(0xFF009624), Color(0xFF00701A)],
        ),
      ),
      child: Center(
        child: Container(
          width: 320,
          height: 320,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(80),
            boxShadow: const [
              BoxShadow(color: Color(0x33000000), blurRadius: 40, offset: Offset(0, 20)),
            ],
          ),
          child: const Center(
            child: Icon(Icons.account_balance_wallet_rounded, size: 200, color: Color(0xFF009624)),
          ),
        ),
      ),
    );
  }
}
