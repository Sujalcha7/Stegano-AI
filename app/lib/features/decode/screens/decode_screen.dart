import 'package:flutter/material.dart';

class DecodeScreen extends StatefulWidget {
  const DecodeScreen({super.key});

  @override
  State<DecodeScreen> createState() => _DecodeScreenState();
}

class _DecodeScreenState extends State<DecodeScreen> {
  bool _isDecoding = false;
  String? _decodedResult;

  void _simulateDecryption() async {
    setState(() {
      _isDecoding = true;
      _decodedResult = null;
    });

    // Simulate delay
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isDecoding = false;
        _decodedResult = "This is a highly classified secret extracted from the image. The ghost stays in the machine.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Decode Data'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {},
          ),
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
              onTap: () {
                // TODO: Implement image picker
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                height: 180,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.5),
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
                      'Tap to locate target file...',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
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
                onPressed: _isDecoding ? null : _simulateDecryption,
                icon: _isDecoding 
                    ? const SizedBox(
                        width: 20, 
                        height: 20, 
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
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
