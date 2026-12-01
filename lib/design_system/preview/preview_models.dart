import 'package:flutter/material.dart';
import '../app_theme.dart';

/// Active actor role inside the interactive UI/UX test preview.
enum PreviewUserRole {
  customer('Pengunjung'),
  cashier('Cashier Mode'),
  kitchen('Kitchen Mode');

  const PreviewUserRole(this.label);
  final String label;
}

/// Interactive preview state selector matching `MEMBER1_PLAN.md` Section 4.
enum PreviewViewState {
  normal('Normal'),
  loading('Loading'),
  empty('Kosong'),
  offline('Offline Banner'),
  error('Error');

  const PreviewViewState(this.label);
  final String label;
}

/// Interactive flow screens across Customer, Cashier, Kitchen, and Design System.
enum PreviewScreenTarget {
  splash('Splash'),
  qrEntry('QR & Masuk'),
  auth('Login Email'),
  landing('Dashboard Info'),
  menuCatalog('Menu'),
  cartSheet('Your Order'),
  payment('Payment'),
  orderStatus('Order Status'),
  orderHistory('History'),
  cashierDashboard('Cashier Mode'),
  cashierOrderDetail('PayUp Detail'),
  cashierDailyTotal('Daily Total'),
  kitchenDashboard('Kitchen Mode'),
  designSystem('Design System');

  const PreviewScreenTarget(this.label);
  final String label;
}

/// Kampus Teknik Unhas (Gowa) cafe location & visual constants.
abstract final class PreviewCafeLocation {
  static const String name = 'WeCafe • Kampus Teknik Unhas';
  static const String shortLocation = 'Fakultas Teknik Unhas, Gowa';
  static const String address =
      'Fakultas Teknik Universitas Hasanuddin, Jl. Poros Malino KM. 6, Bontomarannu, Kab. Gowa, Sulawesi Selatan 92171';
  static const String coordinatesLabel = '-5.2308, 119.5023';
  static const String mapsUrl = 'https://maps.google.com/?q=-5.2308,119.5023';
  static const String heroImageUrl =
      'https://images.unsplash.com/photo-1554118811-1e0d58224f24?auto=format&fit=crop&w=900&q=80';
}

/// Result of authenticating an email/password in preview testing mode.
@immutable
class PreviewAuthResult {
  const PreviewAuthResult.success({
    required this.role,
    required this.email,
  }) : errorMessage = null;

  const PreviewAuthResult.failure(this.errorMessage)
      : role = PreviewUserRole.customer,
        email = '';

  final PreviewUserRole role;
  final String email;
  final String? errorMessage;

  bool get isSuccess => errorMessage == null;
}

/// Hardcoded test credentials requested for multi-actor UI/UX testing.
abstract final class PreviewTestAccounts {
  static const String kitchenEmail = 'dapur@gmail.com';
  static const String kitchenPassword = 'dapur123';

  static const String cashierEmail = 'kasir@gmail.com';
  static const String cashierPassword = 'kasir123';

  static const String guestSampleEmail = 'pengunjung@gmail.com';
  static const String guestSamplePassword = 'user123';

  static PreviewAuthResult authenticate({
    required String rawEmail,
    required String rawPassword,
  }) {
    final email = rawEmail.trim().toLowerCase();
    final password = rawPassword.trim();

    if (email.isEmpty || !email.contains('@')) {
      return const PreviewAuthResult.failure(
        'Masukkan alamat email yang valid.',
      );
    }
    if (password.isEmpty) {
      return const PreviewAuthResult.failure(
        'Password tidak boleh kosong.',
      );
    }

    if (email == kitchenEmail) {
      if (password == kitchenPassword) {
        return PreviewAuthResult.success(
          role: PreviewUserRole.kitchen,
          email: email,
        );
      }
      return const PreviewAuthResult.failure(
        'Password salah untuk akun dapur.',
      );
    }

    if (email == cashierEmail) {
      if (password == cashierPassword) {
        return PreviewAuthResult.success(
          role: PreviewUserRole.cashier,
          email: email,
        );
      }
      return const PreviewAuthResult.failure(
        'Password salah untuk akun kasir.',
      );
    }

    // Any other email acts as a regular visitor (no elevated cashier/kitchen access).
    return PreviewAuthResult.success(
      role: PreviewUserRole.customer,
      email: email,
    );
  }
}

