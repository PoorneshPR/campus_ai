import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/splash/presentation/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _loadEnvironment();
  runApp(const ProviderScope(child: CampusAIApp()));
}

/// Loads the bundled `.env` asset. If the file is missing the app still boots;
/// the `geminiServiceProvider` then surfaces a friendly setup message instead
/// of crashing at startup.
Future<void> _loadEnvironment() async {
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    dotenv.testLoad(fileInput: '');
  }
}

class CampusAIApp extends StatelessWidget {
  const CampusAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const SplashScreen(),
    );
  }
}
//
// import 'dart:typed_data';
// import 'package:google_generative_ai/google_generative_ai.dart';
// import 'package:image_picker/image_picker.dart';
//
// // IMPORTANT: For local workshop demos only. In production, route via backend gateway.
// const String geminiApiKey = 'YOUR_GEMINI_API_KEY';
//
// void main() {
//   runApp(const CampusAIApp());
// }
//
// class CampusAIApp extends StatelessWidget {
//   const CampusAIApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Campus AI',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: const Color(0xFF0D47A1),
//           brightness: Brightness.dark,
//         ),
//         useMaterial3: true,
//       ),
//       home: const CampusHomeScreen(),
//     );
//   }
// }
//
// class CampusHomeScreen extends StatelessWidget {
//   const CampusHomeScreen({super.key});
//
//   final List<Map<String, dynamic>> features = const [
//     {
//       'icon': Icons.smart_toy_outlined,
//       'title': 'Ask AI',
//       'subtitle': 'General queries & brainstorming',
//       'mode': 'ask',
//     },
//     {
//       'icon': Icons.menu_book_outlined,
//       'title': 'Study Assistant',
//       'subtitle': 'Explain complex engineering topics',
//       'mode': 'study',
//     },
//     {
//       'icon': Icons.description_outlined,
//       'title': 'Summarize Notes',
//       'subtitle': 'Extract points from raw technical text',
//       'mode': 'summarize',
//     },
//     {
//       'icon': Icons.mic_none_outlined,
//       'title': 'Voice Assistant',
//       'subtitle': 'Simulated audio assistant mode',
//       'mode': 'voice',
//     },
//     {
//       'icon': Icons.camera_alt_outlined,
//       'title': 'Ask From Image',
//       'subtitle': 'Analyze circuits, diagrams & notes',
//       'mode': 'vision',
//     },
//     {
//       'icon': Icons.work_outline,
//       'title': 'Career Assistant',
//       'subtitle': 'Skills, roadmaps & tech prep',
//       'mode': 'career',
//     },
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('CAMPUS AI', style: TextStyle(fontWeight: FontWeight.bold)),
//         centerTitle: true,
//         backgroundColor: Colors.transparent,
//       ),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const SizedBox(height: 8),
//               const Text(
//                 'Your AI Engineering Buddy',
//                 style: TextStyle(fontSize: 16, color: Colors.grey),
//               ),
//               const SizedBox(height: 16),
//               Expanded(
//                 child: ListView.separated(
//                   itemCount: features.length,
//                   separatorBuilder: (_, __) => const SizedBox(height: 12),
//                   itemBuilder: (context, index) {
//                     final item = features[index];
//                     return Card(
//                       elevation: 2,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(16),
//                         side: BorderSide(color: Colors.white.withOpacity(0.1)),
//                       ),
//                       child: ListTile(
//                         contentPadding: const EdgeInsets.symmetric(
//                             horizontal: 20, vertical: 8),
//                         leading: CircleAvatar(
//                           backgroundColor:
//                           Theme.of(context).colorScheme.primaryContainer,
//                           child: Icon(item['icon'] as IconData,
//                               color: Theme.of(context).colorScheme.onPrimaryContainer),
//                         ),
//                         title: Text(
//                           item['title'] as String,
//                           style: const TextStyle(fontWeight: FontWeight.w600),
//                         ),
//                         subtitle: Text(item['subtitle'] as String),
//                         trailing: const Icon(Icons.arrow_forward_ios, size: 16),
//                         onTap: () {
//                           if (item['mode'] == 'vision') {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (_) => const VisionAssistantScreen(),
//                               ),
//                             );
//                           } else {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (_) => TextAssistantScreen(
//                                   title: item['title'] as String,
//                                   mode: item['mode'] as String,
//                                 ),
//                               ),
//                             );
//                           }
//                         },
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class TextAssistantScreen extends StatefulWidget {
//   final String title;
//   final String mode;
//
//   const TextAssistantScreen({super.key, required this.title, required this.mode});
//
//   @override
//   State<TextAssistantScreen> createState() => _TextAssistantScreenState();
// }
//
// class _TextAssistantScreenState extends State<TextAssistantScreen> {
//   final TextEditingController _inputController = TextEditingController();
//   final ScrollController _scrollController = ScrollController();
//   final List<Map<String, String>> _messages = [];
//   bool _isLoading = false;
//
//   String get _systemInstruction {
//     switch (widget.mode) {
//       case 'study':
//         return 'You are an engineering mentor. Explain concepts clearly using first principles, practical examples, and brief quizzes.';
//       case 'summarize':
//         return 'You are a technical document parser. Extract key definitions, API endpoints, and actionable steps into clear bullet points.';
//       case 'career':
//         return 'You are a senior tech lead. Provide pragmatic career roadmaps, architecture topics to study, and actionable advice.';
//       default:
//         return 'You are an AI assistant tailored for engineering students.';
//     }
//   }
//
//   Future<void> _sendMessage() async {
//     final text = _inputController.text.trim();
//     if (text.isEmpty || _isLoading) return;
//
//     setState(() {
//       _messages.add({'role': 'user', 'text': text});
//       _isLoading = true;
//     });
//     _inputController.clear();
//     _scrollToBottom();
//
//     try {
//       final model = GenerativeModel(
//         model: 'gemini-1.5-flash',
//         apiKey: geminiApiKey,
//         systemInstruction: Content.system(_systemInstruction),
//       );
//
//       final response = await model.generateContent([Content.text(text)]);
//       final reply = response.text ?? 'No response generated.';
//
//       setState(() {
//         _messages.add({'role': 'ai', 'text': reply});
//       });
//     } catch (e) {
//       setState(() {
//         _messages.add({'role': 'ai', 'text': 'Error: $e'});
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//       _scrollToBottom();
//     }
//   }
//
//   void _scrollToBottom() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_scrollController.hasClients) {
//         _scrollController.animateTo(
//           _scrollController.position.maxScrollExtent,
//           duration: const Duration(milliseconds: 300),
//           curve: Curves.easeOut,
//         );
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text(widget.title)),
//       body: Column(
//         children: [
//           Expanded(
//             child: _messages.isEmpty
//                 ? Center(
//               child: Text(
//                 'Ask anything for ${widget.title}...',
//                 style: const TextStyle(color: Colors.grey),
//               ),
//             )
//                 : ListView.builder(
//               controller: _scrollController,
//               padding: const EdgeInsets.all(16),
//               itemCount: _messages.length,
//               itemBuilder: (context, index) {
//                 final msg = _messages[index];
//                 final isUser = msg['role'] == 'user';
//                 return Align(
//                   alignment: isUser
//                       ? Alignment.centerRight
//                       : Alignment.centerLeft,
//                   child: Container(
//                     margin: const EdgeInsets.symmetric(vertical: 4),
//                     padding: const EdgeInsets.all(12),
//                     constraints: BoxConstraints(
//                       maxWidth: MediaQuery.of(context).size.width * 0.8,
//                     ),
//                     decoration: BoxDecoration(
//                       color: isUser
//                           ? Theme.of(context).colorScheme.primary
//                           : Theme.of(context).colorScheme.surfaceVariant,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Text(
//                       msg['text'] ?? '',
//                       style: TextStyle(
//                         color: isUser
//                             ? Theme.of(context).colorScheme.onPrimary
//                             : Theme.of(context).colorScheme.onSurfaceVariant,
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//           if (_isLoading)
//             const Padding(
//               padding: EdgeInsets.all(8.0),
//               child: LinearProgressIndicator(),
//             ),
//           Container(
//             padding: const EdgeInsets.all(8.0),
//             color: Theme.of(context).colorScheme.surface,
//             child: Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: _inputController,
//                     decoration: InputDecoration(
//                       hintText: 'Enter prompt...',
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(24),
//                       ),
//                       contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 16, vertical: 12),
//                     ),
//                     onSubmitted: (_) => _sendMessage(),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 IconButton(
//                   icon: const Icon(Icons.send),
//                   onPressed: _sendMessage,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class VisionAssistantScreen extends StatefulWidget {
//   const VisionAssistantScreen({super.key});
//
//   @override
//   State<VisionAssistantScreen> createState() => _VisionAssistantScreenState();
// }
//
// class _VisionAssistantScreenState extends State<VisionAssistantScreen> {
//   Uint8List? _imageBytes;
//   String _result = 'Capture or pick an image to analyze (e.g., circuit, code, diagram).';
//   bool _isLoading = false;
//
//   Future<void> _pickImage(ImageSource source) async {
//     final picker = ImagePicker();
//     final file = await picker.pickImage(source: source, maxWidth: 1024, maxHeight: 1024);
//     if (file == null) return;
//
//     final bytes = await file.readAsBytes();
//     setState(() {
//       _imageBytes = bytes;
//       _result = 'Analyzing image...';
//       _isLoading = true;
//     });
//
//     try {
//       final model = GenerativeModel(
//         model: 'gemini-1.5-flash',
//         apiKey: geminiApiKey,
//       );
//
//       final prompt = TextPart(
//         'Analyze this engineering image. If it is a circuit or hardware, identify the components. If it is a diagram or code, explain its structure clearly.',
//       );
//       final imagePart = DataPart('image/jpeg', bytes);
//
//       final response = await model.generateContent([
//         Content.multi([prompt, imagePart])
//       ]);
//
//       setState(() {
//         _result = response.text ?? 'No explanation found.';
//       });
//     } catch (e) {
//       setState(() {
//         _result = 'Failed to analyze: $e';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Ask From Image')),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             if (_imageBytes != null)
//               ClipRRect(
//                 borderRadius: BorderRadius.circular(12),
//                 child: Image.memory(
//                   _imageBytes!,
//                   height: 220,
//                   width: double.infinity,
//                   fit: BoxFit.cover,
//                 ),
//               )
//             else
//               Container(
//                 height: 180,
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   color: Theme.of(context).colorScheme.surfaceVariant,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.white24),
//                 ),
//                 child: const Center(
//                   child: Icon(Icons.image_outlined, size: 64, color: Colors.grey),
//                 ),
//               ),
//             const SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 ElevatedButton.icon(
//                   onPressed: _isLoading ? null : () => _pickImage(ImageSource.camera),
//                   icon: const Icon(Icons.camera_alt),
//                   label: const Text('Camera'),
//                 ),
//                 ElevatedButton.icon(
//                   onPressed: _isLoading ? null : () => _pickImage(ImageSource.gallery),
//                   icon: const Icon(Icons.photo_library),
//                   label: const Text('Gallery'),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             if (_isLoading) const LinearProgressIndicator(),
//             const SizedBox(height: 16),
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Theme.of(context).colorScheme.surfaceVariant,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: SelectableText(
//                 _result,
//                 style: const TextStyle(fontSize: 14, height: 1.4),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }