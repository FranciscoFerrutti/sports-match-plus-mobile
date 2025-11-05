import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

/// Helper class to mock HTTP responses
class MockHttpClient extends Mock implements http.Client {}

void registerHttpFallbacks() {
  registerFallbackValue(Uri.parse('https://fallback.test'));
  registerFallbackValue(http.Request('GET', Uri.parse('https://fallback.test')));
  registerFallbackValue(<String, String>{});
}

/// Helper function to create a successful HTTP response
http.Response createSuccessResponse(
  String body, {
  int statusCode = 200,
  Map<String, String>? headers,
}) {
  return http.Response(
    body,
    statusCode,
    headers: headers ?? {},
  );
}

/// Helper function to create an error HTTP response
http.Response createErrorResponse(
  String body, {
  int statusCode = 400,
  Map<String, String>? headers,
}) {
  return http.Response(
    body,
    statusCode,
    headers: headers ?? {},
  );
}

/// Helper function to create a JSON response
http.Response createJsonResponse(
  Map<String, dynamic> json, {
  int statusCode = 200,
  Map<String, String>? headers,
}) {
  return createSuccessResponse(
    jsonEncode(json),
    statusCode: statusCode,
    headers: headers,
  );
}

/// Helper function to create a JSON list response
http.Response createJsonListResponse(
  List<dynamic> jsonList, {
  int statusCode = 200,
  Map<String, String>? headers,
}) {
  return createSuccessResponse(
    jsonEncode(jsonList),
    statusCode: statusCode,
    headers: headers,
  );
}

/// Helper function to create a streamed response
Future<http.StreamedResponse> createStreamedResponse(
  String body, {
  int statusCode = 200,
  Map<String, String>? headers,
}) async {
  final stream = Stream.value(utf8.encode(body));
  return http.StreamedResponse(
    stream,
    statusCode,
    headers: headers ?? {},
  );
}

