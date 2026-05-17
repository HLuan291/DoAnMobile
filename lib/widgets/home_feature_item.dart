import 'package:flutter/material.dart';

class HomeFeatureItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const HomeFeatureItem({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,

      child: InkWell(
        borderRadius: BorderRadius.circular(24),

        onTap: onTap,

        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,

            borderRadius:
                BorderRadius.circular(24),

            boxShadow: [
              BoxShadow(
                color:
                    Colors.black.withOpacity(0.07),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),

          child: Padding(
            padding:
                const EdgeInsets.all(18),

            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,

              children: [

                Container(
                  width: 70,
                  height: 70,

                  decoration: BoxDecoration(
                    color:
                        color.withOpacity(0.15),

                    shape: BoxShape.circle,
                  ),

                  child: Icon(
                    icon,
                    color: color,
                    size: 36,
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  title,

                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight:
                        FontWeight.bold,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}