import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:Handmade_Crafts_Marketplace/screens/admin_order_screen.dart';
import 'package:Handmade_Crafts_Marketplace/screens/admin_chat_list_screen.dart';
import 'package:Handmade_Crafts_Marketplace/screens/admin_addProduct_screen.dart';
import 'package:Handmade_Crafts_Marketplace/screens/edit_product_screen.dart';
import 'package:Handmade_Crafts_Marketplace/screens/delete_product_screen.dart';


class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController();
  bool _isLoading = false;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _uploadProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _firestore.collection('products').add({
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'price': double.tryParse(_priceController.text.trim()) ?? 0.0,
        'imageUrl': _imageUrlController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product uploaded successfully!')),
      );

      _formKey.currentState!.reset();
      _nameController.clear();
      _descriptionController.clear();
      _priceController.clear();
      _imageUrlController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload product: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ✅ This function shows a list of products to pick for editing
  void _openEditProductList() async {
    final productsSnapshot = await _firestore.collection('products').get();

    if (productsSnapshot.docs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No products available to edit.')),
      );
      return;
    }

    // Show a simple dialog to pick a product
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select a Product to Edit'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: productsSnapshot.docs.length,
              itemBuilder: (context, index) {
                final doc = productsSnapshot.docs[index];
                final data = doc.data();

                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(data['imageUrl'] ?? ''),
                    backgroundColor: Colors.grey[300],
                  ),
                  title: Text(data['name'] ?? 'Unnamed Product'),
                  subtitle: Text('₱${data['price'] ?? 0}'),
                  onTap: () {
                    Navigator.pop(context); // close the dialog
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditProductScreen(
                          productId: doc.id,
                          productData: data,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Panel')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.list_alt),
                label: const Text('Manage All Orders'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16),
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const AdminOrderScreen()),
                  );
                },
              ),
              const SizedBox(height: 10),

              ElevatedButton.icon(
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('View User Chats'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const AdminChatListScreen()),
                  );
                },
              ),
              const SizedBox(height: 10),

              ElevatedButton.icon(
                icon: const Icon(Icons.add_box_outlined),
                label: const Text('Add Product'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AdminPanelScreenAddProduct(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),

              ElevatedButton.icon(
                icon: const Icon(Icons.delete_forever),
                label: const Text('Delete Product'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700]),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const DeleteProductScreen()),
                  );
                },
              ),
              const SizedBox(height: 10),
              // ✅ Correct Edit Product Button
              ElevatedButton.icon(
                icon: const Icon(Icons.edit),
                label: const Text('Edit Product'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[700]),
                onPressed: _openEditProductList, // ✅ Call our function
              ),

              const Divider(height: 30, thickness: 1),
              const SizedBox(height: 10),

              Form(
                key: _formKey,
                child: Column(
                  children: const [
                    // You can keep or remove this — just a placeholder
                    Text('Admin utilities are here.'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
