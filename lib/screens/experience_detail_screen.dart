import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({super.key, required this.experience});

  final Experience experience;

  String _date(DateTime? date) =>
      date?.toIso8601String().split('T').first ?? '-';

  @override
  Widget build(BuildContext context) {
    final fields = <String, String>{
      'ID': experience.id ?? '-',
      'Title': experience.title,
      'Description': experience.description,
      'Category': experience.category,
      'Thumbnail': experience.thumbnail ?? '-',
      'Started at': _date(experience.startedAt),
      'Ended at': _date(experience.endedAt),
      'Is ongoing': experience.isOngoing ? 'Yes' : 'No',
      'Star count': '${experience.starCount}',
      'Is starred': experience.isStarred ? 'Yes' : 'No',
      'Starred by': experience.starredByNames,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Experience')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (experience.thumbnail?.isNotEmpty ?? false)
            Image.network(
              experience.thumbnail!,
              height: 200,
              fit: BoxFit.contain,
              errorBuilder: (_, error, stackTrace) =>
                  const Text('Gambar tidak dapat dimuat'),
            ),
          for (final field in fields.entries)
            ListTile(
              title: Text(field.key),
              subtitle: SelectableText(field.value),
            ),
        ],
      ),
    );
  }
}
