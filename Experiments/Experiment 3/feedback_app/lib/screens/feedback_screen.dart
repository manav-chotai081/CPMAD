import 'package:flutter/material.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController commentsController = TextEditingController();

  double rating = 4.0;
  String selectedCategory = 'Teaching';
  final List<String> categories = ['Teaching', 'Course Material', 'Lab Facilities', 'Infrastructure'];
  bool wouldRecommend = true;

  Map<String, dynamic>? submittedFeedback;

  void submitFeedback() {
    if (formKey.currentState!.validate()) {
      setState(() {
        submittedFeedback = {
          'rating': rating.toInt().toString(),
          'category': selectedCategory,
          'recommend': wouldRecommend ? 'Yes' : 'No',
          'comments': commentsController.text.trim(),
        };
      });
    }
  }

  void resetFeedback() {
    formKey.currentState?.reset();
    commentsController.clear();
    setState(() {
      rating = 4.0;
      selectedCategory = 'Teaching';
      wouldRecommend = true;
      submittedFeedback = null;
    });
  }

  @override
  void dispose() {
    commentsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Course & Faculty Feedback'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Rating Slider (1 to 5)
              Text(
                'Rating: ${rating.toInt()} / 5 Stars',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Slider(
                key: const Key('ratingSlider'),
                value: rating,
                min: 1,
                max: 5,
                divisions: 4,
                label: '${rating.toInt()}',
                onChanged: (val) {
                  setState(() {
                    rating = val;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Feedback Category Dropdown
              const Text('Feedback Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                key: const Key('categoryDropdown'),
                value: selectedCategory,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: categories.map((cat) {
                  return DropdownMenuItem(value: cat, child: Text(cat));
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    selectedCategory = val!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Recommendation Switch
              SwitchListTile(
                key: const Key('recommendSwitch'),
                title: const Text(
                  'Would you recommend this course to others?',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                value: wouldRecommend,
                contentPadding: EdgeInsets.zero,
                onChanged: (val) {
                  setState(() {
                    wouldRecommend = val;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Comments Field
              const Text('Comments / Suggestions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('commentsField'),
                controller: commentsController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Share your detailed feedback here...',
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter comments';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      key: const Key('submitFeedbackButton'),
                      onPressed: submitFeedback,
                      child: const Text('Submit Feedback'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('resetFeedbackButton'),
                      onPressed: resetFeedback,
                      child: const Text('Reset'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Result Card
              if (submittedFeedback != null)
                Card(
                  key: const Key('feedbackCard'),
                  elevation: 4,
                  color: Colors.green.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Center(
                          child: Text(
                            'FEEDBACK SUBMITTED',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ),
                        const Divider(),
                        Text('Rating: ${submittedFeedback!['rating']} / 5'),
                        Text('Category: ${submittedFeedback!['category']}'),
                        Text('Recommended: ${submittedFeedback!['recommend']}'),
                        Text('Comments: ${submittedFeedback!['comments']}'),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

