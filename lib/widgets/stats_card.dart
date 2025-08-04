import 'package:flutter/material.dart';
import '../utils/file_utils.dart';

class StatsCard extends StatelessWidget {
  final Map<String, dynamic> stats;

  const StatsCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final totalDocuments = stats['totalDocuments'] as int;
    final totalSize = stats['totalSize'] as int;
    final favoriteCount = stats['favoriteCount'] as int;
    final typeBreakdown = stats['typeBreakdown'] as Map<String, int>;

    return Column(
      children: [
        // Overview Cards
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Total Documents',
                totalDocuments.toString(),
                Icons.folder,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Total Size',
                FileUtils.formatFileSize(totalSize),
                Icons.storage,
                Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Favorites',
                favoriteCount.toString(),
                Icons.favorite,
                Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'File Types',
                typeBreakdown.length.toString(),
                Icons.category,
                Colors.orange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        
        // File Type Breakdown
        if (typeBreakdown.isNotEmpty) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'File Type Breakdown',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...typeBreakdown.entries.map((entry) {
                    final percentage = (entry.value / totalDocuments * 100);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildTypeBreakdownItem(
                        context,
                        entry.key,
                        entry.value,
                        percentage,
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 20,
                  ),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeBreakdownItem(
    BuildContext context,
    String type,
    int count,
    double percentage,
  ) {
    final fileIcon = FileUtils.getFileIcon(type);
    final fileColor = FileUtils.getFileColor(type);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: fileColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            fileIcon,
            color: fileColor,
            size: 16,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    type.toUpperCase(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '$count files (${percentage.toStringAsFixed(1)}%)',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: percentage / 100,
                backgroundColor: fileColor.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation<Color>(fileColor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}