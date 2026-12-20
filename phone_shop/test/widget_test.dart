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
import 'package:phone_shop/controller/stock_transaction_controller.dart';
import 'package:phone_shop/core/network/api_client.dart';
import 'package:phone_shop/model/paginated_response.dart';
import 'package:phone_shop/model/product_model.dart';
import 'package:phone_shop/model/stock_transaction_model.dart';
import 'package:phone_shop/model/user_model.dart';
import 'package:phone_shop/screen/home_screen.dart';
import 'package:phone_shop/screen/login_screen.dart';
import 'package:phone_shop/screen/product_form_screen.dart';
import 'package:phone_shop/service/auth_service.dart';
import 'package:phone_shop/service/category_service.dart';
import 'package:phone_shop/service/product_service.dart';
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
    Get.testMode = true;
    Get.reset();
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

      await tester.pumpWidget(
        const GetMaterialApp(
          home: HomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Shop Staff'), findsOneWidget);
      expect(find.text('STAFF'), findsNWidgets(2));

      // Switch to Products tab as staff: Add Product FAB should NOT appear
      await tester.tap(find.text('Products').last);
      await tester.pumpAndSettle();
      expect(find.text('iPhone 16'), findsOneWidget);
      expect(find.text('Add Product'), findsNothing);

      // Switch role to admin: Add Product FAB SHOULD appear
      authController.currentUser.value = const UserModel(
        id: 1,
        name: 'Shop Admin',
        email: 'admin@gmail.com',
        role: 'admin',
      );
      await tester.pumpAndSettle();
      expect(find.text('Add Product'), findsOneWidget);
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
  });
}
