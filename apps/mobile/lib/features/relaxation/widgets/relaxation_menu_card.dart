import 'package:flutter/material.dart';
import '../models/relaxation_item_model.dart';
import '../theme/relaxation_theme.dart';

/// Card item menu utama Pojok Relaksasi sesuai desain referensi:
/// ilustrasi maskot di kiri, judul & deskripsi di kanan, dan "Mulai >" di kanan bawah.
class RelaxationMenuCard extends StatelessWidget {
  final RelaxationItem item;
  final VoidCallback onTap;

  const RelaxationMenuCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.fromLTRB(14, 14, 16, 12),
        decoration: BoxDecoration(
          color: RelaxationColors.surfaceWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: RelaxationColors.cardBorder, width: 1),
          boxShadow: const [
            BoxShadow(
              color: RelaxationColors.cardShadow,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 82,
              height: 82,
              child: Image.asset(
                item.imageAsset,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Center(
                  child: Text(
                    item.illustrationEmoji,
                    style: const TextStyle(fontSize: 36),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: RelaxationTextStyles.cardTitle),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    style: RelaxationTextStyles.cardDescription,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Mulai', style: RelaxationTextStyles.cardAction),
                        SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: RelaxationColors.navy,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