/// Preview-only immutable menu item model.
@immutable
class PreviewMenuItem {
  const PreviewMenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.imageUrl = '',
    this.icon = Icons.restaurant_rounded,
    this.swatchColor = AppColors.blushSoft,
  });

  final String id;
  final String name;
  final String category;
  final int price;
  final String imageUrl;
  final IconData icon;
  final Color swatchColor;
}

/// Preview-only immutable cart item model including optional per-item [notes].
@immutable
class PreviewCartItem {
  const PreviewCartItem({
    required this.menu,
    required this.quantity,
    this.notes = '',
  });

  final PreviewMenuItem menu;
  final int quantity;
  final String notes;

  PreviewCartItem copyWith({
    PreviewMenuItem? menu,
    int? quantity,
    String? notes,
  }) {
    return PreviewCartItem(
      menu: menu ?? this.menu,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
    );
  }
}

/// Preview-only order line item with individual Kitchen Mode completion state.
@immutable
class PreviewOrderItem {
  const PreviewOrderItem({
    required this.id,
    required this.menuName,
    required this.quantity,
    required this.price,
    this.notes = '',
    this.isKitchenDone = false,
  });

  final String id;
  final String menuName;
  final int quantity;
  final int price;
  final String notes;
  final bool isKitchenDone;

  PreviewOrderItem copyWith({
    bool? isKitchenDone,
  }) {
    return PreviewOrderItem(
      id: id,
      menuName: menuName,
      quantity: quantity,
      price: price,
      notes: notes,
      isKitchenDone: isKitchenDone ?? this.isKitchenDone,
    );
  }
}

/// Preview-only immutable order model connecting Customer -> Cashier -> Kitchen.
@immutable
class PreviewOrderModel {
  const PreviewOrderModel({
    required this.id,
    required this.tableNumber,
    required this.status,
    required this.totalPrice,
    required this.createdAtLabel,
    required this.items,
    this.paymentMethod = 'Qris',
    this.isPaid = false,
    this.kitchenCompleted = false,
    this.paidAtLabel,
  });

  final String id;
  final int tableNumber;

  /// One of: `pending`, `preparing`, `served`, `paid`.
  final String status;
  final int totalPrice;
  final String createdAtLabel;
  final List<PreviewOrderItem> items;
  final String paymentMethod;

  /// Controlled by Cashier (`DONE` -> true, `NOT PAY YET` -> false).
  /// Once true, the order enters Daily Total and appears in Kitchen Mode.
  final bool isPaid;

  /// Controlled by Kitchen (`CONFIRM FINISH`). Once true, it disappears from
  /// Kitchen Mode while remaining in Cashier's Daily Total for that day.
  final bool kitchenCompleted;

  final String? paidAtLabel;

  String get paddedTable => tableNumber.toString().padLeft(2, '0');

  bool get allKitchenItemsDone =>
      items.isNotEmpty && items.every((item) => item.isKitchenDone);

  PreviewOrderModel copyWith({
    String? status,
    List<PreviewOrderItem>? items,
    String? paymentMethod,
    bool? isPaid,
    bool? kitchenCompleted,
    String? paidAtLabel,
  }) {
    return PreviewOrderModel(
      id: id,
      tableNumber: tableNumber,
      status: status ?? this.status,
      totalPrice: totalPrice,
      createdAtLabel: createdAtLabel,
      items: items ?? this.items,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isPaid: isPaid ?? this.isPaid,
      kitchenCompleted: kitchenCompleted ?? this.kitchenCompleted,
      paidAtLabel: paidAtLabel ?? this.paidAtLabel,
    );
  }
}

