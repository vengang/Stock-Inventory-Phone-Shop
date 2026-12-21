import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:phone_shop/controller/auth_controller.dart';
import 'package:phone_shop/controller/category_controller.dart';
import 'package:phone_shop/controller/home_controller.dart';
import 'package:phone_shop/controller/product_controller.dart';
import 'package:phone_shop/controller/report_controller.dart';
import 'package:phone_shop/controller/stock_transaction_controller.dart';
import 'package:phone_shop/core/network/api_client.dart';
import 'package:phone_shop/model/paginated_response.dart';
import 'package:phone_shop/model/product_model.dart';
import 'package:phone_shop/model/stock_transaction_model.dart';
import 'package:phone_shop/model/user_model.dart';
import 'package:phone_shop/screen/home_screen.dart';
import 'package:phone_shop/screen/login_screen.dart';
import 'package:phone_shop/screen/low_stock_alerts_screen.dart';
import 'package:phone_shop/screen/product_form_screen.dart';
import 'package:phone_shop/service/auth_service.dart';
import 'package:phone_shop/service/category_service.dart';
import 'package:phone_shop/service/product_service.dart';
import 'package:phone_shop/service/report_service.dart';
import 'package:phone_shop/service/stock_transaction_service.dart';
import 'package:phone_shop/widget/product_image.dart';

