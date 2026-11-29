import 'package:flutter/material.dart';
import 'package:opendoor/models/post_type.dart';
import 'package:opendoor/providers/forum_provider.dart';
import 'package:provider/provider.dart';

class ForumFilters extends StatelessWidget {
  const ForumFilters({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ForumProvider>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('all'),
                selected: provider.typeFilter == null,
                onSelected: (_) {
                  provider.setTypeFilter(null);
                },
              ),

              ChoiceChip(
                label: const Text('offers'),
                selected: provider.typeFilter == PostType.offer,
                onSelected: (selected) {
                  provider.setTypeFilter(selected ? PostType.offer : null);
                },
              ),

              ChoiceChip(
                label: const Text('requests'),
                selected: provider.typeFilter == PostType.request,
                onSelected: (selected) {
                  provider.setTypeFilter(selected ? PostType.request : null);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
