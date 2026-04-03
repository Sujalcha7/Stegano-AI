import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock data for history
    final List<Map<String, dynamic>> mockHistory = [
      {
        'type': 'ENCODE',
        'file': 'classified_doc_v2.png',
        'date': 'Today, 14:32',
        'status': 'SUCCESS',
        'icon': Icons.lock,
      },
      {
        'type': 'DECODE',
        'file': 'unknown_source.jpg',
        'date': 'Yesterday, 09:15',
        'status': 'SUCCESS',
        'icon': Icons.lock_open,
      },
      {
        'type': 'ENCODE',
        'file': 'family_vacation.png',
        'date': 'Oct 12, 18:45',
        'status': 'FAILED',
        'icon': Icons.lock,
      },
      {
        'type': 'DECODE',
        'file': 'intercepted_comms.png',
        'date': 'Oct 10, 23:11',
        'status': 'SUCCESS',
        'icon': Icons.lock_open,
      },
      {
        'type': 'ENCODE',
        'file': 'blueprint_final.jpg',
        'date': 'Oct 08, 11:20',
        'status': 'SUCCESS',
        'icon': Icons.lock,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Operation Log'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        itemCount: mockHistory.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final item = mockHistory[index];
          final isSuccess = item['status'] == 'SUCCESS';
          
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                // Icon Container
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item['icon'],
                    size: 24,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
                
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item['type'],
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                          ),
                          Text(
                            item['date'],
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.secondary,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['file'],
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      
                      // Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isSuccess 
                              ? Theme.of(context).colorScheme.tertiaryContainer 
                              : Theme.of(context).colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          item['status'],
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: isSuccess 
                                    ? Theme.of(context).colorScheme.onTertiaryContainer
                                    : Theme.of(context).colorScheme.onErrorContainer,
                              ),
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
  }
}
