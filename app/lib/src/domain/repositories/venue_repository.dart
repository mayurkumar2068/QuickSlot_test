import '../entities/models.dart';

abstract class VenueRepository {
  Future<List<Venue>> getVenues();
}
