import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartfinance_mobile_app/core/domain/result/result.dart';
import 'package:smartfinance_mobile_app/core/theme/app_theme.dart';
import 'package:smartfinance_mobile_app/core/infrastructure/network/paginated_response.dart';
import 'package:smartfinance_mobile_app/features/catalog/domain/entities/vehicle.dart';
import 'package:smartfinance_mobile_app/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:smartfinance_mobile_app/features/catalog/domain/value_objects/catalog_value_objects.dart';
import 'package:smartfinance_mobile_app/features/catalog/presentation/pages/catalog_page.dart';
import 'package:smartfinance_mobile_app/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:smartfinance_mobile_app/features/projections/domain/entities/depreciation_entities.dart';
import 'package:smartfinance_mobile_app/features/projections/domain/repositories/projections_repository.dart';

class _FakeCatalogRepository implements CatalogRepository {
  final _vehicles = [
    Vehicle(
      id: 'v-1',
      userId: 'dealer-1',
      financialEntityId: 'bank-1',
      brand: 'Toyota',
      model: 'Corolla',
      manufactureYear: 2025,
      condition: VehicleCondition.newVehicle,
      priceAmount: 24500,
      currency: 'USD',
      status: VehicleStatus.active,
      images: const [],
      inspectionVerified: true,
      transmission: 'CVT',
      mileage: 0,
      createdAt: DateTime.utc(2026, 1, 1),
    ),
    Vehicle(
      id: 'v-2',
      userId: 'dealer-2',
      financialEntityId: 'bank-1',
      brand: 'Mazda',
      model: 'CX-5',
      manufactureYear: 2024,
      condition: VehicleCondition.used,
      priceAmount: 28900,
      currency: 'USD',
      status: VehicleStatus.active,
      images: const [],
      inspectionVerified: false,
      transmission: 'Automatic',
      mileage: 12000,
      createdAt: DateTime.utc(2026, 1, 2),
    ),
  ];

  @override
  Future<Result<List<String>>> getBrands() async =>
      const Success(['Toyota', 'Mazda']);

  @override
  Future<Result<Vehicle>> getVehicleById(String vehicleId) async =>
      Success(_vehicles.firstWhere((v) => v.id == vehicleId));

  @override
  Future<Result<PaginatedResponse<Vehicle>>> getVehicles(
    VehicleFilter filter,
  ) async {
    final filtered = filter.brand == null
        ? _vehicles
        : _vehicles.where((v) => v.brand == filter.brand).toList();
    return Success(
      PaginatedResponse(
        content: filtered,
        pageNumber: 0,
        pageSize: 10,
        totalElements: filtered.length,
        totalPages: 1,
        isFirst: true,
        isLast: true,
      ),
    );
  }
}

class _FakeProjectionsRepository implements ProjectionsRepository {
  @override
  Future<Result<DepreciationProjection>> calculateProjection(
    CalculateDepreciationCommand command,
  ) {
    throw UnimplementedError();
  }

  @override
  Future<Result<void>> deleteProjection(String id) {
    throw UnimplementedError();
  }

  @override
  Future<Result<PaginatedResponse<DepreciationProjection>>> getMyProjections({
    int page = 0,
    int size = 10,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Result<DepreciationProjection>> getProjectionById(String id) {
    throw UnimplementedError();
  }

  @override
  Future<Result<VehicleDepreciationSummary>> getPublicVehicleDepreciation(
    String vehicleId,
  ) async {
    return Success(
      VehicleDepreciationSummary(
        vehicleId: vehicleId,
        available: true,
        currency: 'USD',
        initialVehiclePriceAmount: 24500,
        annualDepreciationRate: 11.5,
        projectedValue3YearsAmount: 17000,
      ),
    );
  }
}

void main() {
  group('Catalog Presentation Widget Tests', () {
    testWidgets('CatalogPage renders vehicles, filters by brand, and toggles compare', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            catalogRepositoryProvider.overrideWithValue(_FakeCatalogRepository()),
            projectionsRepositoryProvider
                .overrideWithValue(_FakeProjectionsRepository()),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const CatalogPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Toyota Corolla'), findsOneWidget);
      expect(find.text('Verified · 0 km'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Mazda CX-5'),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Mazda CX-5'), findsOneWidget);

      // Select both vehicles for comparison
      final toggle1 = find.byKey(const ValueKey('compare_toggle_v-1'));
      await tester.ensureVisible(toggle1);
      await tester.tap(toggle1);
      await tester.pumpAndSettle();

      final toggle2 = find.byKey(const ValueKey('compare_toggle_v-2'));
      await tester.scrollUntilVisible(
        toggle2,
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(toggle2);
      await tester.tap(toggle2);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('open_compare_button')), findsOneWidget);
      expect(find.text('Compare (2)'), findsOneWidget);

      // Filter by Toyota via minimalist filter sheet
      await tester.tap(find.byKey(const ValueKey('catalog_filter_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Toyota'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('apply_filters_button')));
      await tester.pumpAndSettle();

      expect(find.text('Toyota Corolla'), findsOneWidget);
      expect(find.text('Mazda CX-5'), findsNothing);
    });
  });
}