/// Static dummy datasets matching `HaveTable Order Menu.png`,
/// `HaveTable Bills and Pay.png`, `Cashier Mode.png`, and `Kitchen Mode.png`.
abstract final class PreviewDummyData {
  static const List<String> categories = <String>[
    'Main Course',
    'Drink',
    'Snack',
    'Our Signature',
  ];

  static const List<PreviewMenuItem> menus = <PreviewMenuItem>[
    // Main Course
    PreviewMenuItem(
      id: 'mc-1',
      name: 'Italian Pasta Carbonara',
      category: 'Main Course',
      price: 45000,
      imageUrl:
          'https://images.unsplash.com/photo-1612874742237-6526221588e3?auto=format&fit=crop&w=400&q=80',
      icon: Icons.dinner_dining_rounded,
      swatchColor: Color(0xFFFFF1E6),
    ),
    PreviewMenuItem(
      id: 'mc-2',
      name: 'MacNCheese w Katsu',
      category: 'Main Course',
      price: 50000,
      imageUrl:
          'https://images.unsplash.com/photo-1543339494-b4cd4f7ba686?auto=format&fit=crop&w=400&q=80',
      icon: Icons.rice_bowl_rounded,
      swatchColor: Color(0xFFFFF4D6),
    ),
    PreviewMenuItem(
      id: 'mc-3',
      name: 'Jakarta Fried Rice',
      category: 'Main Course',
      price: 40000,
      imageUrl:
          'https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&w=400&q=80',
      icon: Icons.set_meal_rounded,
      swatchColor: Color(0xFFFFE8DF),
    ),
    PreviewMenuItem(
      id: 'mc-4',
      name: 'Tenderloin Steak',
      category: 'Main Course',
      price: 60000,
      imageUrl:
          'https://images.unsplash.com/photo-1600891964092-4316c288032e?auto=format&fit=crop&w=400&q=80',
      icon: Icons.lunch_dining_rounded,
      swatchColor: Color(0xFFFDE4E8),
    ),
    PreviewMenuItem(
      id: 'mc-5',
      name: 'Miso Ramen',
      category: 'Main Course',
      price: 45000,
      imageUrl:
          'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?auto=format&fit=crop&w=400&q=80',
      icon: Icons.ramen_dining_rounded,
      swatchColor: Color(0xFFFFF0DB),
    ),
    PreviewMenuItem(
      id: 'mc-6',
      name: 'Kimbap',
      category: 'Main Course',
      price: 40000,
      imageUrl:
          'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?auto=format&fit=crop&w=400&q=80',
      icon: Icons.bento_rounded,
      swatchColor: Color(0xFFEAF7EE),
    ),

    // Drink
    PreviewMenuItem(
      id: 'dr-1',
      name: 'Authentic Matcha',
      category: 'Drink',
      price: 40000,
      imageUrl:
          'https://images.unsplash.com/photo-1515823064-d6e0c04616a7?auto=format&fit=crop&w=400&q=80',
      icon: Icons.local_cafe_rounded,
      swatchColor: Color(0xFFE5F4E8),
    ),
    PreviewMenuItem(
      id: 'dr-2',
      name: 'Thai Tea',
      category: 'Drink',
      price: 30000,
      imageUrl:
          'https://images.unsplash.com/photo-1556679343-c7306c1976bc?auto=format&fit=crop&w=400&q=80',
      icon: Icons.local_drink_rounded,
      swatchColor: Color(0xFFFFEBDC),
    ),
    PreviewMenuItem(
      id: 'dr-3',
      name: 'Cappucino',
      category: 'Drink',
      price: 40000,
      imageUrl:
          'https://images.unsplash.com/photo-1572442388796-11668a67e53d?auto=format&fit=crop&w=400&q=80',
      icon: Icons.coffee_rounded,
      swatchColor: Color(0xFFF4EAE1),
    ),
    PreviewMenuItem(
      id: 'dr-4',
      name: 'Caramel Macchiato',
      category: 'Drink',
      price: 45000,
      imageUrl:
          'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?auto=format&fit=crop&w=400&q=80',
      icon: Icons.coffee_maker_rounded,
      swatchColor: Color(0xFFF6ECE2),
    ),
    PreviewMenuItem(
      id: 'dr-5',
      name: 'Cookies N Cream',
      category: 'Drink',
      price: 40000,
      imageUrl:
          'https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=400&q=80',
      icon: Icons.icecream_rounded,
      swatchColor: Color(0xFFECEFF4),
    ),
    PreviewMenuItem(
      id: 'dr-6',
      name: 'Red Velvet Latte',
      category: 'Drink',
      price: 50000,
      imageUrl:
          'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=400&q=80',
      icon: Icons.wine_bar_rounded,
      swatchColor: Color(0xFFFCE3E8),
    ),

    // Snack
    PreviewMenuItem(
      id: 'sn-1',
      name: 'Beef Arabic Kebab',
      category: 'Snack',
      price: 40000,
      imageUrl:
          'https://images.unsplash.com/photo-1529006557810-274b9b2fc783?auto=format&fit=crop&w=400&q=80',
      icon: Icons.tapas_rounded,
      swatchColor: Color(0xFFFFECD9),
    ),
    PreviewMenuItem(
      id: 'sn-2',
      name: 'Beef Taco',
      category: 'Snack',
      price: 35000,
      imageUrl:
          'https://images.unsplash.com/photo-1551504734-5ee1c4a1479b?auto=format&fit=crop&w=400&q=80',
      icon: Icons.fastfood_rounded,
      swatchColor: Color(0xFFFFF2D9),
    ),
    PreviewMenuItem(
      id: 'sn-3',
      name: 'French Fries',
      category: 'Snack',
      price: 30000,
      imageUrl:
          'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?auto=format&fit=crop&w=400&q=80',
      icon: Icons.bakery_dining_rounded,
      swatchColor: Color(0xFFFFF5DB),
    ),
    PreviewMenuItem(
      id: 'sn-4',
      name: 'Mix Platter',
      category: 'Snack',
      price: 40000,
      imageUrl:
          'https://images.unsplash.com/photo-1541592106381-b31e9677c0e5?auto=format&fit=crop&w=400&q=80',
      icon: Icons.brunch_dining_rounded,
      swatchColor: Color(0xFFFCE8DF),
    ),
    PreviewMenuItem(
      id: 'sn-5',
      name: 'Tiramisu Cake',
      category: 'Snack',
      price: 40000,
      imageUrl:
          'https://images.unsplash.com/photo-1571877227200-a0d98ea607e9?auto=format&fit=crop&w=400&q=80',
      icon: Icons.cake_rounded,
      swatchColor: Color(0xFFF3EAE3),
    ),
    PreviewMenuItem(
      id: 'sn-6',
      name: 'Lemon Cheesecake',
      category: 'Snack',
      price: 45000,
      imageUrl:
          'https://images.unsplash.com/photo-1533134242443-d4fd215305ad?auto=format&fit=crop&w=400&q=80',
      icon: Icons.pie_chart_rounded,
      swatchColor: Color(0xFFFFF7D9),
    ),

    // Our Signature
    PreviewMenuItem(
      id: 'sg-1',
      name: 'WeCafe Spicy Ramen',
      category: 'Our Signature',
      price: 50000,
      imageUrl:
          'https://images.unsplash.com/photo-1557872943-16a5ac26437e?auto=format&fit=crop&w=400&q=80',
      icon: Icons.ramen_dining_rounded,
      swatchColor: Color(0xFFFDE4E6),
    ),
    PreviewMenuItem(
      id: 'sg-2',
      name: 'WeCafe Almond Milktea',
      category: 'Our Signature',
      price: 30000,
      imageUrl:
          'https://images.unsplash.com/photo-1558857563-b371033873b8?auto=format&fit=crop&w=400&q=80',
      icon: Icons.emoji_food_beverage_rounded,
      swatchColor: Color(0xFFF7ECE1),
    ),
    PreviewMenuItem(
      id: 'sg-3',
      name: 'WeCafe Taro Milktea',
      category: 'Our Signature',
      price: 35000,
      imageUrl:
          'https://images.unsplash.com/photo-1563805042-7684c019e1cb?auto=format&fit=crop&w=400&q=80',
      icon: Icons.local_bar_rounded,
      swatchColor: Color(0xFFF0E7FA),
    ),
    PreviewMenuItem(
      id: 'sg-4',
      name: 'WeCafe Special Salmon',
      category: 'Our Signature',
      price: 55000,
      imageUrl:
          'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&w=400&q=80',
      icon: Icons.restaurant_menu_rounded,
      swatchColor: Color(0xFFFFE8DF),
    ),
    PreviewMenuItem(
      id: 'sg-5',
      name: 'WeCafe Pumpkin Soup',
      category: 'Our Signature',
      price: 50000,
      imageUrl:
          'https://images.unsplash.com/photo-1476718406336-bb5a9690ee2a?auto=format&fit=crop&w=400&q=80',
      icon: Icons.soup_kitchen_rounded,
      swatchColor: Color(0xFFFFEED9),
    ),
    PreviewMenuItem(
      id: 'sg-6',
      name: 'WeCafe Gyoza',
      category: 'Our Signature',
      price: 50000,
      imageUrl:
          'https://images.unsplash.com/photo-1496116218417-1a781b1c416c?auto=format&fit=crop&w=400&q=80',
      icon: Icons.kebab_dining_rounded,
      swatchColor: Color(0xFFFAF0E1),
    ),
  ];

