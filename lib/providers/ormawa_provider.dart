import 'package:flutter/material.dart';
import '../core/network/api_client.dart';
import '../data/models/ormawa_model.dart';
import '../data/models/user_model.dart';

class OrmawaProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<OrmawaModel> _ormawas = [];
  OrmawaModel? _selectedOrmawa;
  bool _isLoading = false;
  String? _error;

  // Admin states
  List<Map<String, dynamic>> _pendingMembers = [];

  List<OrmawaModel> get ormawas => _ormawas;
  OrmawaModel? get selectedOrmawa => _selectedOrmawa;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Map<String, dynamic>> get pendingMembers => _pendingMembers;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  // Get all ormawas
  Future<void> fetchOrmawas() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/ormawas');
      if (response != null && response['data'] != null) {
        final List<dynamic> list = response['data'];
        _ormawas = list.map((item) => OrmawaModel.fromJson(item)).toList();
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Get details for a specific ormawa
  Future<void> fetchOrmawaDetails(int id) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/ormawas/$id');
      if (response != null && response['data'] != null) {
        _selectedOrmawa = OrmawaModel.fromJson(response['data']);
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Mahasiswa: Register as member of an ormawa
  Future<bool> registerAsMember(int ormawaId) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/ormawas/$ormawaId/register', {});
      if (response != null && response['status'] == 'success') {
        // Refresh detail to get updated registration status
        if (_selectedOrmawa?.id == ormawaId) {
          _selectedOrmawa = OrmawaModel(
            id: _selectedOrmawa!.id,
            name: _selectedOrmawa!.name,
            logo: _selectedOrmawa!.logo,
            description: _selectedOrmawa!.description,
            vision: _selectedOrmawa!.vision,
            mission: _selectedOrmawa!.mission,
            structure: _selectedOrmawa!.structure,
            contact: _selectedOrmawa!.contact,
            memberStatus: 'pending',
            recruitmentOpen: _selectedOrmawa!.recruitmentOpen,
            recruitmentDescription: _selectedOrmawa!.recruitmentDescription,
          );
        }
        
        // update listing too
        final index = _ormawas.indexWhere((o) => o.id == ormawaId);
        if (index != -1) {
          _ormawas[index] = OrmawaModel(
            id: _ormawas[index].id,
            name: _ormawas[index].name,
            logo: _ormawas[index].logo,
            description: _ormawas[index].description,
            vision: _ormawas[index].vision,
            mission: _ormawas[index].mission,
            structure: _ormawas[index].structure,
            contact: _ormawas[index].contact,
            memberStatus: 'pending',
            recruitmentOpen: _ormawas[index].recruitmentOpen,
            recruitmentDescription: _ormawas[index].recruitmentDescription,
          );
        }
        
        _setLoading(false);
        return true;
      }
      throw response['message'] ?? 'Gagal mendaftar keanggotaan';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Admin: Fetch list of members requesting verification
  Future<void> fetchPendingMembers(int ormawaId) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/ormawas/$ormawaId/registrations');
      if (response != null && response['data'] != null) {
        final List<dynamic> list = response['data'];
        _pendingMembers = list.map((item) => {
          'id': item['id'],
          'status': item['status'],
          'user': UserModel.fromJson(item['user']),
        }).toList();
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Admin: Verify member status (approve / reject)
  Future<bool> verifyMember(int registrationId, String status) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/registrations/$registrationId/verify', {
        'status': status, // 'approved' or 'rejected'
      });
      
      if (response != null && response['status'] == 'success') {
        _pendingMembers.removeWhere((member) => member['id'] == registrationId);
        _setLoading(false);
        return true;
      }
      throw response['message'] ?? 'Gagal memverifikasi anggota';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }
}
