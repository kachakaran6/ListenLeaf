import 'package:flutter/material.dart';

void main() {
  runApp(const ListenLeafPlaceholderApp());
}

class ListenLeafPlaceholderApp extends StatelessWidget {
  const ListenLeafPlaceholderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'ListenLeaf',
      home: Scaffold(
        body: Center(
          child: Text('ListenLeaf'),
        ),
      ),
    );
  }
}
