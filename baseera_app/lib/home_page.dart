import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app_clean/service/model_service.dart';
import 'package:flutter_app_clean/widgets/custom_button.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:http/http.dart' as http;

class HomePage extends StatefulWidget {
  final CameraDescription camera;

  const HomePage({super.key, required this.camera});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String result = '';
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  File? capturedImage;
  final speech = FlutterTts();
  late FlutterTts _flutterTts;
  late OnDeviceTranslator _onDeviceTranslator;
  bool isSpeaking = false;
  final ModelService _modelService = ModelService();
  @override
  void initState() {
    super.initState();
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );
    _initializeControllerFuture = _controller.initialize();
    _initTts();
    _initTranslator();
  }

  void _initTts() {
    _flutterTts = FlutterTts();
    _flutterTts.setStartHandler(() {
      setState(() {
        isSpeaking = true;
      });
    });
    _flutterTts.setCompletionHandler(() {
      setState(() {
        isSpeaking = false;
      });
    });
    _flutterTts.setErrorHandler((msg) {
      setState(() {
        isSpeaking = false;
      });
    });
  }

  Future<void> _initTranslator() async {
    _onDeviceTranslator = OnDeviceTranslator(
      sourceLanguage: TranslateLanguage.english,
      targetLanguage: TranslateLanguage.arabic,
    );
    final modelManager = OnDeviceTranslatorModelManager();

    bool englishDownloaded = await modelManager.isModelDownloaded(
      TranslateLanguage.english.bcpCode,
    );
    if (!englishDownloaded) {
      await modelManager.downloadModel(TranslateLanguage.english.bcpCode);
    }

    bool arabicDownloaded = await modelManager.isModelDownloaded(
      TranslateLanguage.arabic.bcpCode,
    );
    if (!arabicDownloaded) {
      await modelManager.downloadModel(TranslateLanguage.arabic.bcpCode);
    }
  }

  Future<void> _speakOrStop() async {
    if (isSpeaking) {
      await _flutterTts.stop();
      setState(() {
        isSpeaking = false;
      });
    } else {
      var result = await _flutterTts.speak("hello can you hear me");
      if (result == 1) {
        setState(() {
          isSpeaking = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _flutterTts.stop();
    _onDeviceTranslator.close();
    super.dispose();
  }

  Future<void> _takePicture() async {
    try {
      await _initializeControllerFuture;
      final XFile image = await _controller.takePicture();
      final savedImage = File(image.path);

      if (!mounted) return;
      setState(() {
        capturedImage = savedImage;
        result = 'Analyzing image...';
      });

      await _analyzeCapturedImage(livePhoto: savedImage);
    } catch (e) {
      debugPrint('Error taking picture: $e');
      if (!mounted) return;
      setState(() {
        result = 'Error taking picture: $e';
      });
    }
  }

  Future<void> _analyzeCapturedImage({required File livePhoto}) async {
    try {
      final String descriptionText = await _modelService.analyzeImage(
        live_photo: livePhoto,
      );

      final String translatedText = await _onDeviceTranslator.translateText(
        descriptionText,
      );

      if (!mounted) return;
      setState(() {
        result = translatedText;
      });

      await _flutterTts.setLanguage('ar-SA');
      await _flutterTts.speak(translatedText);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        result = 'Error: $e';
      });
      debugPrint('Analyze error: $e');
    }
  }

  // }

  Future<void> _processImageOCR() async {
    if (capturedImage == null) return;

    try {
      setState(() {
        result = 'Extracting English text (OCR)...';
      });

      final inputImage = InputImage.fromFilePath(capturedImage!.path);
      final textRecognizer = TextRecognizer(
        script: TextRecognitionScript.latin,
      );
      final RecognizedText recognizedText = await textRecognizer.processImage(
        inputImage,
      );

      String extractedText = recognizedText.text;
      await textRecognizer.close();

      if (extractedText.isEmpty) {
        setState(() {
          result = 'No text found in the image.';
        });
        await _flutterTts.setLanguage("en-US");
        await _flutterTts.speak("No text found in the image.");
        return;
      }

      setState(() {
        result = extractedText;
      });

      await _flutterTts.setLanguage("en-US");
      await _flutterTts.speak(extractedText);
    } catch (e) {
      setState(() {
        result = 'OCR Error: $e';
      });
      debugPrint('OCR error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Camera Capture')),
      body: Column(
        children: [
          Expanded(
            flex: capturedImage != null ? 1 : 5,
            child: Container(
              width: double.infinity,
              color: Colors.black,
              child: capturedImage != null
                  ? Image.file(capturedImage!, fit: BoxFit.contain)
                  : FutureBuilder<void>(
                      future: _initializeControllerFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done) {
                          return CameraPreview(_controller);
                        }
                        return const Center(child: CircularProgressIndicator());
                      },
                    ),
            ),
          ),

          if (capturedImage != null)
            Expanded(
              flex: 1,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                margin: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    result.isEmpty ? 'processing...' : result,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.start,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (capturedImage != null)
                  CustomButton(
                    onTap: () async {
                      await _flutterTts.stop();
                      setState(() {
                        capturedImage = null;
                        result = '';
                      });
                    },
                    text: 'Retake',
                  ),
                CustomButton(onTap: _takePicture, text: 'Analyze'),
                CustomButton(
                  text: 'OCR',
                  onTap: () async {
                    if (capturedImage == null) {
                      try {
                        await _initializeControllerFuture;
                        final XFile image = await _controller.takePicture();
                        setState(() {
                          capturedImage = File(image.path);
                        });
                      } catch (e) {
                        debugPrint('Error taking picture for OCR: $e');
                        return;
                      }
                    }
                    await _processImageOCR();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
