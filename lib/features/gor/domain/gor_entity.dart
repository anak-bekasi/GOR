import 'package:equatable/equatable.dart';

class GorEntity extends Equatable {
  const GorEntity({
    required this.id,
    required this.name,
    required this.sportCategory,
    required this.address,
    required this.description,
    required this.pricePerHour,
    required this.openHour,
    required this.closeHour,
    required this.rating,
    required this.coverImageUrl,
    this.images = const [],
    this.facilities = const [],
  });

  final int id;
  final String name;
  final String sportCategory;
  final String address;
  final String description;
  final int pricePerHour;
  final int openHour;
  final int closeHour;
  final double rating;
  final String coverImageUrl;
  final List<String> images;
  final List<String> facilities;

  @override
  List<Object?> get props => [
        id,
        name,
        sportCategory,
        address,
        description,
        pricePerHour,
        openHour,
        closeHour,
        rating,
        coverImageUrl,
        images,
        facilities,
      ];
}
