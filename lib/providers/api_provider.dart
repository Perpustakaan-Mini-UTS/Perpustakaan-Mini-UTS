import 'package:flutter/material.dart';
import '../models/catalog_model.dart';
import '../services/api_service.dart';
import 'view_state.dart';

class ApiProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  ViewState _state = ViewState.loading;
  List<CatalogModel> _catalogs = [];
  String? _errorMessage;
  bool _isDisposed = false;

  ViewState get state => _state;
  List<CatalogModel> get catalogs => _catalogs;
  String? get errorMessage => _errorMessage;

  ApiProvider() {
    fetchCatalogs();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<void> fetchCatalogs() async {
    _state = ViewState.loading;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final data = await _apiService.fetchCatalog();
      _catalogs = data;
      if (_catalogs.isEmpty) {
        _state = ViewState.empty;
      } else {
        _state = ViewState.loaded;
      }
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _safeNotifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
