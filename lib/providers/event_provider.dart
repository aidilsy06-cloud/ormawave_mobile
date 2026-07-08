import 'package:flutter/material.dart';
import '../core/network/api_client.dart';
import '../data/models/event_model.dart';
import '../data/models/announcement_model.dart';
import '../data/models/presence_model.dart';

class EventProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<EventModel> _events = [];
  List<AnnouncementModel> _announcements = [];
  List<PresenceModel> _presenceReport = [];
  
  bool _isLoading = false;
  String? _error;

  List<EventModel> get events => _events;
  List<AnnouncementModel> get announcements => _announcements;
  List<PresenceModel> get presenceReport => _presenceReport;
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

  // Get all events
  Future<void> fetchEvents() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/events');
      if (response != null && response['data'] != null) {
        final List<dynamic> list = response['data'];
        _events = list.map((item) => EventModel.fromJson(item)).toList();
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Get all announcements
  Future<void> fetchAnnouncements() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/announcements');
      if (response != null && response['data'] != null) {
        final List<dynamic> list = response['data'];
        _announcements = list.map((item) => AnnouncementModel.fromJson(item)).toList();
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Admin: Create new event with image upload
  Future<bool> createEvent({
    required int ormawaId,
    required String title,
    required String description,
    required String location,
    required String date,
    required String presenceCode,
    String? posterPath,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final fields = {
        'ormawa_id': ormawaId.toString(),
        'title': title,
        'description': description,
        'location': location,
        'date': date,
        'presence_code': presenceCode,
      };

      final response = await _apiClient.postMultipart(
        '/events',
        fields,
        imagePath: posterPath,
        imageKey: 'poster',
      );

      if (response != null && response['status'] == 'success') {
        _setLoading(false);
        // Refresh local events list
        await fetchEvents();
        return true;
      }
      throw response['message'] ?? 'Gagal membuat kegiatan';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Admin: Create new announcement
  Future<bool> createAnnouncement({
    required int ormawaId,
    required String title,
    required String content,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/announcements', {
        'ormawa_id': ormawaId,
        'title': title,
        'content': content,
      });

      if (response != null && response['status'] == 'success') {
        _setLoading(false);
        // Refresh list
        await fetchAnnouncements();
        return true;
      }
      throw response['message'] ?? 'Gagal membuat pengumuman';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Mahasiswa: Perform presence using a code
  Future<bool> submitPresence(int eventId, String code) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/events/$eventId/presence', {
        'code': code,
      });

      if (response != null && response['status'] == 'success') {
        _setLoading(false);
        return true;
      }
      throw response['message'] ?? 'Gagal melakukan presensi. Kode mungkin salah.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Admin: Get presence report for an event
  Future<void> fetchPresenceReport(int eventId) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/events/$eventId/presences');
      if (response != null && response['data'] != null) {
        final List<dynamic> list = response['data'];
        _presenceReport = list.map((item) => PresenceModel.fromJson(item)).toList();
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Admin: Upload LPJ document
  Future<bool> uploadLpj(int eventId, String filePath) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.postMultipart(
        '/events/$eventId/lpj',
        {},
        imagePath: filePath,
        imageKey: 'lpj_file',
      );

      if (response != null && response['status'] == 'success') {
        _setLoading(false);
        await fetchEvents();
        return true;
      }
      throw response['message'] ?? 'Gagal mengunggah LPJ';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Admin: Update presence code
  Future<bool> updatePresenceCode(int eventId, String presenceCode) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/events/$eventId/presence-code', {
        'presence_code': presenceCode,
      });

      if (response != null && response['status'] == 'success') {
        _setLoading(false);
        await fetchEvents();
        return true;
      }
      throw response['message'] ?? 'Gagal memperbarui kode presensi';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }
}
