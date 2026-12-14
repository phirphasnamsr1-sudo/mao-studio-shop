import 'package:flutter/material.dart';

void main() {
  runApp(const ComputerShop());
}

// 1. ข้อมูลสินค้า
class Product {
  final int id;
  final String name;
  final String category;
  final double price;
  final int stock;
  final IconData icon;
  final Color color;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.icon,
    required this.color,
  });
}

// 2. ข้อมูลร้านค้า
class ComputerShop extends StatelessWidget {
  const ComputerShop({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mao Studio อุปกรณ์คอมพิวเตอร์',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const ShopPage(),
    );
  }
}

// 3. หน้าหลักเว็บไซต์
class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  // รายการสินค้า
  final List<Product> products = [
    Product(
      id: 1,
      name: 'Laptop ASUS',
      category: 'คอมพิวเตอร์',
      price: 18900,
      stock: 10,
      icon: Icons.laptop,
      color: Colors.blue,
    ),
    Product(
      id: 2,
      name: 'Gaming Mouse',
      category: 'อุปกรณ์เสริม',
      price: 590,
      stock: 20,
      icon: Icons.mouse,
      color: Colors.orange,
    ),
    Product(
      id: 3,
      name: 'Mechanical Keyboard',
      category: 'อุปกรณ์เสริม',
      price: 1290,
      stock: 15,
      icon: Icons.keyboard,
      color: Colors.purple,
    ),
    Product(
      id: 4,
      name: 'Monitor 24 นิ้ว',
      category: 'จอภาพ',
      price: 3990,
      stock: 8,
      icon: Icons.desktop_windows,
      color: Colors.teal,
    ),
    Product(
      id: 5,
      name: 'Headset Gaming',
      category: 'อุปกรณ์เสริม',
      price: 890,
      stock: 12,
      icon: Icons.headphones,
      color: Colors.red,
    ),
    Product(
      id: 6,
      name: 'Printer',
      category: 'อุปกรณ์สำนักงาน',
      price: 2590,
      stock: 5,
      icon: Icons.print,
      color: Colors.indigo,
    ),
  ];

  // ตะกร้าสินค้า
  final Map<int, int> cart = {};

  String selectedCategory = 'ทั้งหมด';
  String searchText = '';

  final List<String> categories = [
    'ทั้งหมด',
    'คอมพิวเตอร์',
    'อุปกรณ์เสริม',
    'จอภาพ',
    'อุปกรณ์สำนักงาน',
  ];

  // 4. ค้นหาและกรองสินค้า
  List<Product> get filteredProducts {
    return products.where((product) {
      final matchCategory =
          selectedCategory == 'ทั้งหมด' ||
          product.category == selectedCategory;

      final matchSearch = product.name.toLowerCase().contains(
            searchText.toLowerCase(),
          );

      return matchCategory && matchSearch;
    }).toList();
  }

  // 5. เพิ่มสินค้า
  void addToCart(Product product) {
    if ((cart[product.id] ?? 0) >= product.stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('สินค้าในสต็อกไม่เพียงพอ')),
      );
      return;
    }

    setState(() {
      cart[product.id] = (cart[product.id] ?? 0) + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('เพิ่ม ${product.name} แล้ว')),
    );
  }

  // 6. คำนวณจำนวนสินค้า
  int get totalItems {
    return cart.values.fold(0, (sum, quantity) => sum + quantity);
  }

  // 7. คำนวณราคาทั้งหมด
  double get totalPrice {
    double total = 0;

    for (var product in products) {
      total += product.price * (cart[product.id] ?? 0);
    }

    return total;
  }

  // 8. แสดงตะกร้าสินค้า
  void showCart() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            final cartProducts = products
                .where(
                  (p) => (cart[p.id] ?? 0) > 0,
                )
                .toList();

            return AlertDialog(
              title: const Text('🛒 ตะกร้าสินค้า'),
              content: SizedBox(
                width: 400,
                child: cartProducts.isEmpty
                    ? const Text('ยังไม่มีสินค้าในตะกร้า')
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ...cartProducts.map((product) {
                            final quantity = cart[product.id] ?? 0;

                            return ListTile(
                              title: Text(product.name),
                              subtitle: Text(
                                '${product.price.toStringAsFixed(0)} บาท',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove),
                                    onPressed: () {
                                      setState(() {
                                        if (quantity > 1) {
                                          cart[product.id] = quantity - 1;
                                        } else {
                                          cart.remove(product.id);
                                        }
                                      });
                                      updateDialog(() {});
                                    },
                                  ),
                                  Text('$quantity'),
                                  IconButton(
                                    icon: const Icon(Icons.add),
                                    onPressed: () {
                                      if (quantity < product.stock) {
                                        setState(() {
                                          cart[product.id] = quantity + 1;
                                        });
                                        updateDialog(() {});
                                      }
                                    },
                                  ),
                                ],
                              ),
                            );
                          }),
                          const Divider(),
                          Text(
                            'รวม ${totalPrice.toStringAsFixed(2)} บาท',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('ปิด'),
                ),
                ElevatedButton(
                  onPressed: cart.isEmpty
                      ? null
                      : () {
                          Navigator.pop(dialogContext);
                          setState(() {
                            cart.clear();
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'สั่งซื้อสินค้าจำลองเรียบร้อยแล้ว',
                              ),
                            ),
                          );
                        },
                  child: const Text('ยืนยันสั่งซื้อ'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // 9. แสดงหน้าเว็บไซต์
  @override
  Widget build(BuildContext context) {
    final items = filteredProducts;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FA),

      // แถบเมนูด้านบน
      appBar: AppBar(
        backgroundColor: const Color(0xFF102A43),
        foregroundColor: Colors.white,
        title: const Text(
          'Mao Studio',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: showCart,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_cart, size: 28),
                if (totalItems > 0)
                  Positioned(
                    right: -8,
                    top: -8,
                    child: CircleAvatar(
                      radius: 9,
                      backgroundColor: Colors.red,
                      child: Text(
                        '$totalItems',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),

      body: Column(
        children: [
          // แบนเนอร์
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            color: const Color(0xFF1D4ED8),
            child: const Column(
              children: [
                Text(
                  'ยินดีต้อนรับสู่ Mao Studio',
                  style: TextStyle(
                    fontSize: 22,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  'อุปกรณ์คอมพิวเตอร์ ราคาคุ้มค่า',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),

          // ช่องค้นหา
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'ค้นหาสินค้า...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // ตัวกรองหมวดหมู่
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = categories[index];
                return ChoiceChip(
                  label: Text(category),
                  selected: selectedCategory == category,
                  onSelected: (_) {
                    setState(() {
                      selectedCategory = category;
                    });
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // รายการสินค้า
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('ไม่พบสินค้าที่ค้นหา'))
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 240,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final product = items[index];
                      return _buildProductCard(product);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // การ์ดสินค้า
  Widget _buildProductCard(Product product) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: product.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(product.icon, size: 56, color: product.color),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              product.category,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 6),
            Text(
              '${product.price.toStringAsFixed(0)} บาท',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            Text(
              'คงเหลือ ${product.stock} ชิ้น',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => addToCart(product),
                icon: const Icon(Icons.add_shopping_cart, size: 18),
                label: const Text('เพิ่มลงตะกร้า'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
