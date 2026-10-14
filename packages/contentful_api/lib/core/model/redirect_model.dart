import 'package:contentful_api/core/enum/destination.dart';

class RedirectModel {
  const RedirectModel({
    required this.destination,
    this.destinationValue,
    this.destinationAvailable = true,
  });

  final Destination destination;
  final String? destinationValue;
  final bool destinationAvailable;
}
