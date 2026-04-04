import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dio/dio.dart';

import '../../../core/network/stegano_api_service.dart';
import '../../../core/utils/file_picker_service.dart';

class EncodeScreen extends StatefulWidget {
  const EncodeScreen({super.key});

  @override
  State<EncodeScreen> createState() => _EncodeScreenState();
}

class _EncodeScreenState extends State<EncodeScreen> {
  double _embeddingDensity = 50.0;
  final TextEditingController _secretController = TextEditingController();
  final SteganoApiService _api = SteganoApiService();

  PlatformFile? _selectedImage;
  bool _isEncoding = false;
  bool _isDownloading = false;
  EncodeResult? _encodedResult;

  @override
  void dispose() {
    _secretController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await FilePickerService.pickImage();
    if (picked == null) {
      return;
    }

    setState(() {
      _selectedImage = picked;
    });
  }

  Future<void> _encodeData() async {
    if (_selectedImage == null) {
      _showMessage('Please select an image first.');
      return;
    }

    final secretText = _secretController.text.trim();
    if (secretText.isEmpty) {
      _showMessage('Please enter secret text to encode.');
      return;
    }

    setState(() {
      _isEncoding = true;
      _encodedResult = null;
    });

    try {
      final result = await _api.encodeImage(
        file: _selectedImage!,
        text: secretText,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _encodedResult = result;
      });
      _showMessage('Encoded successfully.');
    } on Exception catch (error) {
      _showMessage(_extractErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() {
          _isEncoding = false;
        });
      }
    }
  }

  String _extractErrorMessage(Object error) {
    if (error is DioException) {
      final detail = (error.error as BackendException?)?.message;
      return detail ?? error.message ?? 'Request failed. Please try again.';
    }
    return 'Error: ${error.toString()}';
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openEncodedImage() async {
    final encoded = _encodedResult;
    if (encoded == null) {
      return;
    }

    final url = Uri.parse(_api.resolveImageUrl(encoded.imageUrl));
    final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!launched) {
      _showMessage('Could not open image URL.');
    }
  }

  Future<void> _downloadEncodedImage() async {
    final encoded = _encodedResult;
    if (encoded == null || _isDownloading) {
      return;
    }

    setState(() {
      _isDownloading = true;
    });

    try {
      // Step 1: Fetch bytes from server (required by FilePicker on Android/iOS)
      final bytes = await _api.fetchImageBytes(encoded.imageUrl);

      if (!mounted) {
        return;
      }

      // Step 2: Use FilePicker to save with bytes
      final fileName = encoded.imageUrl.split('/').last;
      final savePath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save encoded image',
        fileName: fileName.isEmpty ? 'encoded_image.png' : fileName,
        bytes: Uint8List.fromList(bytes),
      );

      if (savePath != null && mounted) {
        _showMessage('Image saved successfully.');
      }
    } on Exception catch (error) {
      _showMessage(_extractErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Encode Data'),
        actions: [
          IconButton(icon: const Icon(Icons.help_outline), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover Image Selection Area
            Text(
              'Select Cover Image',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pickImage,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                height: 180,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.outlineVariant.withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.image_outlined,
                      size: 48,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _selectedImage == null
                          ? 'Tap to browse files'
                          : _selectedImage!.name,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Secret Data Input
            Text('Secret Data', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextField(
              controller: _secretController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Enter text to hide...',
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.5),
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Steganographic Slider (Embedding Density)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Embedding Density',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${_embeddingDensity.toInt()}%',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 8,
                activeTrackColor: Theme.of(context).colorScheme.primary,
                inactiveTrackColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest,
                thumbColor: Theme.of(context).colorScheme.primary,
                overlayColor: Theme.of(
                  context,
                ).colorScheme.primary.withOpacity(0.12),
              ),
              child: Slider(
                value: _embeddingDensity,
                min: 0,
                max: 100,
                onChanged: (value) {
                  setState(() {
                    _embeddingDensity = value;
                  });
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Higher density increases capacity but may degrade image quality.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 48),

            // Encode Button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isEncoding ? null : _encodeData,
                icon: _isEncoding
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.lock_outline),
                label: Text(_isEncoding ? 'ENCODING...' : 'ENCODE DATA'),
              ),
            ),
            if (_encodedResult != null) ...[
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _encodedResult!.message,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Image URL: ${_api.resolveImageUrl(_encodedResult!.imageUrl)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    OverflowBar(
                      alignment: MainAxisAlignment.end,
                      spacing: 12,
                      overflowSpacing: 12,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _openEncodedImage,
                          icon: const Icon(Icons.open_in_new),
                          label: const Text('Open'),
                        ),
                        FilledButton.icon(
                          onPressed: (_isEncoding || _isDownloading)
                              ? null
                              : _downloadEncodedImage,
                          icon: _isDownloading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.download),
                          label: Text(_isDownloading ? 'SAVING...' : 'Download'),
                          style: FilledButton.styleFrom(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
