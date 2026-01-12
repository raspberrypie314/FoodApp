import 'package:flutter/material.dart';

void main() {
  runApp(const FoodApp());
}

/* =======================
   APP ROOT
======================= */
class FoodApp extends StatelessWidget {
  const FoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Food Menu',
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF2E8CF),
      ),
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: const FoodHomePage(),
    );
  }
}

/* =======================
   MODEL
======================= */
class FoodItem {
  final String title;
  final String description;
  final String longDescription;
  final String price;
  final String imagePath;
  final bool isDrink; // Menandai apakah ini minuman
  final bool isDessert; // Menandai apakah ini dessert

  FoodItem({
    required this.title,
    required this.description,
    required this.longDescription,
    required this.price,
    required this.imagePath,
    this.isDrink = false,
    this.isDessert = false,
  });
}

class CartItem {
  final FoodItem food;
  final int qty;
  final String spicy;
  final String size;

  CartItem({
    required this.food,
    required this.qty,
    required this.spicy,
    required this.size,
  });
}

/* =======================
   HOME PAGE
======================= */
class FoodHomePage extends StatefulWidget {
  const FoodHomePage({super.key});

  @override
  State<FoodHomePage> createState() => _FoodHomePageState();
}

class _FoodHomePageState extends State<FoodHomePage> {
  List<CartItem> cartItems = [];
  String searchQuery = "";
  bool _isDarkMode = false;
  
  // KUOTA SYSTEM
  double userQuota = 200.0; // Kuota awal $200

  final List<FoodItem> foodItems = [
    FoodItem(
      title: "Mashed Potato with Veggies",
      description: "Served with vegan meatball and vegetables.",
      longDescription:
          "Mashed potato lembut disajikan dengan vegan meatball dan sayuran segar pilihan.",
      price: "\$5.0",
      imagePath: "assets/images/property1.jpg",
    ),
    FoodItem(
      title: "Mashed Potato with Mushrooms",
      description: "Perfect combination of potato and mushrooms.",
      longDescription:
          "Perpaduan kentang creamy dengan jamur tumis yang gurih dan harum.",
      price: "\$6.0",
      imagePath: "assets/images/property2.jpg",
    ),
    FoodItem(
      title: "Vegetables and Pasta",
      description: "Healthy food with extra carbs.",
      longDescription:
          "Sayuran segar berpadu dengan pasta al dente, menu sehat dan mengenyangkan.",
      price: "\$4.5",
      imagePath: "assets/images/property3.jpg",
    ),
    FoodItem(
      title: "Carrot Cake",
      description: "Sweet and moist carrot cake with cream cheese frosting.",
      longDescription:
          "Kue wortel lembut dengan frosting keju krim, perpaduan sempurna manis dan gurih.",
      price: "\$7.5",
      imagePath: "assets/images/property4.jpg",
      isDessert: true,
    ),
    FoodItem(
      title: "Carrot Smoothies",
      description: "Refreshing smoothie with fresh carrots and oranges.",
      longDescription:
          "Smoothie segar kombinasi wortel dan jeruk, kaya vitamin dan antioksidan.",
      price: "\$4.0",
      imagePath: "assets/images/property5.jpg",
      isDrink: true,
    ),
    FoodItem(
      title: "Rainbow Salad",
      description: "Colorful salad with fresh vegetables and special dressing.",
      longDescription:
          "Salad pelangi berisi berbagai sayuran segar dengan dressing spesial yang menyegarkan.",
      price: "\$6.5",
      imagePath: "assets/images/property6.jpg",
    ),
    FoodItem(
      title: "Bottle of Water",
      description: "Fresh mineral water, 500ml bottle.",
      longDescription:
          "Air mineral segar dalam botol 500ml, sumber hidrasi terbaik untuk tubuh.",
      price: "\$1.5",
      imagePath: "assets/images/property7.jpg",
      isDrink: true,
    ),
    FoodItem(
      title: "Lemonade",
      description: "Freshly squeezed lemon juice with mint.",
      longDescription:
          "Jus lemon segar dengan daun mint, minuman menyegarkan yang sempurna di hari panas.",
      price: "\$3.5",
      imagePath: "assets/images/property8.jpg",
      isDrink: true,
    ),
    FoodItem(
      title: "Soy Milk",
      description: "Fresh soy milk, healthy dairy alternative.",
      longDescription:
          "Susu kedelai segar, alternatif sehat pengganti susu sapi dengan kandungan protein tinggi.",
      price: "\$2.5",
      imagePath: "assets/images/property9.jpg",
      isDrink: true,
    ),
  ];

