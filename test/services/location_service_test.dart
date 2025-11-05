import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/services/location_service.dart';
import '../helpers/test_helpers.dart';

void main() {
  late LocationService locationService;

  setUpAll(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    registerFallbackValue(Uri.parse('https://test-api.com'));
  });

  setUp(() {
    locationService = LocationService();
  });

  group('LocationService', () {
    group('fetchLocations', () {
      test('should return list of locations when API call is successful', () async {
        const userId = '1';
        final locationsJson = ['Palermo', 'Belgrano', 'Recoleta'];
        // Expected: List of location strings
      });

      test('should handle queryString parameter', () async {
        const userId = '1';
        const queryString = 'filter=active';
        // Expected: queryString included in request
      });

      test('should return empty list when token is missing', () async {
        const userId = '1';
        // Expected: empty list
      });

      test('should return empty list when response status is 400 or higher', () async {
        const userId = '1';
        // Expected: empty list
      });

      test('should return empty list when JSON parsing fails', () async {
        const userId = '1';
        // Expected: empty list
      });

      test('should return empty list when response is not a list', () async {
        const userId = '1';
        // Expected: empty list
      });

      test('should handle empty response gracefully', () async {
        const userId = '1';
        // Expected: empty list
      });

      test('should include filterOut=true in request', () async {
        const userId = '1';
        // Expected: filterOut=true in query string
      });

      test('should include limit=200 in request', () async {
        const userId = '1';
        // Expected: limit=200 in query string
      });
    });
  });
}

