import 'package:flutter/material.dart';
import '../models/product.dart';
import 'HacerPedidoScreen.dart';

class CarritoScreen extends StatefulWidget {
  final List<Product> carrito;
  CarritoScreen({required this.carrito});

  @override
  _CarritoScreenState createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  double get totalPrice =>
      widget.carrito.fold(0, (sum, item) => sum + item.price);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Carrito')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: widget.carrito.isEmpty
                  ? Center(child: Text('El carrito está vacío'))
                  : ListView.builder(
                      itemCount: widget.carrito.length,
                      itemBuilder: (context, index) {
                        final p = widget.carrito[index];
                        return ListTile(
                          title: Text(p.name),
                          subtitle: Text('\$${p.price.toStringAsFixed(2)}'),
                          trailing: IconButton(
                            icon: Icon(Icons.delete),
                            onPressed: () {
                              setState(() {
                                widget.carrito.removeAt(index);
                              });
                            },
                          ),
                        );
                      },
                    ),
            ),
            Text('Total: \$${totalPrice.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: widget.carrito.isEmpty
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                HacerPedidoScreen(carrito: widget.carrito)),
                      );
                    },
              child: Text('Confirmar Pedido'),
            )
          ],
        ),
      ),
    );
  }
}
