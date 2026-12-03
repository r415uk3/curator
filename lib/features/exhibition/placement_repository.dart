import 'placement.dart';

abstract interface class PlacementRepository {
  Future<List<Placement>> getAll();
  Future<Placement> getById(String id);
  Future<Placement> create(Placement draft);
  Future<Placement> update(Placement placement);
  Future<void> delete(String id);
}
