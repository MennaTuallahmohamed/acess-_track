/// Unwraps `{ success: true, data: ... }` from the mobile API.
T? unwrapData<T>(Object? json, T Function(Object? e) parse) {
  if (json is! Map) return null;
  final m = Map<String, dynamic>.from(json);
  if (m['success'] != true) return null;
  return parse(m['data']);
}

Map<String, dynamic>? unwrapMap(Object? json) {
  if (json is! Map) return null;
  final m = Map<String, dynamic>.from(json);
  if (m['success'] != true) return null;
  final d = m['data'];
  if (d is Map) return Map<String, dynamic>.from(d);
  return null;
}

List<dynamic>? unwrapList(Object? json) {
  if (json is! Map) return null;
  final m = Map<String, dynamic>.from(json);
  if (m['success'] != true) return null;
  final d = m['data'];
  if (d is List) return d;
  return null;
}

String? errorMessage(Object? json) {
  if (json is! Map) return null;
  final m = Map<String, dynamic>.from(json);
  if (m['success'] == true) return null;
  return m['message']?.toString() ?? 'Request failed';
}
