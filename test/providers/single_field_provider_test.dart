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
    singleFieldProvider = SingleFieldProvider(fieldService: mockFieldService);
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
        final mockField = Field(
          id: fieldId,
          name: 'Field 1',
          cost: 100.0,
          capacity: 10,
          clubId: 1,
          slotDuration: 60,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        when(() => mockFieldService.getField(fieldId))
            .thenAnswer((_) async => mockField);
        
        await singleFieldProvider.loadField(fieldId);
        
        expect(singleFieldProvider.field, mockField);
        expect(singleFieldProvider.hasLoaded, true);
        expect(singleFieldProvider.isLoading, false);
      });

      test('should set error message when load fails', () async {
        const fieldId = 1;
        
        when(() => mockFieldService.getField(fieldId))
            .thenThrow(Exception('Error'));
        
        expect(() => singleFieldProvider.loadField(fieldId), throwsException);
        expect(singleFieldProvider.errorMessage, 'Error al obtener el campo');
      });
    });
  });
}
