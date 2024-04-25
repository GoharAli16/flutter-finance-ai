import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../../core/providers/providers.dart';
import '../widgets/budget_category_card.dart';
import '../widgets/budget_progress_chart.dart';
import '../widgets/add_budget_dialog.dart';
import '../widgets/budget_insights.dart';

class BudgetPage extends ConsumerStatefulWidget {
  const BudgetPage({super.key});

  @override
  ConsumerState<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends ConsumerState<BudgetPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  String _selectedTimeRange = 'Monthly';
  bool _isLoading = false;

  final List<String> _timeRanges = ['Weekly', 'Monthly', 'Yearly'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      Expanded(
                        child: Text(
                          'Budget Management',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: _showAddBudgetDialog,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Time Range Selector
                  Row(
                    children: _timeRanges.map((range) {
                      final isSelected = _selectedTimeRange == range;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedTimeRange = range;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.outline,
                                ),
                              ),
                              child: Text(
                                range,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: isSelected
                                      ? Colors.white
                                      : theme.colorScheme.onSurface,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            // Tab Bar
            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: theme.colorScheme.onSurface,
                tabs: const [
                  Tab(text: 'Overview'),
                  Tab(text: 'Categories'),
                ],
              ),
            ),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildOverviewTab(theme),
                  _buildCategoriesTab(theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(ThemeData theme) {
    return RefreshIndicator(
      onRefresh: _refreshBudgetData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Budget Summary Card
            _buildBudgetSummaryCard(theme),
            const SizedBox(height: 24),

            // Budget Progress Chart
            BudgetProgressChart(
              data: _getBudgetProgressData(),
              timeRange: _selectedTimeRange,
            ),
            const SizedBox(height: 24),

            // Budget Insights
            BudgetInsights(
              insights: [
                {
                  'title': 'Budget Performance',
                  'description': 'You\'re on track with 7 out of 10 categories',
                  'type': 'success',
                },
                {
                  'title': 'Overspending Alert',
                  'description': 'Food & Dining is 15% over budget',
                  'type': 'warning',
                },
                {
                  'title': 'Savings Opportunity',
                  'description': 'You can save \$200 by reducing entertainment spending',
                  'type': 'info',
                },
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoriesTab(ThemeData theme) {
    return RefreshIndicator(
      onRefresh: _refreshBudgetData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Budget Categories
          ..._getBudgetCategories().map((category) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: BudgetCategoryCard(
                  category: category,
                  onEdit: () => _editBudgetCategory(category),
                  onDelete: () => _deleteBudgetCategory(category),
                ),
              )),

          // Add Category Button
          Container(
            width: double.infinity,
            height: 60,
            decoration: BoxDecoration(
              border: Border.all(
                color: theme.colorScheme.outline,
                style: BorderStyle.solid,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextButton.icon(
              onPressed: _showAddBudgetDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add Budget Category'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetSummaryCard(ThemeData theme) {
    final totalBudget = 5000.0;
    final totalSpent = 3750.0;
    final remaining = totalBudget - totalSpent;
    final percentage = (totalSpent / totalBudget * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Budget Summary',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: percentage > 90
                        ? Colors.red.withOpacity(0.1)
                        : percentage > 75
                            ? Colors.orange.withOpacity(0.1)
                            : Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$percentage% Used',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: percentage > 90
                          ? Colors.red
                          : percentage > 75
                              ? Colors.orange
                              : Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    'Total Budget',
                    '\$${totalBudget.toStringAsFixed(0)}',
                    Icons.account_balance_wallet,
                    theme.colorScheme.primary,
                    theme,
                  ),
                ),
                Expanded(
                  child: _buildSummaryItem(
                    'Spent',
                    '\$${totalSpent.toStringAsFixed(0)}',
                    Icons.trending_down,
                    Colors.red,
                    theme,
                  ),
                ),
                Expanded(
                  child: _buildSummaryItem(
                    'Remaining',
                    '\$${remaining.toStringAsFixed(0)}',
                    Icons.savings,
                    Colors.green,
                    theme,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            LinearProgressIndicator(
              value: totalSpent / totalBudget,
              backgroundColor: theme.colorScheme.outline.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(
                percentage > 90
                    ? Colors.red
                    : percentage > 75
                        ? Colors.orange
                        : Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    String label,
    String value,
    IconData icon,
    Color color,
    ThemeData theme,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _getBudgetProgressData() {
    return [
      {'category': 'Food & Dining', 'budget': 800.0, 'spent': 680.0},
      {'category': 'Transportation', 'budget': 400.0, 'spent': 320.0},
      {'category': 'Shopping', 'budget': 600.0, 'spent': 450.0},
      {'category': 'Entertainment', 'budget': 300.0, 'spent': 280.0},
      {'category': 'Bills & Utilities', 'budget': 500.0, 'spent': 500.0},
      {'category': 'Healthcare', 'budget': 200.0, 'spent': 150.0},
      {'category': 'Travel', 'budget': 1000.0, 'spent': 750.0},
      {'category': 'Education', 'budget': 300.0, 'spent': 200.0},
      {'category': 'Others', 'budget': 400.0, 'spent': 300.0},
    ];
  }

  List<Map<String, dynamic>> _getBudgetCategories() {
    return [
      {
        'id': '1',
        'name': 'Food & Dining',
        'budget': 800.0,
        'spent': 680.0,
        'color': Colors.red,
        'icon': Icons.restaurant,
      },
      {
        'id': '2',
        'name': 'Transportation',
        'budget': 400.0,
        'spent': 320.0,
        'color': Colors.blue,
        'icon': Icons.directions_car,
      },
      {
        'id': '3',
        'name': 'Shopping',
        'budget': 600.0,
        'spent': 450.0,
        'color': Colors.green,
        'icon': Icons.shopping_bag,
      },
      {
        'id': '4',
        'name': 'Entertainment',
        'budget': 300.0,
        'spent': 280.0,
        'color': Colors.orange,
        'icon': Icons.movie,
      },
      {
        'id': '5',
        'name': 'Bills & Utilities',
        'budget': 500.0,
        'spent': 500.0,
        'color': Colors.purple,
        'icon': Icons.receipt,
      },
    ];
  }

  Future<void> _refreshBudgetData() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
    });
  }

  void _showAddBudgetDialog() {
    showDialog(
      context: context,
      builder: (context) => const AddBudgetDialog(),
    );
  }

  void _editBudgetCategory(Map<String, dynamic> category) {
    // Navigate to edit budget category page
  }

  void _deleteBudgetCategory(Map<String, dynamic> category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Budget Category'),
        content: Text('Are you sure you want to delete ${category['name']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Delete category
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
