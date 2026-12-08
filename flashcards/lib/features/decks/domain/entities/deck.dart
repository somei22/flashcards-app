import 'package:equatable/equatable.dart';

class Deck extends Equatable {
  const Deck({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  Deck copyWith({String? title, String? description, DateTime? updatedAt}) => Deck(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  @override
  List<Object?> get props => [id, title, description, createdAt, updatedAt];
}
