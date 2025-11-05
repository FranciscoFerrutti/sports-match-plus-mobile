import 'package:flutter_test/flutter_test.dart';
import 'package:sportsmatch_plus/providers/filter_provider.dart';

void main() {
  late FilterProvider filterProvider;

  setUp(() {
    filterProvider = FilterProvider();
  });

  group('FilterProvider', () {
    group('initialization', () {
      test('should initialize with default values', () {
        expect(filterProvider.selectedFilters['location'], isNull);
        expect(filterProvider.selectedFilters['level'], isNull);
        expect(filterProvider.selectedFilters['date'], isNull);
        expect(filterProvider.selectedFilters['timeSlot'], isNull);
        expect(filterProvider.selectedFilters['showOnlyClubs'], false);
      });
    });

    group('clear', () {
      test('should reset all filters to defaults', () {
        filterProvider.clear();
        expect(filterProvider.selectedFilters['location'], isNull);
        expect(filterProvider.selectedFilters['level'], isNull);
        expect(filterProvider.selectedFilters['date'], isNull);
        expect(filterProvider.selectedFilters['timeSlot'], isNull);
        expect(filterProvider.selectedFilters['showOnlyClubs'], false);
      });

      test('should notify listeners when cleared', () {
        var notified = false;
        filterProvider.addListener(() {
          notified = true;
        });
        filterProvider.clear();
        expect(notified, true);
      });
    });

    group('updateFilters', () {
      test('should update location filter', () {
        const location = 'Palermo';
        filterProvider.updateFilters(location: location);
        expect(filterProvider.selectedFilters['location'], location);
      });

      test('should update level filter', () {
        const level = 'Beginner';
        filterProvider.updateFilters(level: level);
        expect(filterProvider.selectedFilters['level'], level);
      });

      test('should update date filter', () {
        const date = '2023-12-01';
        filterProvider.updateFilters(date: date);
        expect(filterProvider.selectedFilters['date'], date);
      });

      test('should update timeSlot filter', () {
        const timeSlot = '10:00';
        filterProvider.updateFilters(timeSlot: timeSlot);
        expect(filterProvider.selectedFilters['timeSlot'], timeSlot);
      });

      test('should update showOnlyClubs filter', () {
        filterProvider.updateFilters(showOnlyClubs: true);
        expect(filterProvider.selectedFilters['showOnlyClubs'], true);
      });

      test('should update multiple filters at once', () {
        const location = 'Palermo';
        const date = '2023-12-01';
        filterProvider.updateFilters(location: location, date: date);
        expect(filterProvider.selectedFilters['location'], location);
        expect(filterProvider.selectedFilters['date'], date);
      });

      test('should preserve existing filters when updating single filter', () {
        const location = 'Palermo';
        const date = '2023-12-01';
        filterProvider.updateFilters(location: location);
        filterProvider.updateFilters(date: date);
        expect(filterProvider.selectedFilters['location'], location);
        expect(filterProvider.selectedFilters['date'], date);
      });

      test('should notify listeners on filter update', () {
        var notified = false;
        filterProvider.addListener(() {
          notified = true;
        });
        filterProvider.updateFilters(location: 'Palermo');
        expect(notified, true);
      });

      test('should handle null values (preserve existing)', () {
        const location = 'Palermo';
        filterProvider.updateFilters(location: location);
        filterProvider.updateFilters(location: null);
        expect(filterProvider.selectedFilters['location'], location);
      });

      test('should handle showOnlyClubs with null (no change)', () {
        filterProvider.updateFilters(showOnlyClubs: true);
        filterProvider.updateFilters(showOnlyClubs: null);
        expect(filterProvider.selectedFilters['showOnlyClubs'], true);
      });
    });

    group('selectedFilters', () {
      test('should return current filter state', () {
        filterProvider.updateFilters(
          location: 'Palermo',
          date: '2023-12-01',
          showOnlyClubs: true,
        );
        final filters = filterProvider.selectedFilters;
        expect(filters['location'], 'Palermo');
        expect(filters['date'], '2023-12-01');
        expect(filters['showOnlyClubs'], true);
      });
    });
  });
}

