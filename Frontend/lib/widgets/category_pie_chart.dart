import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';

class CategoryPieChart extends StatelessWidget {
  final List<Map<String, dynamic>> categoryData;
  final String title;
  final double height;

  const CategoryPieChart({
    super.key,
    required this.categoryData,
    this.title = 'Spending by Category',
    this.height = 300,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Chart Title
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 16),
          
          // Chart and Legend
          Expanded(
            child: categoryData.isEmpty
                ? _buildEmptyState()
                : Row(
                    children: [
                      // Pie Chart
                      Expanded(
                        flex: 2,
                        child: PieChart(_buildPieChartData()),
                      ),
                      const SizedBox(width: 16),
                      // Legend
                      Expanded(
                        flex: 1,
                        child: _buildLegend(),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.pie_chart,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 8),
          Text(
            'No category data yet',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categories',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            itemCount: categoryData.length,
            itemBuilder: (context, index) {
              final category = categoryData[index];
              final color = _getCategoryColor(index);
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category['category'],
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF1A1A1A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '\$${(((category['amount'] is int) ? (category['amount'] as int).toDouble() : (category['amount'] as double? ?? 0.0))).toStringAsFixed(0)}',
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF20B2AA),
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
        ),
      ],
    );
  }

  PieChartData _buildPieChartData() {
    final sections = <PieChartSectionData>[];
    
    for (int i = 0; i < categoryData.length; i++) {
      final category = categoryData[i];
      final double percentage = (category['percentage'] is int)
          ? (category['percentage'] as int).toDouble()
          : (category['percentage'] as double? ?? 0.0);
      final double amount = (category['amount'] is int)
          ? (category['amount'] as int).toDouble()
          : (category['amount'] as double? ?? 0.0);
      
      sections.add(
        PieChartSectionData(
          color: _getCategoryColor(i),
          value: percentage,
          title: '${percentage.toStringAsFixed(1)}%',
          radius: 60,
          titleStyle: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
          badgeWidget: amount > 0 ? Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Icon(
              _getCategoryIcon(category['category']),
              size: 12,
              color: _getCategoryColor(i),
            ),
          ) : null,
          badgePositionPercentageOffset: 1.2,
        ),
      );
    }

    return PieChartData(
      sections: sections,
      centerSpaceRadius: 40,
      sectionsSpace: 2,
      pieTouchData: PieTouchData(
        enabled: true,
        touchCallback: (FlTouchEvent event, pieTouchResponse) {
          // Handle touch events if needed
        },
      ),
    );
  }

  Color _getCategoryColor(int index) {
    const colors = [
      Color(0xFF20B2AA), // Teal
      Color(0xFF4299E1), // Blue
      Color(0xFF48BB78), // Green
      Color(0xFFED8936), // Orange
      Color(0xFF9F7AEA), // Purple
      Color(0xFFEF4444), // Red
      Color(0xFFF59E0B), // Yellow
      Color(0xFF10B981), // Emerald
      Color(0xFF8B5CF6), // Violet
      Color(0xFF06B6D4), // Cyan
    ];
    return colors[index % colors.length];
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food & dining':
      case 'food':
        return Icons.restaurant;
      case 'transportation':
        return Icons.directions_car;
      case 'shopping':
        return Icons.shopping_bag;
      case 'entertainment':
        return Icons.movie;
      case 'bills & utilities':
      case 'utilities':
        return Icons.receipt;
      case 'travel':
        return Icons.flight;
      case 'healthcare':
        return Icons.local_hospital;
      case 'education':
        return Icons.school;
      case 'groceries':
        return Icons.local_grocery_store;
      case 'other':
      default:
        return Icons.category;
    }
  }
}
