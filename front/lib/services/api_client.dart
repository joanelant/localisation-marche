import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/models.dart';

/// Erreur renvoyée par l'API ({ error: { code, message } }) ou erreur réseau.
class ApiException implements Exception {
  const ApiException(this.message, {this.status, this.code});
  final String message;
  final int? status;
  final String? code;

  bool get isUnauthorized => status == 401;

  @override
  String toString() => message;
}

/// Client HTTP de l'API REST (back/).
class ApiClient {
  ApiClient({required this.baseUrl, http.Client? httpClient, this.token})
    : _http = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _http;

  /// Jeton JWT du commerçant connecté.
  String? token;

  static const _timeout = Duration(seconds: 12);

  Uri _uri(String path, [Map<String, Object?>? query]) {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final params = <String, String>{
      for (final e in (query ?? const {}).entries)
        if (e.value != null) e.key: '${e.value}',
    };
    return Uri.parse('$base$path')
        .replace(queryParameters: params.isEmpty ? null : params);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
  }) async {
    final request = http.Request(method, _uri(path, query));
    request.headers['accept'] = 'application/json';
    if (token != null) request.headers['authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _http.send(request).timeout(_timeout),
      );
    } catch (_) {
      throw ApiException(
        'Impossible de joindre le serveur ($baseUrl). Vérifiez que l’API est lancée '
        'et l’adresse dans les paramètres.',
      );
    }

    final text = utf8.decode(response.bodyBytes);
    final data = text.isEmpty ? null : jsonDecode(text);
    if (response.statusCode >= 400) {
      final error = data is Map ? data['error'] as Map? : null;
      throw ApiException(
        error?['message'] as String? ?? 'Erreur ${response.statusCode}',
        status: response.statusCode,
        code: error?['code'] as String?,
      );
    }
    return data;
  }

  // ---- Catalogue -----------------------------------------------------------

  Future<List<Category>> categories() async => [
    for (final j in await _send('GET', '/api/categories') as List)
      Category.fromJson(j as Map<String, dynamic>),
  ];

  Future<List<Product>> products({String? query, int? categoryId}) async => [
    for (final j in await _send(
      'GET',
      '/api/products',
      query: {'q': query, 'categoryId': categoryId},
    ) as List)
      Product.fromJson(j as Map<String, dynamic>),
  ];

  // ---- Commerces -----------------------------------------------------------

  Future<List<Shop>> shops({GeoPoint? from, ShopType? type}) async => [
    for (final j in await _send(
      'GET',
      '/api/shops',
      query: {'lat': from?.lat, 'lng': from?.lng, 'type': type?.name},
    ) as List)
      Shop.fromJson(j as Map<String, dynamic>),
  ];

  Future<ShopDetail> shop(int id, {GeoPoint? from}) async =>
      ShopDetail.fromJson(
        await _send(
          'GET',
          '/api/shops/$id',
          query: {'lat': from?.lat, 'lng': from?.lng},
        ) as Map<String, dynamic>,
      );

  // ---- Recherche -----------------------------------------------------------

  Future<SearchResult> search({
    required int productId,
    required int quantity,
    required GeoPoint from,
    double? radiusKm,
  }) async => SearchResult.fromJson(
    await _send(
      'GET',
      '/api/search',
      query: {
        'productId': productId,
        'quantity': quantity,
        'lat': from.lat,
        'lng': from.lng,
        'radiusKm': radiusKm,
      },
    ) as Map<String, dynamic>,
  );

  // ---- Commerçant ----------------------------------------------------------

  Future<(String, AppUser)> login(String email, String password) async {
    final j = await _send(
      'POST',
      '/api/auth/login',
      body: {'email': email, 'password': password},
    ) as Map<String, dynamic>;
    return (
      j['token'] as String,
      AppUser.fromJson(j['user'] as Map<String, dynamic>),
    );
  }

  Future<List<Shop>> myShops() async => [
    for (final j in await _send('GET', '/api/merchant/shops') as List)
      Shop.fromJson(j as Map<String, dynamic>),
  ];

  Future<List<StockItem>> shopStocks(int shopId) async {
    final j = await _send(
      'GET',
      '/api/merchant/shops/$shopId/stocks',
    ) as Map<String, dynamic>;
    return [
      for (final s in j['stocks'] as List)
        StockItem.fromJson(s as Map<String, dynamic>),
    ];
  }

  Future<StockItem> saveStock(
    int shopId,
    int productId, {
    required int quantity,
    required int price,
  }) async => StockItem.fromJson(
    await _send(
      'PUT',
      '/api/merchant/shops/$shopId/stocks/$productId',
      body: {'quantity': quantity, 'price': price},
    ) as Map<String, dynamic>,
  );

  /// Produits les plus recherchés (et recherches restées sans commerce suffisant).
  Future<List<({String productName, int searches, int unmet})>> stats() async =>
      [
        for (final j in await _send('GET', '/api/merchant/stats') as List)
          (
            productName: (j as Map<String, dynamic>)['productName'] as String,
            searches: (j['searches'] as num).toInt(),
            unmet: (j['unmetSearches'] as num).toInt(),
          ),
      ];

  Future<void> deleteStock(int shopId, int productId) =>
      _send('DELETE', '/api/merchant/shops/$shopId/stocks/$productId');
}
