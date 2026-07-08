import 'package:flutter/material.dart';
import '../core/network/api_client.dart';

class OrmawaAdminProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<dynamic> _members = [];
  bool _recruitmentOpen = false;
  String _recruitmentDescription = '';
  List<dynamic> _applications = [];

  bool _isLoading = false;
  String? _error;

  List<dynamic> get members => _members;
  bool get recruitmentOpen => _recruitmentOpen;
  String get recruitmentDescription => _recruitmentDescription;
  List<dynamic> get applications => _applications;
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

  // Members: Fetch members
  Future<void> fetchMembers() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/admin/members');
      if (response != null && response['members'] != null) {
        _members = response['members'];
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Members: Add member manually
  Future<bool> addMember(String name, String position, bool isBph, {String? avatarPath}) async {
    _setLoading(true);
    _setError(null);
    try {
      final fields = {
        'name': name,
        'position': position,
        'is_bph': isBph ? '1' : '0',
      };
      dynamic response;
      if (avatarPath != null && avatarPath.isNotEmpty) {
        response = await _apiClient.postMultipart(
          '/admin/members',
          fields,
          imagePath: avatarPath,
          imageKey: 'avatar',
        );
      } else {
        response = await _apiClient.post('/admin/members', fields);
      }

      if (response != null) {
        _setLoading(false);
        await fetchMembers();
        return true;
      }
      throw 'Gagal menambahkan anggota.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Members: Update member
  Future<bool> updateMember(int memberId, String name, String position, bool isBph, {String? avatarPath}) async {
    _setLoading(true);
    _setError(null);
    try {
      final fields = {
        'name': name,
        'position': position,
        'is_bph': isBph ? '1' : '0',
      };
      dynamic response;
      if (avatarPath != null && avatarPath.isNotEmpty) {
        response = await _apiClient.postMultipart(
          '/admin/members/$memberId/update',
          fields,
          imagePath: avatarPath,
          imageKey: 'avatar',
        );
      } else {
        response = await _apiClient.post('/admin/members/$memberId/update', fields);
      }

      if (response != null) {
        _setLoading(false);
        await fetchMembers();
        return true;
      }
      throw 'Gagal memperbarui anggota.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Members: Delete member
  Future<bool> deleteMember(int memberId) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.delete('/admin/members/$memberId');
      if (response != null) {
        _setLoading(false);
        await fetchMembers();
        return true;
      }
      throw 'Gagal menghapus anggota.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Recruitment: Fetch settings and list of applications
  Future<void> fetchRecruitmentData() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/admin/recruitment');
      if (response != null) {
        _recruitmentOpen = response['recruitment_open'] ?? false;
        _recruitmentDescription = response['recruitment_description'] ?? '';
        _applications = response['applications'] ?? [];
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Recruitment: Update settings (open/close and requirements description)
  Future<bool> updateRecruitmentSettings(bool open, String description) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/admin/recruitment/settings', {
        'recruitment_open': open ? '1' : '0',
        'recruitment_description': description,
      });
      if (response != null) {
        _recruitmentOpen = response['recruitment_open'] ?? open;
        _recruitmentDescription = response['recruitment_description'] ?? description;
        _setLoading(false);
        return true;
      }
      throw 'Gagal memperbarui pengaturan rekrutmen.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Recruitment: Process application (accept/reject)
  Future<bool> processApplication(int applicationId, String status) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/admin/recruitment/$applicationId/process', {
        'status': status,
      });
      if (response != null) {
        _setLoading(false);
        await fetchRecruitmentData();
        return true;
      }
      throw 'Gagal memproses pendaftaran.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }
}
