import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class Produce {
  final String name;
  final String location;
  final double price;

  Produce(this.name, this.location, this.price);
}

class ProduceListScreen extends StatelessWidget {
  const ProduceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final produceList = [
      Produce("Maize", "Ogun State", 12000),
      Produce("Cassava", "Benue", 9000),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Marketplace")),
      body: ListView.builder(
        itemCount: produceList.length,
        itemBuilder: (_, i) {
          final p = produceList[i];
          return ListTile(
            title: Text(p.name),
            subtitle: Text(p.location),
            trailing: Text("₦${p.price}"),
          );
        },
      ),
    );
  }
}
