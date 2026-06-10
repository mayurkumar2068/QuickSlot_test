import '../../domain/entities/models.dart';
import '../../domain/repositories/venue_repository.dart';
import '../quickslot_api.dart';

class VenueRepositoryImpl implements VenueRepository {
  VenueRepositoryImpl(this._api);

  final QuickSlotApi _api;

  @override
  Future<List<Venue>> getVenues() => _api.getVenues();
}
