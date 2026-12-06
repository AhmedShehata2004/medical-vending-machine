import 'package:flutter/material.dart';
import '../di/injection_container.dart';
import '../network/network_info.dart';

class OfflineBannerWrapper extends StatelessWidget {
  final Widget child;

  const OfflineBannerWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final networkInfo = sl<NetworkInfo>();

    return StreamBuilder<bool>(
      stream: networkInfo.onConnectionChanged,
      initialData: true,
      builder: (context, snapshot) {
        final isOnline = snapshot.data ?? true;

        return Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: isOnline ? 0 : 34,
              width: double.infinity,
              color: const Color(0xFFB91C1C),
              alignment: Alignment.center,
              child: isOnline
                  ? const SizedBox.shrink()
                  : const SafeArea(
                      bottom: false,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.wifi_off_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'لا يوجد اتصال بالإنترنت — تحقق من الشبكة',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            Expanded(child: child),
          ],
        );
      },
    );
  }
}