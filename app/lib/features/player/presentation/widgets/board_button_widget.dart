import 'package:flutter/material.dart';
import '../../../board/domain/entities/board_button.dart';
import '../../../board/domain/entities/sidebar_button.dart';
import '../../../../core/widgets/pictogram_image.dart';

class BoardButtonWidget extends StatelessWidget {
  final BoardButton button;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const BoardButtonWidget({
    super.key,
    required this.button,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) => _ButtonCard(
        textDisplay: button.textDisplay,
        imageRef: button.imageRef,
        bgColor: button.bgColor,
        borderColor: button.borderColor,
        onTap: onTap,
        onLongPress: onLongPress,
      );
}

class SidebarButtonWidget extends StatelessWidget {
  final SidebarButton button;
  final VoidCallback onTap;

  const SidebarButtonWidget({
    super.key,
    required this.button,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => _ButtonCard(
        textDisplay: button.textDisplay,
        imageRef: button.imageRef,
        bgColor: button.bgColor,
        borderColor: button.borderColor,
        onTap: onTap,
      );
}

class _ButtonCard extends StatelessWidget {
  final String textDisplay;
  final String? imageRef;
  final int? bgColor;
  final int? borderColor;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _ButtonCard({
    required this.textDisplay,
    required this.onTap,
    this.imageRef,
    this.bgColor,
    this.borderColor,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: bgColor != null ? Color(bgColor!) : Colors.white,
          border: Border.all(
            color: borderColor != null
                ? Color(borderColor!)
                : Colors.grey.shade400,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (imageRef != null)
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 2),
                  child: PictogramImage(imageRef: imageRef!),
                ),
              ),
            Expanded(
              flex: imageRef != null ? 1 : 2,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    textDisplay,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
