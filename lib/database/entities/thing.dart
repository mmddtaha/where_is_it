import 'package:objectbox/objectbox.dart';

@Entity()
class Thing {
  @Id()
  int id = 0;

  String name;
  String? description;
  String place;

  DateTime createdAt;

  Thing({
    required this.name,
    this.description,
    required this.place,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}