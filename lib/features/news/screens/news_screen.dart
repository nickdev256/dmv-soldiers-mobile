import 'package:flutter/material.dart';

import '../../home/widgets/latest_news.dart';

/// The News tab. For now it shows the same team news as Home; it gets its
/// own full design in a later step.
class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('News')),
      body: const SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 30),
          child: LatestNews(),
        ),
      ),
    );
  }
}
