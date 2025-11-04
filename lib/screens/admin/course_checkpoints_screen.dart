import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/video_provider.dart';
import '../../models/course.dart';
import '../../models/checkpoint.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/empty_state_widget.dart';

class CourseCheckpointsScreen extends StatefulWidget {
  final Course course;

  const CourseCheckpointsScreen({Key? key, required this.course})
      : super(key: key);

  @override
  _CourseCheckpointsScreenState createState() =>
      _CourseCheckpointsScreenState();
}

class _CourseCheckpointsScreenState extends State<CourseCheckpointsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _timeController = TextEditingController();
  final List<TextEditingController> _choiceControllers =
      List.generate(4, (index) => TextEditingController());

  String? _selectedVideoId;
  int _correctAnswerIndex = 0;
  Checkpoint? _editingCheckpoint;
  bool _isLoading = false;

  @override
  void dispose() {
    _questionController.dispose();
    _timeController.dispose();
    for (var controller in _choiceControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _showCheckpointDialog([Checkpoint? checkpoint]) {
    _editingCheckpoint = checkpoint;
    if (checkpoint != null) {
      _questionController.text = checkpoint.question;
      _timeController.text = checkpoint.timeInSeconds.toString();
      _selectedVideoId = checkpoint.videoId;
      _correctAnswerIndex = checkpoint.correctAnswerIndex;
      for (int i = 0; i < checkpoint.options.length && i < 4; i++) {
        _choiceControllers[i].text = checkpoint.options[i];
      }
    } else {
      _questionController.clear();
      _timeController.clear();
      _selectedVideoId = null;
      _correctAnswerIndex = 0;
      for (var controller in _choiceControllers) {
        controller.clear();
      }
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              _editingCheckpoint == null ? Icons.add_circle : Icons.edit,
              color: Colors.green.shade600,
            ),
            SizedBox(width: 8),
            Text(_editingCheckpoint == null
                ? 'Add Checkpoint'
                : 'Edit Checkpoint'),
          ],
        ),
        content: StatefulBuilder(
          builder: (context, setState) => Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Video Selection
                  Consumer<VideoProvider>(
                    builder: (context, videoProvider, child) {
                      final videos = videoProvider
                          .getVideosByCourse(widget.course.id.toString());

                      if (videos.isEmpty) {
                        return Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.orange.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.warning, color: Colors.orange),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'No videos found. Add videos first before creating checkpoints.',
                                  style:
                                      TextStyle(color: Colors.orange.shade700),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return DropdownButtonFormField<String>(
                        value: _selectedVideoId,
                        decoration: InputDecoration(
                          labelText: 'Select Video *',
                          prefixIcon: Icon(Icons.video_library),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        validator: (value) =>
                            value == null ? 'Please select a video' : null,
                        items: videos.map((video) {
                          return DropdownMenuItem(
                            value: video.id,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  video.title,
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                                Text(
                                  'Duration: ${_formatDuration(video.duration)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedVideoId = value;
                          });
                        },
                      );
                    },
                  ),
                  SizedBox(height: 16),

                  // Time Input
                  CustomTextField(
                    controller: _timeController,
                    labelText: 'Time in seconds *',
                    prefixIcon: Icons.timer,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter time in seconds';
                      }
                      final time = int.tryParse(value);
                      if (time == null || time < 0) {
                        return 'Please enter a valid positive number';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16),

                  // Question Input
                  CustomTextField(
                    controller: _questionController,
                    labelText: 'Question *',
                    prefixIcon: Icons.quiz,
                    maxLines: 3,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Please enter a question'
                        : null,
                  ),
                  SizedBox(height: 16),

                  // Answer Choices
                  Text(
                    'Answer Choices:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.green.shade700,
                    ),
                  ),
                  Text(
                    'Select the correct answer by choosing the radio button',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: 12),

                  ...List.generate(4, (index) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Radio<int>(
                            value: index,
                            groupValue: _correctAnswerIndex,
                            onChanged: (value) {
                              setState(() {
                                _correctAnswerIndex = value!;
                              });
                            },
                            activeColor: Colors.green,
                          ),
                          Expanded(
                            child: CustomTextField(
                              controller: _choiceControllers[index],
                              labelText: 'Choice ${index + 1} *',
                              prefixIcon: _correctAnswerIndex == index
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                      ? 'Please enter choice ${index + 1}'
                                      : null,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  // Helper text
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'The checkpoint will pause the video at the specified time and show this question to the student.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _isLoading ? null : _saveCheckpoint,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              foregroundColor: Colors.white,
            ),
            child: _isLoading
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_editingCheckpoint == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveCheckpoint() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final videoProvider = Provider.of<VideoProvider>(context, listen: false);
      final choices = _choiceControllers.map((c) => c.text.trim()).toList();

      // Validate that we have a correct answer selected
      if (_correctAnswerIndex < 0 || _correctAnswerIndex >= choices.length) {
        throw Exception('Please select a correct answer');
      }

      final checkpoint = Checkpoint(
        id: _editingCheckpoint?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        courseId: widget.course.id.toString(),
        categoryId: widget.course.categoryId.toString(),
        videoId: _selectedVideoId!,
        timeInSeconds: int.parse(_timeController.text),
        question: _questionController.text.trim(),
        options: choices,
        correctAnswerIndex: _correctAnswerIndex,
      );

      if (_editingCheckpoint == null) {
        videoProvider.addCheckpoint(checkpoint);
      } else {
        videoProvider.updateCheckpoint(checkpoint);
      }

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_editingCheckpoint == null
              ? 'Checkpoint added successfully'
              : 'Checkpoint updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _deleteCheckpoint(Checkpoint checkpoint) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('Delete Checkpoint'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to delete this checkpoint?'),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                checkpoint.question,
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
            ),
            SizedBox(height: 8),
            Text(
              'This action cannot be undone.',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Provider.of<VideoProvider>(context, listen: false)
                  .deleteCheckpoint(checkpoint.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Checkpoint deleted successfully'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  String _formatDuration(int seconds) {
    if (seconds < 60) {
      return '${seconds}s';
    } else if (seconds < 3600) {
      int minutes = seconds ~/ 60;
      int remainingSeconds = seconds % 60;
      return remainingSeconds > 0
          ? '${minutes}m ${remainingSeconds}s'
          : '${minutes}m';
    } else {
      int hours = seconds ~/ 3600;
      int minutes = (seconds % 3600) ~/ 60;
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Checkpoints',
              style: TextStyle(fontSize: 18),
            ),
            Text(
              widget.course.name,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('About Checkpoints'),
                  content: Text(
                    'Checkpoints are interactive questions that appear during video playback to ensure student engagement and comprehension. They will pause the video until the student answers the question.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Got it'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCheckpointDialog(),
        backgroundColor: Colors.green.shade600,
        icon: Icon(Icons.add, color: Colors.white),
        label: Text('Add Checkpoint', style: TextStyle(color: Colors.white)),
      ),
      body: Consumer<VideoProvider>(
        builder: (context, videoProvider, child) {
          final videos =
              videoProvider.getVideosByCourse(widget.course.id.toString());
          final allCheckpoints = <Checkpoint>[];

          for (final video in videos) {
            allCheckpoints
                .addAll(videoProvider.getCheckpointsByVideo(video.id));
          }

          allCheckpoints.sort((a, b) {
            final videoComparison = a.videoId.compareTo(b.videoId);
            if (videoComparison != 0) return videoComparison;
            return a.timeInSeconds.compareTo(b.timeInSeconds);
          });

          if (videos.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.video_library_outlined,
              title: 'No Videos Available',
              subtitle:
                  'Add videos to this course before creating checkpoints.',
              action: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back),
                label: Text('Go Back'),
              ),
            );
          }

          if (allCheckpoints.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.quiz_outlined,
              title: 'No Checkpoints',
              subtitle:
                  'Create interactive checkpoints to engage your students during video playback.',
              action: ElevatedButton.icon(
                onPressed: () => _showCheckpointDialog(),
                icon: Icon(Icons.add),
                label: Text('Add First Checkpoint'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              // Simulate refresh
              await Future.delayed(Duration(milliseconds: 500));
            },
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: allCheckpoints.length,
              itemBuilder: (context, index) {
                final checkpoint = allCheckpoints[index];
                final video = videoProvider.getVideoById(checkpoint.videoId);
                final isLast = index == allCheckpoints.length - 1;

                return Card(
                  elevation: 4,
                  margin: EdgeInsets.only(bottom: isLast ? 80 : 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ExpansionTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Icon(Icons.quiz, color: Colors.green.shade700),
                    ),
                    title: Text(
                      checkpoint.question,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.video_library,
                                  size: 16, color: Colors.grey.shade600),
                              SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  video?.title ?? 'Unknown Video',
                                  style: TextStyle(color: Colors.grey.shade700),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.schedule,
                                  size: 16, color: Colors.grey.shade600),
                              SizedBox(width: 4),
                              Text(
                                'At ${_formatTime(checkpoint.timeInSeconds)}',
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Spacer(),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${checkpoint.options.length} options',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    children: [
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Question Preview
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Question:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    checkpoint.question,
                                    style: TextStyle(fontSize: 16),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 16),

                            // Answer Choices
                            Text(
                              'Answer Choices:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade700,
                              ),
                            ),
                            SizedBox(height: 8),

                            ...checkpoint.options.asMap().entries.map((entry) {
                              int choiceIndex = entry.key;
                              String choice = entry.value;
                              bool isCorrect =
                                  choiceIndex == checkpoint.correctAnswerIndex;

                              return Container(
                                margin: EdgeInsets.only(bottom: 8),
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isCorrect
                                      ? Colors.green.shade50
                                      : Colors.grey.shade50,
                                  border: Border.all(
                                    color: isCorrect
                                        ? Colors.green.shade300
                                        : Colors.grey.shade300,
                                    width: isCorrect ? 2 : 1,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: isCorrect
                                            ? Colors.green
                                            : Colors.grey.shade400,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          String.fromCharCode(
                                              65 + choiceIndex), // A, B, C, D
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        choice,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: isCorrect
                                              ? Colors.green.shade800
                                              : Colors.black87,
                                          fontWeight: isCorrect
                                              ? FontWeight.w500
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                    if (isCorrect) ...[
                                      SizedBox(width: 8),
                                      Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: 20,
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            }).toList(),

                            SizedBox(height: 16),

                            // Action Buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        _showCheckpointDialog(checkpoint),
                                    icon: Icon(Icons.edit, size: 18),
                                    label: Text('Edit'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.blue,
                                      side: BorderSide(color: Colors.blue),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        _deleteCheckpoint(checkpoint),
                                    icon: Icon(Icons.delete, size: 18),
                                    label: Text('Delete'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.red,
                                      side: BorderSide(color: Colors.red),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Stats
                            SizedBox(height: 12),
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.analytics,
                                      color: Colors.blue, size: 20),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'This checkpoint will appear at ${_formatTime(checkpoint.timeInSeconds)} in "${video?.title ?? 'Unknown Video'}"',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.blue.shade700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
