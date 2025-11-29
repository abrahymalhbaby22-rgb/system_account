import 'package:get/get.dart';
import '../models/product_model.dart';
import '../services/database_service.dart';

class ProductController extends GetxController {
  final DatabaseService _db = DatabaseService();
  
  final RxList<Product> products = <Product>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadProducts();
  }

  Future<void> loadProducts() async {
    try {
      isLoading.value = true;
      final allProducts = _db.getAllProducts();
      products.value = allProducts;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحميل المنتجات: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addProduct(Product product) async {
    try {
      isLoading.value = true;
      await _db.addProduct(product);
      await loadProducts();
      Get.snackbar('نجاح', 'تم إضافة المنتج بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل إضافة المنتج: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      isLoading.value = true;
      await _db.updateProduct(product);
      await loadProducts();
      Get.snackbar('نجاح', 'تم تحديث المنتج بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحديث المنتج: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      isLoading.value = true;
      await _db.deleteProduct(id);
      await loadProducts();
      Get.snackbar('نجاح', 'تم حذف المنتج بنجاح');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل حذف المنتج: $e');
    } finally {
      isLoading.value = false;
    }
  }

  List<Product> get filteredProducts {
    if (searchQuery.isEmpty) {
      return products;
    }
    return products
        .where((product) =>
            product.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
            (product.barcode?.contains(searchQuery.value) ?? false))
        .toList();
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  List<Product> get lowStockProducts {
    return products.where((p) => p.quantity <= p.minQuantity).toList();
  }

  double get totalInventoryValue {
    return products.fold(0, (sum, product) => sum + (product.costPrice * product.quantity));
  }

  Product? getProduct(String id) {
    return products.firstWhereOrNull((product) => product.id == id);
  }
}