  // Sample cart matching HaveTable Bills and Pay.png (Total Rp 105.000)
  static final List<PreviewCartItem> initialCartItems = <PreviewCartItem>[
    PreviewCartItem(
      menu: menus.firstWhere((m) => m.id == 'sn-1'),
      quantity: 1,
      notes: 'Less spicy',
    ),
    PreviewCartItem(
      menu: menus.firstWhere((m) => m.id == 'dr-1'),
      quantity: 1,
      notes: 'Less ice, half sugar',
    ),
    PreviewCartItem(
      menu: menus.firstWhere((m) => m.id == 'sn-2'),
      quantity: 1,
      notes: '',
    ),
  ];

  // Initial orders covering unpaid (Cashier), paid-in-kitchen (Kitchen), and finished (Daily Total)
  static const List<PreviewOrderModel> orders = <PreviewOrderModel>[
    PreviewOrderModel(
      id: 'ord-23cash01',
      tableNumber: 23,
      status: 'pending',
      totalPrice: 105000,
      createdAtLabel: '14:55',
      paymentMethod: 'Cash',
      isPaid: false,
      kitchenCompleted: false,
      items: <PreviewOrderItem>[
        PreviewOrderItem(
          id: 'oi-1',
          menuName: 'Beef Arabic Kebab',
          quantity: 1,
          price: 40000,
          notes: 'Less spicy',
        ),
        PreviewOrderItem(
          id: 'oi-2',
          menuName: 'Authentic Matcha',
          quantity: 1,
          price: 30000,
          notes: 'Less ice',
        ),
        PreviewOrderItem(
          id: 'oi-3',
          menuName: 'Beef Taco',
          quantity: 1,
          price: 35000,
        ),
      ],
    ),
    PreviewOrderModel(
      id: 'ord-20qris02',
      tableNumber: 20,
      status: 'pending',
      totalPrice: 85000,
      createdAtLabel: '14:52',
      paymentMethod: 'Qris',
      isPaid: false,
      kitchenCompleted: false,
      items: <PreviewOrderItem>[
        PreviewOrderItem(
          id: 'oi-4',
          menuName: 'Italian Pasta Carbonara',
          quantity: 1,
          price: 45000,
        ),
        PreviewOrderItem(
          id: 'oi-5',
          menuName: 'Cappucino',
          quantity: 1,
          price: 40000,
          notes: 'Hot, no sugar',
        ),
      ],
    ),
    PreviewOrderModel(
      id: 'ord-17cash03',
      tableNumber: 17,
      status: 'pending',
      totalPrice: 80000,
      createdAtLabel: '14:48',
      paymentMethod: 'Cash',
      isPaid: false,
      kitchenCompleted: false,
      items: <PreviewOrderItem>[
        PreviewOrderItem(
          id: 'oi-6',
          menuName: 'WeCafe Spicy Ramen',
          quantity: 1,
          price: 50000,
        ),
        PreviewOrderItem(
          id: 'oi-7',
          menuName: 'French Fries',
          quantity: 1,
          price: 30000,
        ),
      ],
    ),
    PreviewOrderModel(
      id: 'ord-01qris04',
      tableNumber: 1,
      status: 'preparing',
      totalPrice: 105000,
      createdAtLabel: '14:35',
      paidAtLabel: '14:36',
      paymentMethod: 'Qris',
      isPaid: true,
      kitchenCompleted: false,
      items: <PreviewOrderItem>[
        PreviewOrderItem(
          id: 'oi-8',
          menuName: 'Beef Arabic Kebab',
          quantity: 1,
          price: 40000,
          isKitchenDone: true,
        ),
        PreviewOrderItem(
          id: 'oi-9',
          menuName: 'Authentic Matcha',
          quantity: 1,
          price: 30000,
          isKitchenDone: false,
        ),
        PreviewOrderItem(
          id: 'oi-10',
          menuName: 'Beef Taco',
          quantity: 1,
          price: 35000,
          isKitchenDone: false,
        ),
      ],
    ),
    PreviewOrderModel(
      id: 'ord-21cash05',
      tableNumber: 21,
      status: 'preparing',
      totalPrice: 95000,
      createdAtLabel: '14:28',
      paidAtLabel: '14:30',
      paymentMethod: 'Cash',
      isPaid: true,
      kitchenCompleted: false,
      items: <PreviewOrderItem>[
        PreviewOrderItem(
          id: 'oi-11',
          menuName: 'MacNCheese w Katsu',
          quantity: 1,
          price: 50000,
          isKitchenDone: false,
        ),
        PreviewOrderItem(
          id: 'oi-12',
          menuName: 'Caramel Macchiato',
          quantity: 1,
          price: 45000,
          notes: 'Extra caramel',
          isKitchenDone: false,
        ),
      ],
    ),
    PreviewOrderModel(
      id: 'ord-08qris06',
      tableNumber: 8,
      status: 'paid',
      totalPrice: 105000,
      createdAtLabel: '13:45',
      paidAtLabel: '13:46',
      paymentMethod: 'Qris',
      isPaid: true,
      kitchenCompleted: true,
      items: <PreviewOrderItem>[
        PreviewOrderItem(
          id: 'oi-13',
          menuName: 'WeCafe Special Salmon',
          quantity: 1,
          price: 55000,
          isKitchenDone: true,
        ),
        PreviewOrderItem(
          id: 'oi-14',
          menuName: 'Red Velvet Latte',
          quantity: 1,
          price: 50000,
          isKitchenDone: true,
        ),
      ],
    ),
    PreviewOrderModel(
      id: 'ord-12cash07',
      tableNumber: 12,
      status: 'paid',
      totalPrice: 70000,
      createdAtLabel: '12:20',
      paidAtLabel: '12:22',
      paymentMethod: 'Cash',
      isPaid: true,
      kitchenCompleted: true,
      items: <PreviewOrderItem>[
        PreviewOrderItem(
          id: 'oi-15',
          menuName: 'Jakarta Fried Rice',
          quantity: 1,
          price: 40000,
          isKitchenDone: true,
        ),
        PreviewOrderItem(
          id: 'oi-16',
          menuName: 'Thai Tea',
          quantity: 1,
          price: 30000,
          isKitchenDone: true,
        ),
      ],
    ),
  ];
}
