import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'details_screen.dart';

class FoodItem {
  final String title;
  final String subtitle;
  final String price;
  final String rating;
  final String imageUrl;
  final String category;

  FoodItem({required this.title, required this.subtitle, required this.price, required this.rating, required this.imageUrl, required this.category});
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'All';
  String searchQuery = '';

  Future<void> _uploadMockData() async {
    for (var item in allItems) {
      await FirebaseFirestore.instance.collection('food_items').add({
        'title': item.title,
        'subtitle': item.subtitle,
        'price': item.price,
        'rating': item.rating,
        'imageUrl': item.imageUrl,
        'category': item.category,
      });
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mock data uploaded!')));
    }
  }

  final List<String> categories = ['All', 'Burgers', 'Pizza', 'Salads', 'Drinks', 'Desserts'];

  final List<FoodItem> allItems = [
    FoodItem(title: 'Classic Cheeseburger', subtitle: 'Beef patty, cheese', price: '\$8.99', rating: '4.8', imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&q=80&w=800', category: 'Burgers'),
    FoodItem(title: 'Double Smash Burger', subtitle: 'Double patty, special sauce', price: '\$11.99', rating: '4.9', imageUrl: 'https://images.unsplash.com/photo-1594212202999-275fa5bb0908?auto=format&fit=crop&q=80&w=800', category: 'Burgers'),
    FoodItem(title: 'Margherita Pizza', subtitle: 'Wood fired crust, basil', price: '\$12.50', rating: '4.9', imageUrl: 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&q=80&w=800', category: 'Pizza'),
    FoodItem(title: 'Pepperoni Pizza', subtitle: 'Spicy pepperoni, mozza', price: '\$14.50', rating: '4.7', imageUrl: 'https://images.unsplash.com/photo-1628840042765-356cda07504e?auto=format&fit=crop&q=80&w=800', category: 'Pizza'),
    FoodItem(title: 'Caesar Salad', subtitle: 'Crisp romaine, croutons', price: '\$6.50', rating: '4.5', imageUrl: 'https://images.unsplash.com/photo-1550304943-4f24f54ddde9?auto=format&fit=crop&q=80&w=800', category: 'Salads'),
    FoodItem(title: 'Mango Smoothie', subtitle: 'Fresh tropical mango', price: '\$4.50', rating: '4.6', imageUrl: 'https://images.unsplash.com/photo-1553530666-ba11a7da3888?auto=format&fit=crop&q=80&w=800', category: 'Drinks'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hungry, Gauresh?',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Let\'s grab something delicious!',
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.upload_file, color: Colors.white),
                          onPressed: _uploadMockData,
                          tooltip: 'Upload Mock Data',
                        ),
                        const CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.deepOrange,
                          backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=11'),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Search Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, 5)),
                    ],
                  ),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      icon: Icon(Icons.search, color: Colors.grey.shade500),
                      hintText: 'Search for food...',
                      hintStyle: TextStyle(color: Colors.grey.shade600),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Categories
                const Text('Categories', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 45,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      return _buildCategoryChip(categories[index], categories[index] == selectedCategory);
                    },
                  ),
                ),
                const SizedBox(height: 24),
                
                // Dynamic Title
                Text(
                  selectedCategory == 'All' ? 'Popular Now' : selectedCategory,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 16),
                
                // List of items from Firestore
                StreamBuilder<QuerySnapshot>(
                  stream: selectedCategory == 'All' 
                      ? FirebaseFirestore.instance.collection('food_items').snapshots()
                      : FirebaseFirestore.instance.collection('food_items').where('category', isEqualTo: selectedCategory).snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: Padding(
                        padding: EdgeInsets.all(40.0),
                        child: CircularProgressIndicator(color: Colors.deepOrange),
                      ));
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40.0),
                          child: Text('No items found. Click upload icon on top right to add mock data.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
                        ),
                      );
                    }
                    
                    var documents = snapshot.data!.docs;
                    
                    if (searchQuery.isNotEmpty) {
                      documents = documents.where((doc) {
                        var data = doc.data() as Map<String, dynamic>;
                        var title = (data['title'] ?? '').toString().toLowerCase();
                        return title.contains(searchQuery.toLowerCase());
                      }).toList();
                    }
                    
                    if (documents.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40.0),
                          child: Text('No matching items found.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
                        ),
                      );
                    }

                    return Column(
                      children: documents.map((doc) {
                        var data = doc.data() as Map<String, dynamic>;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: _buildFoodCard(
                            context: context,
                            title: data['title'] ?? '',
                            subtitle: data['subtitle'] ?? '',
                            price: data['price'] ?? '',
                            rating: data['rating'] ?? '0.0',
                            imageUrl: data['imageUrl'] ?? '',
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = label;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepOrange : const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? null : Border.all(color: Colors.grey.shade800),
        ),
        child: Center(
          child: Text(
            label == 'All' ? 'All' : '${_getIconForCategory(label)} $label',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
  
  String _getIconForCategory(String category) {
    switch (category) {
      case 'Burgers': return '🍔';
      case 'Pizza': return '🍕';
      case 'Salads': return '🥗';
      case 'Drinks': return '🥤';
      case 'Desserts': return '🍰';
      default: return '';
    }
  }

  Widget _buildFoodCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String price,
    required String rating,
    required String imageUrl,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailsScreen(
              title: title,
              price: price,
              imageUrl: imageUrl,
              rating: rating,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5)),
          ],
        ),
        child: Row(
          children: [
            Hero(
              tag: imageUrl,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  imageUrl,
                  width: 90,
                  height: 90,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 90,
                    height: 90,
                    color: Colors.grey.shade900,
                    child: const Icon(Icons.broken_image, color: Colors.grey),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        price,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepOrange),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text(rating, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
