import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../models/models.dart';
import '../services/api_client.dart';
import '../services/location_service.dart';

enum PositionSource { none, gps, demo }

/// État global de l'application : serveur, position de l'utilisateur, commerçant connecté.
class AppSession extends ChangeNotifier {
  AppSession({
    required SharedPreferences prefs,
    ApiClient Function(String baseUrl)? apiFactory,
    this.locationService = const LocationService(),
  }) : _prefs = prefs,
       _apiFactory = apiFactory ?? ((url) => ApiClient(baseUrl: url)) {
    _apiUrl = prefs.getString(_kApiUrl) ?? defaultApiUrl();
    _useDemoPosition = prefs.getBool(_kDemo) ?? false;
    _api = _apiFactory(_apiUrl);
  }

  static const _kApiUrl = 'api_url';
  static const _kDemo = 'use_demo_position';

  final SharedPreferences _prefs;
  final ApiClient Function(String) _apiFactory;
  final LocationService locationService;

  late String _apiUrl;
  late ApiClient _api;
  late bool _useDemoPosition;

  GeoPoint? _position;
  PositionSource _source = PositionSource.none;
  String? _positionError;
  bool _locating = false;

  AppUser? _user;

  String get apiUrl => _apiUrl;
  ApiClient get api => _api;
  bool get useDemoPosition => _useDemoPosition;

  GeoPoint? get position => _position;
  PositionSource get positionSource => _source;
  String? get positionError => _positionError;
  bool get locating => _locating;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;

  Future<void> setApiUrl(String url) async {
    final clean = url.trim();
    if (clean.isEmpty || clean == _apiUrl) return;
    _apiUrl = clean;
    final token = _api.token;
    _api = _apiFactory(clean)..token = token;
    await _prefs.setString(_kApiUrl, clean);
    notifyListeners();
  }

  Future<void> setUseDemoPosition(bool value) async {
    _useDemoPosition = value;
    await _prefs.setBool(_kDemo, value);
    await locate();
  }

  /// Met à jour la position : GPS, ou position de démonstration si demandé ou si le GPS échoue.
  Future<void> locate() async {
    if (_useDemoPosition) {
      _setPosition(demoPosition, PositionSource.demo, null);
      return;
    }
    _locating = true;
    notifyListeners();
    try {
      _setPosition(await locationService.current(), PositionSource.gps, null);
    } catch (e) {
      _setPosition(
        demoPosition,
        PositionSource.demo,
        '${e is LocationUnavailable ? e.message : 'Position GPS indisponible.'} '
        'Position de démonstration utilisée.',
      );
    }
  }

  void _setPosition(GeoPoint p, PositionSource source, String? error) {
    _position = p;
    _source = source;
    _positionError = error;
    _locating = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final (token, user) = await _api.login(email, password);
    _api.token = token;
    _user = user;
    notifyListeners();
  }

  void logout() {
    _api.token = null;
    _user = null;
    notifyListeners();
  }
}

/// Rend [AppSession] accessible dans l'arbre de widgets.
class SessionScope extends InheritedNotifier<AppSession> {
  const SessionScope({
    super.key,
    required AppSession session,
    required super.child,
  }) : super(notifier: session);

  static AppSession of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SessionScope>()!.notifier!;

  /// Lecture sans abonnement (dans les callbacks).
  static AppSession read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SessionScope>()!.notifier!;
}
