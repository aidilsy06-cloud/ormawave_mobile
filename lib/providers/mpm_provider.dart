import 'package:flutter/material.dart';
import '../core/network/api_client.dart';

class MpmProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<dynamic> _lpjEvents = [];
  List<dynamic> _documentRequests = [];
  List<dynamic> _pendingPoints = [];
  List<dynamic> _processedPoints = [];
  List<dynamic> _broadcasts = [];
  List<dynamic> _ormawas = [];
  List<dynamic> _users = [];

  bool _isLoading = false;
  String? _error;

  List<dynamic> get lpjEvents => _lpjEvents;
  List<dynamic> get documentRequests => _documentRequests;
  List<dynamic> get pendingPoints => _pendingPoints;
  List<dynamic> get processedPoints => _processedPoints;
  List<dynamic> get broadcasts => _broadcasts;
  List<dynamic> get ormawas => _ormawas;
  List<dynamic> get users => _users;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  // LPJ: Fetch events for LPJ audit
  Future<void> fetchLpjEvents() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/mpm/lpj');
      if (response != null && response['events'] != null) {
        _lpjEvents = response['events'];
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // LPJ: Process (Approve/Reject) LPJ
  Future<bool> processLpj(int eventId, String status, {String? note}) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/mpm/lpj/$eventId/process', {
        'status': status,
        'lpj_note': note,
      });
      if (response != null) {
        _setLoading(false);
        await fetchLpjEvents();
        return true;
      }
      throw 'Gagal memproses LPJ.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // E-Surat: Fetch document requests for audit
  Future<void> fetchDocumentRequests() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/mpm/documents');
      if (response != null && response['requests'] != null) {
        _documentRequests = response['requests'];
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // E-Surat: Process document request (Approve with signature or Reject with note)
  Future<bool> processDocumentRequest(int requestId, String status, {String? note, String? signaturePath}) async {
    _setLoading(true);
    _setError(null);
    try {
      if (status == 'approved' && signaturePath != null) {
        final fields = {
          'status': 'approved',
        };
        final response = await _apiClient.postMultipart(
          '/mpm/documents/$requestId/process',
          fields,
          imagePath: signaturePath,
          imageKey: 'signature',
        );
        if (response != null) {
          _setLoading(false);
          await fetchDocumentRequests();
          return true;
        }
      } else {
        final response = await _apiClient.post('/mpm/documents/$requestId/process', {
          'status': 'rejected',
          'status_note': note,
        });
        if (response != null) {
          _setLoading(false);
          await fetchDocumentRequests();
          return true;
        }
      }
      throw 'Gagal memproses permohonan surat.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Activity Points: Fetch points claims
  Future<void> fetchPointClaims() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/mpm/points');
      if (response != null) {
        _pendingPoints = response['pending'] ?? [];
        _processedPoints = response['processed'] ?? [];
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Activity Points: Process point claim
  Future<bool> processPointClaim(int claimId, String status, {String? note}) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/mpm/points/$claimId/process', {
        'status': status,
        'status_note': note,
      });
      if (response != null) {
        _setLoading(false);
        await fetchPointClaims();
        return true;
      }
      throw 'Gagal memproses klaim poin.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Broadcasts: Fetch sent broadcasts
  Future<void> fetchBroadcasts() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/mpm/broadcasts');
      if (response != null && response['broadcasts'] != null) {
        _broadcasts = response['broadcasts'];
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Broadcasts: Send broadcast notification
  Future<bool> sendBroadcast(String title, String message, String category) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/mpm/broadcasts', {
        'title': title,
        'message': message,
        'category': category,
      });
      if (response != null) {
        _setLoading(false);
        await fetchBroadcasts();
        return true;
      }
      throw 'Gagal mengirim broadcast.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Broadcasts: Delete broadcast notification
  Future<bool> deleteBroadcast(String title, String message) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/mpm/broadcasts/delete', {
        'title': title,
        'message': message,
      });
      if (response != null) {
        _setLoading(false);
        await fetchBroadcasts();
        return true;
      }
      throw 'Gagal menghapus broadcast.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Ormawas CRUD
  Future<void> fetchOrmawas() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/mpm/ormawas');
      if (response != null && response['ormawas'] != null) {
        _ormawas = response['ormawas'];
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> storeOrmawa({
    required String name,
    required String code,
    required String type,
    required String description,
    required String vision,
    required String mission,
    required String contact,
    String? logoPath,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final fields = {
        'name': name,
        'code': code,
        'type': type,
        'description': description,
        'vision': vision,
        'mission': mission,
        'contact': contact,
      };

      dynamic response;
      if (logoPath != null && logoPath.isNotEmpty) {
        response = await _apiClient.postMultipart(
          '/mpm/ormawas',
          fields,
          imagePath: logoPath,
          imageKey: 'logo',
        );
      } else {
        response = await _apiClient.post('/mpm/ormawas', fields);
      }

      if (response != null) {
        _setLoading(false);
        await fetchOrmawas();
        return true;
      }
      throw 'Gagal menambahkan organisasi.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateOrmawa(
    int id, {
    required String name,
    required String code,
    required String type,
    required String description,
    required String vision,
    required String mission,
    required String contact,
    String? logoPath,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final fields = {
        'name': name,
        'code': code,
        'type': type,
        'description': description,
        'vision': vision,
        'mission': mission,
        'contact': contact,
      };

      dynamic response;
      if (logoPath != null && logoPath.isNotEmpty) {
        response = await _apiClient.postMultipart(
          '/mpm/ormawas/$id/update',
          fields,
          imagePath: logoPath,
          imageKey: 'logo',
        );
      } else {
        response = await _apiClient.post('/mpm/ormawas/$id/update', fields);
      }

      if (response != null) {
        _setLoading(false);
        await fetchOrmawas();
        return true;
      }
      throw 'Gagal memperbarui organisasi.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteOrmawa(int id) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.delete('/mpm/ormawas/$id');
      if (response != null) {
        _setLoading(false);
        await fetchOrmawas();
        return true;
      }
      throw 'Gagal menghapus organisasi.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Users CRUD
  Future<void> fetchUsers() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/mpm/users');
      if (response != null && response['users'] != null) {
        _users = response['users'];
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> storeUser({
    required String name,
    required String nim,
    required String email,
    required String password,
    required String role,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/mpm/users', {
        'name': name,
        'nim': nim,
        'email': email,
        'password': password,
        'role': role,
      });
      if (response != null) {
        _setLoading(false);
        await fetchUsers();
        return true;
      }
      throw 'Gagal menambahkan pengguna.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateUser(
    int id, {
    required String name,
    required String nim,
    required String email,
    String? password,
    required String role,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final data = {
        'name': name,
        'nim': nim,
        'email': email,
        'role': role,
      };
      if (password != null && password.isNotEmpty) {
        data['password'] = password;
      }

      final response = await _apiClient.post('/mpm/users/$id/update', data);
      if (response != null) {
        _setLoading(false);
        await fetchUsers();
        return true;
      }
      throw 'Gagal memperbarui pengguna.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteUser(int id) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.delete('/mpm/users/$id');
      if (response != null) {
        _setLoading(false);
        await fetchUsers();
        return true;
      }
      throw 'Gagal menghapus pengguna.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }
}
