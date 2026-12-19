import 'package:flutter/material.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:const Text("Offline-Order-App"),
        actions: [
          IconButton(onPressed: (){}, icon: Icon(Icons.refresh)),
          IconButton(onPressed: (){}, icon: Icon(Icons.sync))
        ],
      ),
    );
  }
}

