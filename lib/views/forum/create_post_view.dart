import 'package:flutter/material.dart';
import 'package:opendoor/models/post_categories.dart';
import 'package:opendoor/models/post_type.dart';
import 'package:opendoor/providers/forum_provider.dart';
import 'package:provider/provider.dart';

class CreatePostView extends StatefulWidget {
  const CreatePostView({super.key});

  @override
  State<CreatePostView> createState() => _CreatePostViewState();
}

class _CreatePostViewState extends State<CreatePostView> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  PostType _type = PostType.request;
  String? _category;

  static const int titleCharLimit = 199;
  static const int descriptionCharLimit = 2000;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitPost() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<ForumProvider>();

    final success = await provider.createPost(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      type: _type,
      category: _category!,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'unable to create post'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ForumProvider>();
    final busy = provider.isChanging || provider.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Create Post')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Post Type'),

                const SizedBox(height: 8),

                SegmentedButton<PostType>(
                  segments: const [
                    ButtonSegment(
                      value: PostType.offer,
                      label: Text('Offer'),
                      icon: Icon(Icons.volunteer_activism),
                    ),

                    ButtonSegment(
                      value: PostType.request,
                      label: Text('Request'),
                      icon: Icon(Icons.front_hand),
                    ),
                  ],

                  selected: {_type},
                  onSelectionChanged: busy
                      ? null
                      : (selection) {
                          setState(() {
                            _type = selection.first;
                          });
                        },
                ),

                const SizedBox(height: 24),

                TextFormField(
                  controller: _titleController,
                  enabled: !busy,
                  maxLength: titleCharLimit,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a title';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _descriptionController,
                  enabled: !busy,
                  maxLines: 5,
                  maxLength: descriptionCharLimit,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),

                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a description';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: PostCategories.all.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: busy
                      ? null
                      : (category) {
                          setState(() {
                            _category = category;
                          });
                        },
                  validator: (value) {
                    if (value == null) {
                      return 'Select a category';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: busy ? null : _submitPost,
                    child: provider.isChanging
                        ? const CircularProgressIndicator()
                        : const Text('Publish Post'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
