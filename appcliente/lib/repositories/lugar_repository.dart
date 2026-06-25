import '../models/lugar.dart';
import '../models/search_filters.dart';
import '../services/lugar_service.dart';

class LugarRepository {
  LugarRepository([LugarService? service])
    : _service = service ?? LugarService();

  final LugarService _service;

  Future<List<Lugar>> search(SearchFilters filters) {
    return _service.search(filters);
  }

  Future<List<Lugar>> advancedSearch(SearchFilters filters) {
    return _service.advancedSearch(filters);
  }

  Future<Lugar> getLugar(int id) {
    return _service.getLugar(id);
  }
}
