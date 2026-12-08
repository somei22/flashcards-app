import '../../domain/entities/deck.dart';

/// Модель хранения колоды: плоская Map, без кодогенерации Hive.
class DeckModel {
  const DeckModel({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DeckModel.fromEntity(Deck deck) => DeckModel(
        id: deck.id,
        title: deck.title,
        description: deck.description,
        createdAt: deck.createdAt,
        updatedAt: deck.updatedAt,
      );

  factory DeckModel.fromMap(Map<dynamic, dynamic> map) => DeckModel(
        id: map['id'] as String,
        title: map['title'] as String,
        description: (map['description'] as String?) ?? '',
        createdAt: DateTime.parse(map['createdAt'] as String),
        updatedAt: DateTime.parse(map['updatedAt'] as String),
      );

  final String id;
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  Deck toEntity() => Deck(
        id: id,
        title: title,
        description: description,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}
