import 'package:flutter/material.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/l10n/localization_helpers.dart';
import 'package:opendoor/models/forum/post_type.dart';
import 'package:opendoor/providers/forum/forum_provider.dart';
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
  final _contactController = TextEditingController();

  PostType _type = PostType.request;

  static const int titleCharLimit = 199;
  static const int descriptionCharLimit = 2000;
  static const int contactCharLimit = 100;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _submitPost() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<ForumProvider>();

    final success = await provider.createPost(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      type: _type,
      contact: _contactController.text.trim(),
    );

    if (!mounted) {
      return;
    }

    if (success) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.error == null
                ? l10n.unableToCreatePost
                : forumProblemText(l10n, provider.error!),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<ForumProvider>();
    final busy = provider.isChanging || provider.isLoading;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.createPost)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.postType),

                const SizedBox(height: 8),

                SegmentedButton<PostType>(
                  segments: [
                    ButtonSegment(
                      value: PostType.offer,
                      label: Text(l10n.offer),
                      icon: const Icon(Icons.volunteer_activism),
                    ),
                    ButtonSegment(
                      value: PostType.request,
                      label: Text(l10n.request),
                      icon: const Icon(Icons.front_hand),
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
                  decoration: InputDecoration(
                    labelText: l10n.title,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.enterTitle;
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
                  decoration: InputDecoration(
                    labelText: l10n.description,
                    border: const OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),

                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.enterDescription;
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  key: const Key('contactField'),
                  controller: _contactController,
                  enabled: !busy,
                  maxLength: contactCharLimit,
                  decoration: InputDecoration(
                    labelText: l10n.contactMe,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.enterContact;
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
                        ? CircularProgressIndicator(
                            semanticsLabel: l10n.loading,
                          )
                        : Text(l10n.publishPost),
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