ApiClient _createMockApiClient() {
  final mockClient = MockClient((request) async {
    if (request.url.path == '/api/products') {
      return http.Response(
        jsonEncode({
          'current_page': 1,
          'last_page': 1,
          'per_page': 10,
          'total': 2,
          'data': [
            {
              'id': 1,
              'category_id': 1,
              'name': 'iPhone 16',
              'brand': 'Apple',
              'model': 'iPhone 16',
              'sku': 'PH-APL-001',
              'price': '799.00',
              'img_url': 'https://example.com/iphone16.png',
              'quantity': 10,
            },
            {
              'id': 2,
              'category_id': 1,
              'name': 'Galaxy S25',
              'brand': 'Samsung',
              'model': 'Galaxy S25',
              'sku': 'PH-SAM-001',
              'price': '899.00',
              'quantity': 3,
            },
          ],
        }),
        200,
      );
    }
    if (request.url.path == '/api/products/low-stock') {
      return http.Response(
        jsonEncode({
          'threshold': 5,
          'total_count': 2,
          'out_of_stock_count': 1,
          'low_stock_count': 1,
          'data': [
            {
              'id': 3,
              'category_id': 1,
              'name': 'Pixel 9',
              'brand': 'Google',
              'model': 'G9',
              'sku': 'PH-GOG-009',
              'price': '699.00',
              'quantity': 0,
            },
            {
              'id': 2,
              'category_id': 1,
              'name': 'Galaxy S25',
              'brand': 'Samsung',
              'model': 'Galaxy S25',
              'sku': 'PH-SAM-001',
              'price': '899.00',
              'quantity': 3,
            },
          ],
        }),
        200,
      );
    }
    if (request.url.path == '/api/reports/stock') {
      final period = request.url.queryParameters['period'] ?? 'daily';
      return http.Response(
        jsonEncode({
          'period': period,
          'label': period == 'yearly'
              ? '2026'
              : period == 'monthly'
                  ? 'December 2026'
                  : '2026-12-21',
          'start_date': '2026-12-01',
          'end_date': '2026-12-31',
          'threshold': 5,
          'summary': {
            'total_transactions': period == 'yearly' ? 12 : (period == 'monthly' ? 5 : 2),
            'stock_in_count': 1,
            'stock_out_count': 1,
            'total_in_quantity': 10,
            'total_out_quantity': 4,
            'net_quantity': 6,
            'stock_in_value': 7990.0,
            'stock_out_value': 3596.0,
            'low_stock_count': 1,
            'out_of_stock_count': 1,
          },
          'breakdown': [
            {
              'key': 'k1',
              'label': period == 'yearly' ? 'Dec' : '21 Dec',
              'transactions_count': 2,
              'in_quantity': 10,
              'out_quantity': 4,
              'net_quantity': 6,
              'in_value': 7990.0,
              'out_value': 3596.0,
            },
          ],
          'top_products': [],
          'transactions': [],
        }),
        200,
      );
    }
    if (request.url.path == '/api/categories') {
      return http.Response(
        jsonEncode({
          'current_page': 1,
          'last_page': 1,
          'per_page': 10,
          'total': 1,
          'data': [
            {
              'id': 1,
              'name': 'Smartphones',
              'description': 'Mobile smartphones',
              'products_count': 2,
            },
          ],
        }),
        200,
      );
    }
    if (request.url.path == '/api/stock-transactions') {
      return http.Response(
        jsonEncode({
          'current_page': 1,
          'last_page': 1,
          'per_page': 10,
          'total': 1,
          'data': [
            {
              'id': 1,
              'product_id': 1,
              'created_by': 1,
              'type': 'IN',
              'quantity': 10,
              'note': 'Initial stock',
              'product': {
                'id': 1,
                'category_id': 1,
                'name': 'iPhone 16',
                'brand': 'Apple',
                'model': 'iPhone 16',
                'sku': 'PH-APL-001',
                'price': '799.00',
                'quantity': 10,
              },
              'creator': {
                'id': 1,
                'name': 'Shop Admin',
                'email': 'admin@gmail.com',
                'role': 'admin',
              },
            },
          ],
        }),
        200,
      );
    }
    return http.Response('{"message":"Not found"}', 404);
  });

  return ApiClient(
    client: mockClient,
    tokenProvider: () async => 'test-token',
  );
}

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
  });

  group('Model parsing', () {
    test('parses ProductModel with string price and nested category', () {
      final json = {
        'id': 1,
        'category_id': 2,
        'name': 'iPhone 16',
        'brand': 'Apple',
        'model': 'iPhone 16',
        'sku': 'PH-APL-001',
        'price': '799.00',
        'img_url': 'https://example.com/iphone16.png',
        'quantity': 10,
        'description': 'Apple iPhone 16',
        'category': {
          'id': 2,
          'name': 'Smartphones',
          'description': 'Mobile smartphones',
        },
      };

      final product = ProductModel.fromJson(json);
      expect(product.id, 1);
      expect(product.price, 799.0);
      expect(product.imgUrl, 'https://example.com/iphone16.png');
      expect(product.quantity, 10);
      expect(product.category?.name, 'Smartphones');
      expect(product.isLowStock, false);
      expect(product.isOutOfStock, false);
    });

    test('parses PaginatedResponse<StockTransactionModel>', () {
      final json = {
        'current_page': 1,
        'last_page': 2,
        'per_page': 10,
        'total': 12,
        'data': [
          {
            'id': 5,
            'product_id': 1,
            'created_by': 1,
            'type': 'IN',
            'quantity': 4,
            'note': 'Restock',
            'product': {
              'id': 1,
              'category_id': 1,
              'name': 'Galaxy S25',
              'brand': 'Samsung',
              'model': 'Galaxy S25',
              'sku': 'PH-SAM-001',
              'price': 899,
              'quantity': 12,
            },
            'creator': {
              'id': 1,
              'name': 'Shop Admin',
              'email': 'admin@gmail.com',
              'role': 'admin',
            },
          },
        ],
      };

      final page = PaginatedResponse.fromJson(
        json,
        StockTransactionModel.fromJson,
      );
      expect(page.hasMore, true);
      expect(page.total, 12);
      expect(page.data.single.isStockIn, true);
      expect(page.data.single.creator?.isAdmin, true);
      expect(page.data.single.product?.sku, 'PH-SAM-001');
    });
  });

  group('ProductController with mocked API', () {
    test('loads products and filters by search query', () async {
      final apiClient = _createMockApiClient();
      final controller = ProductController(ProductService(apiClient));

      await controller.fetchProducts(refresh: true);
      expect(controller.products.length, 2);
      expect(controller.lowStockCount, 1);

      controller.searchQuery.value = 'samsung';
      expect(controller.filteredProducts.length, 1);
      expect(controller.filteredProducts.first.sku, 'PH-SAM-001');

      controller.applyLocalStockDelta(2, 'IN', 5);
      expect(controller.products[1].quantity, 8);
    });
  });

  group('Screens & GetX UI', () {
    testWidgets('LoginScreen validates empty email and password', (
      tester,
    ) async {
      final apiClient = _createMockApiClient();
      Get.put<AuthController>(AuthController(AuthService(apiClient)));

      await tester.pumpWidget(
        const GetMaterialApp(
          home: LoginScreen(),
        ),
      );

      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pump();

      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('HomeScreen enforces staff vs admin UI permissions', (
      tester,
    ) async {
      final apiClient = _createMockApiClient();
      final authController = Get.put<AuthController>(
        AuthController(AuthService(apiClient)),
      );
      authController.currentUser.value = const UserModel(
        id: 2,
        name: 'Shop Staff',
        email: 'staff@phoneshop.com',
        role: 'staff',
      );

      Get.put<HomeController>(HomeController());
      Get.put<CategoryController>(
        CategoryController(CategoryService(apiClient)),
      );
      Get.put<ProductController>(
        ProductController(ProductService(apiClient)),
      );
      Get.put<StockTransactionController>(
        StockTransactionController(
          StockTransactionService(apiClient),
          ProductService(apiClient),
        ),
      );
      Get.put<ReportController>(
        ReportController(ReportService(apiClient)),
      );

      await tester.pumpWidget(
        const GetMaterialApp(
          home: HomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Shop Staff'), findsOneWidget);
      expect(find.text('STAFF'), findsNWidgets(2));
      expect(find.text('Low Stock Alert (2)'), findsOneWidget);

      // Switch to Products tab as staff: Add Product FAB should NOT appear
      await tester.tap(find.text('Products').last);
      await tester.pumpAndSettle();
      expect(find.text('iPhone 16'), findsOneWidget);
      expect(find.byTooltip('Add Product'), findsNothing);

      // Switch to Reports tab and verify Daily / Monthly / Yearly switching
      await tester.tap(find.text('Reports').last);
      await tester.pumpAndSettle();
      expect(find.text('Daily'), findsOneWidget);
      expect(find.text('Monthly'), findsOneWidget);
      expect(find.text('Yearly'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Hourly Breakdown'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Hourly Breakdown'), findsOneWidget);

      await tester.tap(find.text('Monthly'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Daily Breakdown'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Daily Breakdown'), findsOneWidget);

      await tester.tap(find.text('Yearly'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Monthly Breakdown'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Monthly Breakdown'), findsOneWidget);

      // Back to Products tab as admin: Add Product FAB SHOULD appear
      await tester.tap(find.text('Products').last);
      authController.currentUser.value = const UserModel(
        id: 1,
        name: 'Shop Admin',
        email: 'admin@gmail.com',
        role: 'admin',
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Add Product'), findsOneWidget);
    });

    testWidgets('LowStockAlertsScreen displays out and low stock products', (
      tester,
    ) async {
      final apiClient = _createMockApiClient();
      final productController = Get.put<ProductController>(
        ProductController(ProductService(apiClient)),
      );
      await productController.fetchLowStockProducts();

      await tester.pumpWidget(
        const GetMaterialApp(home: LowStockAlertsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Low Stock Alerts'), findsOneWidget);
      expect(find.text('Pixel 9'), findsOneWidget);
      expect(find.text('Galaxy S25'), findsOneWidget);
      expect(find.text('Restock'), findsNWidgets(2));
    });

    test('ProductService sends img_url when creating and updating product', () async {
      final capturedBodies = <Map<String, dynamic>>[];
      final mockClient = MockClient((request) async {
        capturedBodies.add(
          Map<String, dynamic>.from(jsonDecode(request.body) as Map),
        );
        return http.Response(
          jsonEncode({
            'message': 'ok',
            'data': {
              'id': 9,
              'category_id': 1,
              'name': 'Pixel 9',
              'brand': 'Google',
              'model': 'Pixel 9',
              'sku': 'PH-GOG-009',
              'price': '699.00',
              'img_url': 'https://example.com/pixel9.jpg',
              'quantity': 0,
            },
          }),
          request.method == 'POST' ? 201 : 200,
        );
      });

      final service = ProductService(
        ApiClient(client: mockClient, tokenProvider: () async => 'test-token'),
      );

      final created = await service.createProduct(
        categoryId: 1,
        name: 'Pixel 9',
        brand: 'Google',
        model: 'Pixel 9',
        sku: 'PH-GOG-009',
        price: 699,
        imgUrl: ' https://example.com/pixel9.jpg ',
      );
      expect(created.imgUrl, 'https://example.com/pixel9.jpg');
      expect(capturedBodies.first['img_url'], 'https://example.com/pixel9.jpg');

      await service.updateProduct(
        id: 9,
        categoryId: 1,
        name: 'Pixel 9',
        brand: 'Google',
        model: 'Pixel 9',
        sku: 'PH-GOG-009',
        price: 699,
        imgUrl: '',
      );
      expect(capturedBodies.last['img_url'], isNull);
    });

    testWidgets('ProductFormScreen validates Image URL and submits img_url', (
      tester,
    ) async {
      expect(ProductImage.isValidHttpUrl('https://example.com/a.png'), true);
      expect(ProductImage.isValidHttpUrl('not-a-url'), false);

      Map<String, dynamic>? postedBody;
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/categories') {
          return http.Response(
            jsonEncode({
              'current_page': 1,
              'last_page': 1,
              'per_page': 10,
              'total': 1,
              'data': [
                {'id': 1, 'name': 'Smartphones', 'products_count': 0},
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/api/products' && request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'current_page': 1,
              'last_page': 1,
              'per_page': 10,
              'total': 0,
              'data': [],
            }),
            200,
          );
        }
        if (request.url.path == '/api/products' && request.method == 'POST') {
          postedBody = Map<String, dynamic>.from(jsonDecode(request.body) as Map);
          return http.Response(
            jsonEncode({
              'message': 'Product created successfully.',
              'data': {
                'id': 10,
                'category_id': 1,
                'name': 'Pixel 9',
                'brand': 'Google',
                'model': 'G9',
                'sku': 'PH-GOG-010',
                'price': '699.00',
                'img_url': postedBody!['img_url'],
                'quantity': 0,
              },
            }),
            201,
          );
        }
        return http.Response('{"message":"Not found"}', 404);
      });

      final apiClient = ApiClient(
        client: mockClient,
        tokenProvider: () async => 'test-token',
      );
      final categoryController = Get.put<CategoryController>(
        CategoryController(CategoryService(apiClient)),
      );
      await categoryController.fetchAllCategories();
      Get.put<ProductController>(
        ProductController(ProductService(apiClient)),
      );

      await tester.pumpWidget(
        const GetMaterialApp(home: ProductFormScreen()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Product Name'),
        'Pixel 9',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Brand'),
        'Google',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Model'),
        'G9',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'SKU'),
        'PH-GOG-010',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Price (\$)'),
        '699',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Image URL (Optional)'),
        'invalid-url',
      );

      await tester.ensureVisible(
        find.widgetWithText(ElevatedButton, 'Create Product'),
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Product'));
      await tester.pump();
      expect(find.text('Enter a valid http:// or https:// URL'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Image URL (Optional)'),
        'https://example.com/pixel9.png',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Product'));
      await tester.pumpAndSettle();

      expect(postedBody?['img_url'], 'https://example.com/pixel9.png');
    });

    testWidgets('ProductFormScreen pops back with true even when snackbar is open', (
      tester,
    ) async {
      Get.testMode = false;
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/categories') {
          return http.Response(
            jsonEncode({
              'current_page': 1,
              'last_page': 1,
              'per_page': 10,
              'total': 1,
              'data': [
                {'id': 1, 'name': 'Smartphones', 'products_count': 0},
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/api/products' && request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'current_page': 1,
              'last_page': 1,
              'per_page': 10,
              'total': 0,
              'data': [],
            }),
            200,
          );
        }
        if (request.url.path == '/api/products' && request.method == 'POST') {
          return http.Response(
            jsonEncode({
              'message': 'Product created successfully.',
              'data': {
                'id': 11,
                'category_id': 1,
                'name': 'Pixel 9a',
                'brand': 'Google',
                'model': 'G9a',
                'sku': 'PH-GOG-011',
                'price': '499.00',
                'quantity': 0,
              },
            }),
            201,
          );
        }
        return http.Response('{"message":"Not found"}', 404);
      });

      final apiClient = ApiClient(
        client: mockClient,
        tokenProvider: () async => 'test-token',
      );
      final categoryController = Get.put<CategoryController>(
        CategoryController(CategoryService(apiClient)),
      );
      await categoryController.fetchAllCategories();
      Get.put<ProductController>(
        ProductController(ProductService(apiClient)),
      );

      dynamic popResult;
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  popResult = await Get.to<dynamic>(
                    () => const ProductFormScreen(),
                  );
                },
                child: const Text('Open Form'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Form'));
      await tester.pumpAndSettle();
      expect(find.byType(ProductFormScreen), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Product Name'),
        'Pixel 9a',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Brand'),
        'Google',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Model'),
        'G9a',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'SKU'),
        'PH-GOG-011',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Price (\$)'),
        '499',
      );

      await tester.ensureVisible(
        find.widgetWithText(ElevatedButton, 'Create Product'),
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Product'));
      await tester.pumpAndSettle();

      expect(find.byType(ProductFormScreen), findsNothing);
      expect(find.text('Open Form'), findsOneWidget);
      expect(popResult, true);

      // Allow GetX snackbar auto-dismiss timer to complete cleanly.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });
  });
}
