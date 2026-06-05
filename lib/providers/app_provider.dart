import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/route_history.dart';

class AppProvider with ChangeNotifier {
  bool _isDarkMode = false;
  bool _isConnected = true;
  bool _isLoggedIn = false;
  bool _isAuthLoading = true;
  String? _currentUserEmail;
  String? _userName;
  int _currentTabIndex = 0;
  String? _prefilledAddress;
  List<RouteHistory> _history = [];
  final Connectivity _connectivity = Connectivity();

  bool get isDarkMode => _isDarkMode;
  bool get isConnected => _isConnected;
  bool get isLoggedIn => _isLoggedIn;
  bool get isAuthLoading => _isAuthLoading;
  String? get currentUserEmail => _currentUserEmail;
  String? get userName => _userName;
  int get currentTabIndex => _currentTabIndex;
  String? get prefilledAddress => _prefilledAddress;
  List<RouteHistory> get history => _history;

  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  void setPrefilledAddress(String address) {
    _prefilledAddress = address;
    notifyListeners();
  }

  void clearPrefilledAddress() {
    _prefilledAddress = null;
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    _userName = name;
    notifyListeners();
    if (_currentUserEmail != null) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('username_$_currentUserEmail', name);
    }
  }

  AppProvider() {
    _loadTheme();
    _initConnectivity();
    _checkAuthStatus();
    _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  Future<void> _checkAuthStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _currentUserEmail = prefs.getString('currentUserEmail');
    if (_isLoggedIn && _currentUserEmail != null) {
      _userName = prefs.getString('username_$_currentUserEmail');
      await _loadHistory();
    }
    _isAuthLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedPassword = prefs.getString('account_$email');
    if (savedPassword != null && savedPassword == password) {
      _isLoggedIn = true;
      _currentUserEmail = email;
      _userName = prefs.getString('username_$email');
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('currentUserEmail', email);
      await _loadHistory();
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> register(String email, String password) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool userExists = prefs.containsKey('account_$email');
    if (!userExists) {
      await prefs.setString('account_$email', password);
      _isLoggedIn = true;
      _currentUserEmail = email;
      _userName = null;
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('currentUserEmail', email);
      await _loadHistory();
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _isLoggedIn = false;
    _currentUserEmail = null;
    _userName = null;
    _history.clear();
    await prefs.setBool('isLoggedIn', false);
    await prefs.remove('currentUserEmail');
    notifyListeners();
  }

  void toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);
  }

  Future<void> _loadTheme() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    notifyListeners();
  }

  Future<void> _initConnectivity() async {
    late ConnectivityResult result;
    try {
      final List<ConnectivityResult> results = await _connectivity.checkConnectivity();
      result = results.isNotEmpty ? results.first : ConnectivityResult.none;
    } catch (e) {
      result = ConnectivityResult.none;
    }
    _updateConnectionStatus([result]);
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    bool hasConnection = !results.contains(ConnectivityResult.none);
    if (_isConnected != hasConnection) {
      _isConnected = hasConnection;
      notifyListeners();
    }
  }

  Future<void> _loadHistory() async {
    if (_currentUserEmail == null) return;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? savedHistory = prefs.getStringList('history_$_currentUserEmail');
    if (savedHistory != null) {
      _history = savedHistory.map((e) => RouteHistory.fromJson(e)).toList();
    } else {
      _history = [];
    }
    notifyListeners();
  }

  Future<void> addHistory(RouteHistory item) async {
    _history.insert(0, item);
    notifyListeners();
    await _saveHistory();
  }

  Future<void> removeHistory(String id) async {
    _history.removeWhere((item) => item.id == id);
    notifyListeners();
    await _saveHistory();
  }

  Future<void> clearHistory() async {
    _history.clear();
    notifyListeners();
    await _saveHistory();
  }

  Future<void> _saveHistory() async {
    if (_currentUserEmail == null) return;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> stringList = _history.map((e) => e.toJson()).toList();
    await prefs.setStringList('history_$_currentUserEmail', stringList);
  }
}
