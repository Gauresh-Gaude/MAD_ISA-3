import 'package:flutter/foundation.dart';

class CartItem {
  final String title;
  final String imageUrl;
  final double price;
  int quantity;

  CartItem({required this.title, required this.imageUrl, required this.price, this.quantity = 1});
}

class CartManager extends ChangeNotifier {
  static final CartManager instance = CartManager._internal();
  CartManager._internal();

  final List<CartItem> _items = [];
  List<CartItem> get items => _items;

  void addItem(String title, String imageUrl, double price, int quantity) {
    int index = _items.indexWhere((element) => element.title == title);
    if (index != -1) {
      _items[index].quantity += quantity;
    } else {
      _items.add(CartItem(title: title, imageUrl: imageUrl, price: price, quantity: quantity));
    }
    notifyListeners();
  }

  void incrementQuantity(int index) {
    _items[index].quantity++;
    notifyListeners();
  }

  void decrementQuantity(int index) {
    if (_items[index].quantity > 1) {
      _items[index].quantity--;
    } else {
      _items.removeAt(index);
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  double get subtotal {
    return _items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }

  double get tax => subtotal * 0.1;

  double get total => subtotal + tax;
}
