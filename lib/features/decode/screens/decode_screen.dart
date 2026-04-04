import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';

import '../../../core/network/stegano_api_service.dart';
import '../../../core/utils/file_picker_service.dart';

class DecodeScreen extends StatefulWidget {
  const DecodeScreen({super.key});

  @override
  State<DecodeScreen> createState() => _DecodeScreenState();
}

class _DecodeScreenState extends State<DecodeScreen> {
  bool _isDecoding = false;
  String? _decodedResult;
  PlatformFile? _selectedImage;
  final SteganoApiService _api = SteganoApiService();

  Future<void> _pickImage() async {
    final picked = await FilePickerService.pickImage();
    if (picked == null) {
      return;
    }

    setState(() {
      _selectedImage = picked;
    });
  }

  Future<void> _decodeData() async {
    if (_selectedImage == null) {
      _showMessage('Please select an image first.');
      return;
    }

    setState(() {
      _isDecoding = true;
      _decodedResult = null;
    });

    try {
      final response = await _api.decodeImage(file: _selectedImage!);
      if (mounted) {
        setState(() {
          _decodedResult = response.hiddenText;
        });
      }
    } on Exception catch (error) {
      _showMessage(_extractErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() {
          _isDecoding = false;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Decode Data'),
        actions: [
          IconButton(icon: const Icon(Icons.help_outline), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Target Image Selection Area
            Text(
              'Select Encoded Image',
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
                      Icons.image_search,
                      size: 48,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _selectedImage == null
                          ? 'Tap to locate target file...'
                          : _selectedImage!.name,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Decode Button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isDecoding ? null : _decodeData,
                icon: _isDecoding
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.lock_open_outlined),
                label: Text(_isDecoding ? 'DECRYPTING...' : 'DECODE DATA'),
              ),
            ),

            const SizedBox(height: 48),

            // Result Area
            if (_decodedResult != null) ...[
              Text(
                'Decrypted Payload',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _decodedResult!,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontFamily: 'Courier', // Give it a terminal vibe
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
