import 'package:flutter/material.dart';
import '../../../entity_detection/domain/entities/chat_detected_entity.dart';
import '../../../entity_detection/presentation/screens/character_details_screen.dart';

class EntityImageCarousel extends StatelessWidget {
  final List<ChatDetectedEntity> entities;

  const EntityImageCarousel({
    super.key,
    required this.entities,
  });

  Widget _buildImageOrPlaceholder(ChatDetectedEntity entity) {
    if (entity.localImageFile != null) {
      return Image.file(
        entity.localImageFile!,
        fit: BoxFit.cover,
      );
    }
    
    if (entity.searchStatus == 'loading') {
      return Container(
        color: Colors.grey[850],
        child: const Center(
          child: SizedBox(
            width: 30,
            height: 30,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    
    final parts = entity.characterName.split(' ');
    String initials = '';
    if (parts.isNotEmpty && parts[0].isNotEmpty) {
      initials += parts[0][0].toUpperCase();
      if (parts.length > 1 && parts[1].isNotEmpty) {
        initials += parts[1][0].toUpperCase();
      }
    }
    if (initials.isEmpty) initials = '?';
    
    return Container(
      color: Colors.grey[850],
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white54,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (entities.isEmpty) {
      return const SizedBox.shrink();
    }

    if (entities.length == 1) {
      final entity = entities.first;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CharacterDetailsScreen(
                  entity: entity,
                  chatId: entity.chatId,
                ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 250, minHeight: 150, minWidth: double.infinity),
              child: _buildImageOrPlaceholder(entity),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: SizedBox(
        height: 150, // Fixed height for carousel items
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: entities.length,
          separatorBuilder: (context, index) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final entity = entities[index];
            return GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CharacterDetailsScreen(
                      entity: entity,
                      chatId: entity.chatId,
                    ),
                  ),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 3 / 4, // Portrait aspect ratio
                  child: _buildImageOrPlaceholder(entity),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
