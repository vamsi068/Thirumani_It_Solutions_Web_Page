import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class GoogleMapEmbed extends StatelessWidget {
  final double lat;
  final double lng;
  final String title;

  const GoogleMapEmbed({
    super.key,
    required this.lat,
    required this.lng,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFECE7DA),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.location_on_rounded,
            size: 46,
            color: AppColors.navy,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: AppTypography.display(size: 18, weight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            '$lat, $lng',
            style: AppTypography.body(size: 13, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