  // Fungsi untuk mengurangi kuota saat checkout
  void _reduceQuota(double amount) {
    setState(() {
      userQuota -= amount;
      if (userQuota < 0) userQuota = 0;
    });
  }

  // Fungsi untuk reset kuota
  void _resetQuota() {
    setState(() {
      userQuota = 200.0;
    });
    
    // Tampilkan dialog konfirmasi reset
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            "Kuota Berhasil Direset!",
            style: TextStyle(color: _getPrimaryTextColor()),
          ),
          backgroundColor: _getCardColor(),
          content: Text(
            "Kuota Anda telah direset menjadi \$200",
            style: TextStyle(color: _getPrimaryTextColor()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "OK",
                style: TextStyle(color: _getButtonColor()),
              ),
            ),
          ],
        ),
      );
    });
  }

  // Fungsi untuk mendapatkan harga dari string
  double _parsePrice(String priceString) {
    return double.parse(priceString.replaceAll('\$', ''));
  }

  // Fungsi untuk mendapatkan total harga di cart
  double get cartTotal {
    return cartItems.fold(0, (sum, item) {
      return sum + (_parsePrice(item.food.price) * item.qty);
    });
  }

  // Cek apakah user memiliki kuota yang cukup untuk cart
  bool get canCheckout {
    return userQuota >= cartTotal;
  }

  // Fungsi untuk mendapatkan warna berdasarkan mode
  Color _getAppBarColor() {
    return _isDarkMode ? const Color(0xFF2B4C3B) : const Color(0xFFA7C957);
  }

  Color _getDrawerColor() {
    return _isDarkMode ? const Color(0xFF182B25) : const Color(0xFF6A994E);
  }

  Color _getCardColor() {
    return _isDarkMode ? const Color(0xFF2B4C3B) : const Color(0xFFA7C957);
  }

  Color _getButtonColor() {
    return _isDarkMode ? const Color(0xFF182B25) : const Color(0xFF6A994E);
  }

  Color _getPrimaryTextColor() {
    return _isDarkMode ? const Color(0xFFF2E8CF) : const Color(0xFF386641);
  }

  Color _getSecondaryTextColor() {
    return _isDarkMode ? const Color(0xFFF2E8CF) : const Color(0xFF6A994E);
  }

  Color _getButtonTextColor() {
    return const Color(0xFFF2E8CF);
  }

  Color _getBackgroundColor() {
    return _isDarkMode ? const Color(0xFF121212) : const Color(0xFFF2E8CF);
  }

  Color _getQuotaColor() {
    if (userQuota > 100) return const Color(0xFF4CAF50); // Hijau
    if (userQuota > 50) return const Color(0xFFFF9800); // Oranye
    return const Color(0xFFF44336); // Merah
  }

  @override
  Widget build(BuildContext context) {
    final filteredFoods = foodItems
        .where((f) =>
            f.title.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      endDrawer: _buildDrawer(context),
      appBar: AppBar(
        backgroundColor: _getAppBarColor(),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Food Menu",
              style: TextStyle(
                color: _getPrimaryTextColor(),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "Kuota: \$${userQuota.toStringAsFixed(2)}",
              style: TextStyle(
                color: _getQuotaColor(),
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          // Tombol Reset Kuota
          IconButton(
            icon: Icon(
              Icons.refresh,
              color: _getQuotaColor(),
            ),
            onPressed: _resetQuota,
            tooltip: "Reset Kuota ke \$200",
          ),
          // Cart Icon dengan badge
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.shopping_cart, color: _getPrimaryTextColor()),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CartPage(
                        cartItems: cartItems,
                        isDarkMode: _isDarkMode,
                        userQuota: userQuota,
                        onPurchase: (amount) {
                          setState(() {
                            _reduceQuota(amount);
                            cartItems.clear(); // Reset keranjang setelah checkout
                          });
                        },
                        onResetQuota: _resetQuota,
                      ),
                    ),
                  );
                },
              ),
              if (cartItems.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      cartItems.length.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          Builder(
            builder: (context) => IconButton(
              icon: Icon(Icons.menu, color: _getPrimaryTextColor()),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          /* =======================
             SEARCH BAR
          ======================= */
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (v) {
                setState(() {
                  searchQuery = v;
                });
              },
              style: TextStyle(color: _getPrimaryTextColor()),
              decoration: InputDecoration(
                hintText: "Search food...",
                hintStyle: TextStyle(color: _getPrimaryTextColor().withOpacity(0.7)),
                prefixIcon: Icon(Icons.search, color: _getPrimaryTextColor()),
                filled: true,
                fillColor: _isDarkMode ? const Color(0xFF4A7C58) : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          /* =======================
             KUOTA INFO CARD
          ======================= */
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getCardColor(),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  Icons.account_balance_wallet,
                  color: _getQuotaColor(),
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Sisa Kuota",
                        style: TextStyle(
                          color: _getPrimaryTextColor(),
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        "\$${userQuota.toStringAsFixed(2)}",
                        style: TextStyle(
                          color: _getQuotaColor(),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _resetQuota,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _getButtonColor(),
                    foregroundColor: _getButtonTextColor(),
                  ),
                  icon: const Icon(Icons.refresh),
                  label: const Text("Reset"),
                ),
              ],
            ),
          ),

          /* =======================
             FOOD LIST
          ======================= */
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filteredFoods.length,
              itemBuilder: (context, index) {
                final food = filteredFoods[index];
                final foodPrice = _parsePrice(food.price);
                final canAfford = userQuota >= foodPrice;
                
                return _foodCard(food, canAfford);
              },
            ),
          ),
        ],
      ),
    );
  }

  /* =======================
     HORIZONTAL FOOD CARD
  ======================= */
  Widget _foodCard(FoodItem food, bool canAfford) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FoodDetailPage(
              food: food,
              isDarkMode: _isDarkMode,
              userQuota: userQuota,
              onAddToCart: (item) {
                setState(() {
                  cartItems.add(item);
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: _getButtonColor(),
                    content: Text(
                      "${food.title} ditambahkan ke keranjang",
                      style: TextStyle(color: _getButtonTextColor()),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _getCardColor(),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            /* IMAGE */
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                food.imagePath,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(width: 14),

            /* TITLE + DESC */
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (food.isDrink)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            "Minuman",
                            style: TextStyle(
                              color: Colors.blue,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      if (food.isDessert)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.purple.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            "Dessert",
                            style: TextStyle(
                              color: Colors.purple,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    food.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _isDarkMode ? const Color(0xFFF2E8CF) : const Color(0xFF386641),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    food.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _isDarkMode ? const Color(0xFFF2E8CF) : const Color(0xFF386641),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getButtonColor(),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "Add to cart",
                          style: TextStyle(
                            color: _getButtonTextColor(),
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        food.price,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _isDarkMode ? const Color(0xFFF2E8CF) : const Color(0xFF386641),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            /* CART ICON */
            Icon(
              Icons.shopping_cart_outlined,
              color: _isDarkMode ? const Color(0xFFF2E8CF) : const Color(0xFF386641),
            ),
          ],
        ),
      ),
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: _getDrawerColor(),
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: _getAppBarColor(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "FOOD MENU",
                  style: TextStyle(
                    color: const Color(0xFFF2E8CF),
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Kuota Anda: \$${userQuota.toStringAsFixed(2)}",
                  style: TextStyle(
                    color: _getQuotaColor(),
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Items in cart: ${cartItems.length}",
                  style: const TextStyle(
                    color: Color(0xFFF2E8CF),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.home, color: const Color(0xFFF2E8CF)),
            title: Text("Home",
                style: TextStyle(color: const Color(0xFFF2E8CF))),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: Icon(Icons.shopping_cart, color: const Color(0xFFF2E8CF)),
            title: Text("Your Cart",
                style: TextStyle(color: const Color(0xFFF2E8CF))),
            trailing: cartItems.isNotEmpty
                ? Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      cartItems.length.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  )
                : null,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CartPage(
                    cartItems: cartItems,
                    isDarkMode: _isDarkMode,
                    userQuota: userQuota,
                    onPurchase: (amount) {
                      setState(() {
                        _reduceQuota(amount);
                        cartItems.clear(); // Reset keranjang setelah checkout
                      });
                    },
                    onResetQuota: _resetQuota,
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: Icon(
              Icons.account_balance_wallet,
              color: const Color(0xFFF2E8CF),
            ),
            title: Text(
              "Reset Kuota",
              style: const TextStyle(color: Color(0xFFF2E8CF)),
            ),
            onTap: () {
              Navigator.pop(context);
              _resetQuota();
            },
          ),
          ListTile(
            leading: Icon(
              _isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: const Color(0xFFF2E8CF),
            ),
            title: Text(
              _isDarkMode ? "Switch to Light Mode" : "Switch to Dark Mode",
              style: const TextStyle(color: Color(0xFFF2E8CF)),
            ),
            onTap: () {
              setState(() {
                _isDarkMode = !_isDarkMode;
              });
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

/* =======================
   DETAIL PAGE
======================= */
class FoodDetailPage extends StatefulWidget {
  final FoodItem food;
  final bool isDarkMode;
  final double userQuota;
  final Function(CartItem) onAddToCart;

  const FoodDetailPage({
    super.key,
    required this.food,
    required this.isDarkMode,
    required this.userQuota,
    required this.onAddToCart,
  });

  @override
  State<FoodDetailPage> createState() => _FoodDetailPageState();
}

class _FoodDetailPageState extends State<FoodDetailPage> {
  int qty = 1;
  String spicy = "Tidak Pedas";
  String size = "Biasa";

  // Daftar pilihan pedas (tidak tersedia untuk minuman dan dessert)
  List<String> get spicyOptions {
    if (widget.food.isDrink || widget.food.isDessert) {
      return ["Tidak Pedas"]; // Hanya satu pilihan untuk minuman/dessert
    }
    return ["Tidak Pedas", "Pedas", "Sangat Pedas"];
  }

  // Fungsi untuk mendapatkan harga dari string
  double _parsePrice(String priceString) {
    return double.parse(priceString.replaceAll('\$', ''));
  }

  // Fungsi untuk mendapatkan total harga
  double get totalPrice {
    return _parsePrice(widget.food.price) * qty;
  }

  // Fungsi untuk mendapatkan warna berdasarkan mode
  Color _getAppBarColor() {
    return widget.isDarkMode ? const Color(0xFF2B4C3B) : const Color(0xFFA7C957);
  }

  Color _getBackgroundColor() {
    return widget.isDarkMode ? const Color(0xFF121212) : const Color(0xFFF2E8CF);
  }

  Color _getPrimaryTextColor() {
    return widget.isDarkMode ? const Color(0xFFF2E8CF) : const Color(0xFF6A994E);
  }

  Color _getButtonColor() {
    return widget.isDarkMode ? const Color(0xFF182B25) : const Color(0xFFA7C957);
  }

  Color _getButtonTextColor() {
    return widget.isDarkMode ? const Color(0xFFF2E8CF) : const Color(0xFF6A994E);
  }

  Color _getDropdownBackground() {
    return widget.isDarkMode ? const Color(0xFF2B4C3B) : Colors.white;
  }

  Color _getQuotaColor() {
    if (widget.userQuota > 100) return const Color(0xFF4CAF50);
    if (widget.userQuota > 50) return const Color(0xFFFF9800);
    return const Color(0xFFF44336);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      appBar: AppBar(
        backgroundColor: _getAppBarColor(),
        iconTheme: IconThemeData(color: _getPrimaryTextColor()),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.food.title,
              style: TextStyle(
                color: _getPrimaryTextColor(),
                fontSize: 16,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              "Kuota: \$${widget.userQuota.toStringAsFixed(2)}",
              style: TextStyle(
                color: _getQuotaColor(),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: widget.food.imagePath,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      widget.food.imagePath,
                      width: 150,
                      height: 150,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Badge untuk minuman/dessert
                      if (widget.food.isDrink || widget.food.isDessert)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: widget.food.isDrink
                                ? Colors.blue.withOpacity(0.2)
                                : Colors.purple.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            widget.food.isDrink ? "MINUMAN" : "DESSERT",
                            style: TextStyle(
                              color: widget.food.isDrink
                                  ? Colors.blue
                                  : Colors.purple,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      Text(
                        widget.food.title,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: _getPrimaryTextColor(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.food.description,
                        style: TextStyle(
                          color: _getPrimaryTextColor(),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.food.price,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _getPrimaryTextColor(),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
            const SizedBox(height: 24),
            Text(
              widget.food.longDescription,
              style: TextStyle(
                color: _getPrimaryTextColor(),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),
            
            // Ukuran porsi (selalu tersedia)
            _dropdown("Porsi", size, ["Biasa", "Jumbo"],
                (v) => setState(() => size = v)),
            
            // Level pedas (hanya untuk makanan utama)
            if (!widget.food.isDrink && !widget.food.isDessert)
              _dropdown("Level Pedas", spicy, spicyOptions,
                  (v) => setState(() => spicy = v)),
            
            Row(
              children: [
                Text("Jumlah", style: TextStyle(color: _getPrimaryTextColor())),
                IconButton(
                    onPressed: qty > 1 ? () => setState(() => qty--) : null,
                    icon: Icon(Icons.remove, color: _getPrimaryTextColor())),
                Text(qty.toString(), style: TextStyle(color: _getPrimaryTextColor())),
                IconButton(
                    onPressed: () => setState(() => qty++),
                    icon: Icon(Icons.add, color: _getPrimaryTextColor())),
              ],
            ),
            
            // Info Total Harga
            Container(
              margin: const EdgeInsets.symmetric(vertical: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getAppBarColor(),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Total Harga",
                    style: TextStyle(
                      color: _getPrimaryTextColor(),
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    "\$${totalPrice.toStringAsFixed(1)}",
                    style: TextStyle(
                      color: _getPrimaryTextColor(),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _getButtonColor(),
                minimumSize: const Size(double.infinity, 52),
              ),
              onPressed: () {
                widget.onAddToCart(
                  CartItem(
                    food: widget.food,
                    qty: qty,
                    spicy: spicy,
                    size: size,
                  ),
                );
                Navigator.pop(context);
              },
              child: Text(
                "Add to Cart - \$${totalPrice.toStringAsFixed(1)}",
                style: TextStyle(color: _getButtonTextColor()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdown(String label, String value,
      List<String> items, Function(String) onChanged) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: TextStyle(
              color: _getPrimaryTextColor(),
              fontWeight: FontWeight.w500,
            )),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: _getDropdownBackground(),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _getPrimaryTextColor().withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                underline: const SizedBox(),
                dropdownColor: _getDropdownBackground(),
                style: TextStyle(color: _getPrimaryTextColor()),
                items: items
                    .map((e) =>
                        DropdownMenuItem(
                          value: e, 
                          child: Text(e, style: TextStyle(color: _getPrimaryTextColor()))
                        ))
                    .toList(),
                onChanged: (v) => onChanged(v!),
              ),
            ),
          )
        ],
      ),
    );
  }
}

/* =======================
   CART PAGE
======================= */
class CartPage extends StatefulWidget {
  final List<CartItem> cartItems;
  final bool isDarkMode;
  final double userQuota;
  final Function(double) onPurchase;
  final VoidCallback onResetQuota;

  const CartPage({
    super.key,
    required this.cartItems,
    required this.isDarkMode,
    required this.userQuota,
    required this.onPurchase,
    required this.onResetQuota,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  double _parsePrice(String p) => double.parse(p.replaceAll("\$", ""));

  double get totalPrice {
    return widget.cartItems.fold(0, (sum, item) {
      return sum + (_parsePrice(item.food.price) * item.qty);
    });
  }

  bool get canPurchase => widget.userQuota >= totalPrice;

  // Fungsi untuk mendapatkan warna berdasarkan mode
  Color _getAppBarColor() {
    return widget.isDarkMode ? const Color(0xFF2B4C3B) : const Color(0xFFA7C957);
  }

  Color _getBackgroundColor() {
    return widget.isDarkMode ? const Color(0xFF121212) : const Color(0xFFF2E8CF);
  }

  Color _getTextColor() {
    return widget.isDarkMode ? const Color(0xFFF2E8CF) : const Color(0xFF6A994E);
  }

  Color _getButtonColor() {
    return canPurchase 
        ? (widget.isDarkMode ? const Color(0xFF182B25) : const Color(0xFF6A994E))
        : Colors.grey;
  }

  Color _getButtonTextColor() {
    return widget.isDarkMode ? const Color(0xFFF2E8CF) : Colors.white;
  }

  Color _getQuotaColor() {
    if (widget.userQuota > 100) return const Color(0xFF4CAF50);
    if (widget.userQuota > 50) return const Color(0xFFFF9800);
    return const Color(0xFFF44336);
  }

  void _purchaseItems() {
    if (!canPurchase) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            "Kuota tidak cukup! Dibutuhkan \$${totalPrice.toStringAsFixed(1)}",
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "Konfirmasi Pembelian",
          style: TextStyle(color: _getTextColor()),
        ),
        backgroundColor: widget.isDarkMode ? const Color(0xFF2B4C3B) : Colors.white,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Total: \$${totalPrice.toStringAsFixed(1)}",
              style: TextStyle(
                color: _getTextColor(),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Sisa kuota setelah pembelian: \$${(widget.userQuota - totalPrice).toStringAsFixed(1)}",
              style: TextStyle(color: _getTextColor()),
            ),
            const SizedBox(height: 16),
            Text(
              "Setelah checkout, keranjang akan dikosongkan.",
              style: TextStyle(
                color: _getTextColor(),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Batal",
              style: TextStyle(color: _getTextColor()),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              widget.onPurchase(totalPrice);
              Navigator.pop(context);
              Navigator.pop(context); // Kembali ke home page
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.green,
                  content: Text(
                    "Pembelian berhasil! Sisa kuota: \$${(widget.userQuota - totalPrice).toStringAsFixed(1)}",
                    style: const TextStyle(color: Colors.white),
                  ),
                  duration: const Duration(seconds: 3),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
            child: const Text(
              "Checkout",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      appBar: AppBar(
        backgroundColor: _getAppBarColor(),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Your Cart",
              style: TextStyle(color: _getTextColor()),
            ),
            Text(
              "Kuota: \$${widget.userQuota.toStringAsFixed(2)}",
              style: TextStyle(
                color: _getQuotaColor(),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Info Kuota di Cart
          Container(
            padding: const EdgeInsets.all(16),
            color: widget.isDarkMode ? const Color(0xFF2B4C3B) : const Color(0xFFA7C957),
            child: Row(
              children: [
                Icon(
                  Icons.account_balance_wallet,
                  color: _getQuotaColor(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Sisa Kuota",
                        style: TextStyle(
                          color: _getTextColor(),
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        "\$${widget.userQuota.toStringAsFixed(2)}",
                        style: TextStyle(
                          color: _getQuotaColor(),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: widget.onResetQuota,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _getQuotaColor(),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.refresh),
                  label: const Text("Reset Kuota"),
                ),
              ],
            ),
          ),
          
          // List Items
          Expanded(
            child: widget.cartItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 64,
                          color: _getTextColor().withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Keranjang kosong",
                          style: TextStyle(
                            color: _getTextColor(),
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Tambahkan item dari menu utama",
                          style: TextStyle(
                            color: _getTextColor().withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: widget.cartItems.length,
                    itemBuilder: (context, index) {
                      final item = widget.cartItems[index];
                      final total = _parsePrice(item.food.price) * item.qty;
                      return Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: widget.isDarkMode
                              ? const Color(0xFF2B4C3B)
                              : const Color(0xFFA7C957),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              item.food.imagePath,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            ),
                          ),
                          title: Text(
                            item.food.title,
                            style: TextStyle(
                              color: widget.isDarkMode
                                  ? const Color(0xFFF2E8CF)
                                  : const Color(0xFF386641),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Jumlah: ${item.qty} × \$${_parsePrice(item.food.price).toStringAsFixed(1)}",
                                style: TextStyle(
                                  color: widget.isDarkMode
                                      ? const Color(0xFFF2E8CF)
                                      : const Color(0xFF386641),
                                ),
                              ),
                              Text(
                                "${item.size}${item.spicy != "Tidak Pedas" ? ", ${item.spicy}" : ""}",
                                style: TextStyle(
                                  color: widget.isDarkMode
                                      ? const Color(0xFFF2E8CF)
                                      : const Color(0xFF386641),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          trailing: Text(
                            "\$${total.toStringAsFixed(1)}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: widget.isDarkMode
                                  ? const Color(0xFFF2E8CF)
                                  : const Color(0xFF386641),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          
          // Total dan Tombol Checkout
          if (widget.cartItems.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: widget.isDarkMode
                    ? const Color(0xFF2B4C3B)
                    : const Color(0xFFA7C957),
                border: Border(
                  top: BorderSide(
                    color: _getTextColor().withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total",
                        style: TextStyle(
                          color: _getTextColor(),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "\$${totalPrice.toStringAsFixed(1)}",
                        style: TextStyle(
                          color: _getTextColor(),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Sisa Kuota",
                        style: TextStyle(
                          color: _getTextColor(),
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        "\$${widget.userQuota.toStringAsFixed(1)}",
                        style: TextStyle(
                          color: _getQuotaColor(),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _getButtonColor(),
                        foregroundColor: _getButtonTextColor(),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: _purchaseItems,
                      child: Text(
                        canPurchase
                            ? "Checkout - \$${totalPrice.toStringAsFixed(1)}"
                            : "Kuota Tidak Cukup",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  if (!canPurchase)
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning, color: Colors.red, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Kuota Anda kurang \$${(totalPrice - widget.userQuota).toStringAsFixed(1)}",
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: widget.onResetQuota,
                            child: const Text(
                              "Reset Kuota",
                              style: TextStyle(
                                color: Colors.blue,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}