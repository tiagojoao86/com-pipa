import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../board/domain/entities/board_button.dart';
import '../../providers/player_providers.dart';
import '../../../../core/widgets/pictogram_image.dart';
import '../../../../core/theme/brand.dart';

class ActivityBar extends ConsumerWidget {
  const ActivityBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(
      playerNotifierProvider.select((s) => s.activityBarItems),
    );
    final notifier = ref.read(playerNotifierProvider.notifier);

    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: VilaAzul.superficie,
        border: Border(
          bottom: BorderSide(color: VilaAzul.borda),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      'Toque nos botões para montar uma frase',
                      style: TextStyle(
                        color: VilaAzul.texto2,
                        fontSize: 13,
                      ),
                    ),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) =>
                        _ActivityItem(button: items[index]),
                  ),
          ),
          const SizedBox(width: 4),
          _ActionButton(
            icon: Icons.volume_up,
            label: 'Falar',
            color: Theme.of(context).colorScheme.primary,
            onTap: items.isEmpty ? null : notifier.vocalizeSequence,
          ),
          const SizedBox(width: 4),
          _ActionButton(
            icon: Icons.clear,
            label: 'Limpar',
            color: VilaAzul.terracotaEscuro,
            onTap: items.isEmpty ? null : notifier.clearActivityBar,
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  final BoardButton button;

  const _ActivityItem({required this.button});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      margin: const EdgeInsets.only(right: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: VilaAzul.borda),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (button.imageRef != null)
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 2),
                child: PictogramImage(imageRef: button.imageRef!),
              ),
            ),
          Expanded(
            child: Center(
              child: Text(
                button.textDisplay,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 64,
        decoration: BoxDecoration(
          color: enabled ? color.withAlpha(30) : Colors.grey.shade100,
          border: Border.all(
            color: enabled ? color : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: enabled ? color : Colors.grey, size: 24),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: enabled ? color : Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
