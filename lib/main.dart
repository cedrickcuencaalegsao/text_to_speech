import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[50],
        fontFamily: 'Roboto',
      ),
      home: const TextToSpeechScreen(),
    );
  }
}

class TextToSpeechScreen extends StatefulWidget {
  const TextToSpeechScreen({super.key});

  @override
  State<TextToSpeechScreen> createState() => _TextToSpeechScreenState();
}

class _TextToSpeechScreenState extends State<TextToSpeechScreen> {
  // Initialize FlutterTts
  late FlutterTts flutterTts;
  // Controller to get text from the TextField
  late TextEditingController textController;

  // State variables for sliders, dropdown, and playback state
  double _volume = 1.0;
  double _pitch = 1.0;
  double _speechRate = 0.5;
  String _selectedLanguage = 'en-US';
  bool _isPlaying = false;

  // Map of display names to language codes
  final Map<String, String> _languageMap = {
    'English (US)': 'en-US',
    'English (UK)': 'en-GB',
    'Spanish': 'es-ES',
    'French': 'fr-FR',
  };

  @override
  void initState() {
    super.initState();
    // Initialize TTS and text controller
    flutterTts = FlutterTts();
    textController = TextEditingController(
      text: 'Lorem ipsum dolor sit amet, vis no erroribus hendrerit consetetur.',
    );

    // Set up TTS listeners
    _setupTtsListeners();
  }

  // Set up listeners to track the state of speech synthesis
  void _setupTtsListeners() {
    flutterTts.setStartHandler(() {
      setState(() {
        _isPlaying = true;
      });
    });

    flutterTts.setCompletionHandler(() {
      setState(() {
        _isPlaying = false;
      });
    });

    flutterTts.setErrorHandler((msg) {
      setState(() {
        _isPlaying = false;
        // Optionally, show an error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("An error occurred: $msg")),
        );
      });
    });
  }

  @override
  void dispose() {
    // Stop TTS and dispose the controller when the widget is removed
    flutterTts.stop();
    textController.dispose();
    super.dispose();
  }

  // Function to handle the speech synthesis
  Future<void> _speak() async {
    if (textController.text.isNotEmpty) {
      await flutterTts.setVolume(_volume);
      await flutterTts.setSpeechRate(_speechRate);
      await flutterTts.setPitch(_pitch);
      await flutterTts.setLanguage(_selectedLanguage);
      await flutterTts.speak(textController.text);
    }
  }

  // Function to stop the speech
  Future<void> _stop() async {
    await flutterTts.stop();
    setState(() {
      _isPlaying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Text to Speech'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: const TextStyle(
          color: Colors.black,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: <Widget>[
            // Text Input Card
            Card(
              elevation: 4,
              shadowColor: Colors.grey.withAlpha(51),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Enter your text:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: textController, // Assign the controller
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Enter text to speak...',
                        border: InputBorder.none,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Copy Button
                        FloatingActionButton(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: textController.text));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Text copied to clipboard!')),
                            );
                          },
                          backgroundColor: Colors.yellow,
                          mini: true,
                          elevation: 2,
                          child: const Icon(Icons.copy, color: Colors.white),
                        ),
                        // Delete Button
                        FloatingActionButton(
                          onPressed: () {
                            textController.clear();
                          },
                          backgroundColor: Colors.red,
                          mini: true,
                          elevation: 2,
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Settings Card
            Card(
              elevation: 4,
              shadowColor: Colors.grey.withAlpha(15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Language Dropdown
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: DropdownButton<String>(
                            value: _languageMap.keys.firstWhere(
                                (k) => _languageMap[k] == _selectedLanguage),
                            onChanged: (String? newValue) {
                              setState(() {
                                _selectedLanguage = _languageMap[newValue!]!;
                              });
                            },
                            items: _languageMap.keys
                                .map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value, style: const TextStyle(color: Colors.white)),
                              );
                            }).toList(),
                            dropdownColor: Colors.blue,
                            icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                            underline: const SizedBox(),
                          ),
                        ),
                        // Speaker/Stop Button
                        FloatingActionButton(
                          onPressed: _isPlaying ? _stop : _speak,
                          backgroundColor: Colors.orange,
                          mini: true,
                          elevation: 2,
                          child: Icon(
                            _isPlaying ? Icons.stop : Icons.volume_up,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildSliderRow('Speed', _speechRate, Colors.yellow, 0.0, 1.0, (val) {
                      setState(() => _speechRate = val);
                    }),
                    // Note: TTS pitch range is typically 0.5 to 2.0
                    _buildSliderRow('Pitch', _pitch, Colors.red, 0.5, 2.0, (val) {
                      setState(() => _pitch = val);
                    }),
                    _buildSliderRow('Volume', _volume, Colors.orange, 0.0, 1.0, (val) {
                      setState(() => _volume = val);
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Save Button (functionality not implemented)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  debugPrint("saving");
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                ),
                child: const Text(
                  'Save',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget for creating a slider row
  Widget _buildSliderRow(
      String label, double value, Color color, double min, double max, ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(width: 60, child: Text(label, style: const TextStyle(fontSize: 16))),
        Expanded(
          child: Slider(
            value: value,
            onChanged: onChanged,
            min: min,
            max: max,
            activeColor: Colors.blue,
            inactiveColor: Colors.blue.withAlpha(80),
            thumbColor: color,
          ),
        ),
      ],
    );
  }
}