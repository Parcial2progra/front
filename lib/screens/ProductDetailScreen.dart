import 'package:flutter/material.dart';
import '../models/product.dart';
import '../Services/ApiService.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  ProductDetailScreen({required this.product});

  @override
  _ProductDetailScreenState createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ApiService apiService = ApiService();
  bool isOrdering = false;
  bool isReviewing = false;
  TextEditingController commentController = TextEditingController();
  int rating = 5;

  void createOrder() async {
    setState(() => isOrdering = true);
    try {
      await apiService.createOrder({
        'productId': widget.product.id,
        'quantity': 1, // Puedes hacer input dinámico si quieres
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Pedido creado')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      setState(() => isOrdering = false);
    }
  }

  void createReview() async {
    if (commentController.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ingrese un comentario')));
      return;
    }
    setState(() => isReviewing = true);
    try {
      await apiService.createReview({
        'productId': widget.product.id,
        'rating': rating,
        'comment': commentController.text,
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Review creada')));
      commentController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      setState(() => isReviewing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.product.name)),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.product.name,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('\$${widget.product.price.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 20)),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: isOrdering ? null : createOrder,
              child: isOrdering
                  ? CircularProgressIndicator(
                      color: Colors.white,
                    )
                  : Text('Comprar'),
            ),
            SizedBox(height: 24),
            Text('Escribir Review', style: TextStyle(fontSize: 20)),
            SizedBox(height: 8),
            Row(
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                  ),
                  onPressed: () {
                    setState(() {
                      rating = index + 1;
                    });
                  },
                );
              }),
            ),
            TextField(
              controller: commentController,
              decoration: InputDecoration(
                labelText: 'Comentario',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: isReviewing ? null : createReview,
              child: isReviewing
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text('Enviar Review'),
            ),
          ],
        ),
      ),
    );
  }
}
