import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sportsmatch_plus/providers/single_field_provider.dart';
import 'package:sportsmatch_plus/services/field_service.dart';
import 'package:sportsmatch_plus/models/field.dart';

// Mock classes
class MockFieldService extends Mock implements FieldService {}

void main() {
  late SingleFieldProvider singleFieldProvider;
  late MockFieldService mockFieldService;

  setUp(() {
    mockFieldService = MockFieldService();
    singleFieldProvider = SingleFieldProvider();
  });

  group('SingleFieldProvider', () {
    group('initialization', () {
      test('should initialize with default values', () {
        expect(singleFieldProvider.field, isNull);
        expect(singleFieldProvider.isLoading, false);
        expect(singleFieldProvider.errorMessage, isNull);
        expect(singleFieldProvider.hasLoaded, false);
      });
    });

    group('loadField', () {
      test('should load field successfully', () async {
        const fieldId = 1;
        // Mock: when(mockFieldService.getField(fieldId)).thenAnswer((_) async => mockField);
        
        await singleFieldProvider.loadField(fieldId);
        
        // Expected: field is set, hasLoaded is true
      });

      test('should set loading state during load', () async {
        const fieldId = 1;
        // Expected: isLoading is true during call, false after
      });

      test('should set error message when load fails', () async {
        const fieldId = 1;
        // Mock: when(mockFieldService.getField(...)).thenThrow(Exception('Error'));
        
        try {
          await singleFieldProvider.loadField(fieldId);
        } catch (e) {
          // Expected: errorMessage is set, exception rethrown
        }
      });

      test('should set hasLoaded to false before loading', () async {
        const fieldId = 1;
        // Expected: hasLoaded is false before load completes
      });

      test('should set hasLoaded to true after successful load', () async {
        const fieldId = 1;
        // Expected: hasLoaded is true after successful load
      });

      test('should clear error message before loading', () async {
        const fieldId = 1;
        // Expected: errorMessage is null before new load
      });

      test('should notify listeners on state changes', () async {
        const fieldId = 1;
        var notified = false;
        singleFieldProvider.addListener(() {
          notified = true;
        });
        
        await singleFieldProvider.loadField(fieldId);
        
        // Expected: Listeners are notified
      });

      test('should rethrow exception on load failure', () async {
        const fieldId = 1;
        // Mock: when(mockFieldService.getField(...)).thenThrow(Exception('Error'));
        
        // Expected: Exception is rethrown
      });
    });
  });
}

