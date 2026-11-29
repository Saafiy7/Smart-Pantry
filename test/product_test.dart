import 'package:flutter_test/flutter_test.dart';
import 'package:smart_pantry/models/product.dart';

void main() {
  Product productWithDaysLeft(int days) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return Product(
      id: 'product',
      name: 'Test product',
      category: 'Pantry',
      brand: 'Test',
      quantity: 1,
      unit: 'item',
      storageLocation: 'Pantry',
      expirationDate: today.add(Duration(days: days)),
    );
  }

  test('expired products are not classified as expiring or use soon', () {
    final product = productWithDaysLeft(-1);

    expect(product.isExpired, isTrue);
    expect(product.isExpiringSoon, isFalse);
    expect(product.isUseSoon, isFalse);
  });

  test('expiring soon covers today through three days', () {
    expect(productWithDaysLeft(0).isExpiringSoon, isTrue);
    expect(productWithDaysLeft(3).isExpiringSoon, isTrue);
    expect(productWithDaysLeft(4).isExpiringSoon, isFalse);
  });

  test('use soon covers four through seven days', () {
    expect(productWithDaysLeft(3).isUseSoon, isFalse);
    expect(productWithDaysLeft(4).isUseSoon, isTrue);
    expect(productWithDaysLeft(7).isUseSoon, isTrue);
    expect(productWithDaysLeft(8).isUseSoon, isFalse);
  });

  test('image URL survives a JSON round trip', () {
    final product = productWithDaysLeft(5).copyWith(
      imageUrl: 'https://example.com/product.jpg',
    );

    final restored = Product.fromJson(product.toJson());

    expect(restored.imageUrl, product.imageUrl);
  });
}
