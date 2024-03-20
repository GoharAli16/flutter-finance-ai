import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../../core/providers/providers.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/balance_card.dart';
import '../widgets/quick_actions.dart';
import '../widgets/spending_chart.dart';
import '../widgets/recent_transactions.dart';
import '../widgets/ai_insights_card.dart';
import '../widgets/category_breakdown.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTimeRange = 0;

  final List<String> _timeRanges = ['Week', 'Month', 'Year'];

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
    final isDarkMode = ref.watch(isDarkModeProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Refresh data
            await Future.delayed(const Duration(seconds: 1));
          },
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 120,
                floating: false,
                pinned: true,
                backgroundColor: theme.colorScheme.surface,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  title: const Text('Dashboard'),
                  background: DashboardHeader(
                    onTimeRangeChanged: (index) {
                      setState(() {
                        _selectedTimeRange = index;
                      });
                    },
                    selectedTimeRange: _selectedTimeRange,
                    timeRanges: _timeRanges,
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {
                      // Navigate to notifications
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () {
                      // Navigate to settings
                    },
                  ),
                ],
              ),

              // Balance Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: BalanceCard(
                    totalBalance: 12543.67,
                    monthlyIncome: 8500.00,
                    monthlyExpenses: 6243.67,
                    savings: 2256.33,
                  ),
                ),
              ),

              // Quick Actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: QuickActions(
                    onAddTransaction: () {
                      // Navigate to add transaction
                    },
                    onViewBudget: () {
                      // Navigate to budget
                    },
                    onAIInsights: () {
                      // Navigate to AI insights
                    },
                    onScanReceipt: () {
                      // Open camera for receipt scanning
                    },
                  ),
                ),
              ),

              // Tab Bar
              SliverToBoxAdapter(
                child: Container(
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
                      Tab(text: 'Analytics'),
                    ],
                  ),
                ),
              ),

              // Tab Content
              SliverFillRemaining(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Overview Tab
                    SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          // AI Insights Card
                          AIInsightsCard(
                            insights: [
                              {
                                'title': 'Budget Alert',
                                'description': 'You\'ve spent 85% of your food budget',
                                'priority': 'high',
                                'action': 'View Budget',
                              },
                              {
                                'title': 'Savings Opportunity',
                                'description': 'You could save \$200 by reducing dining out',
                                'priority': 'medium',
                                'action': 'See Details',
                              },
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Recent Transactions
                          RecentTransactions(
                            transactions: [
                              {
                                'title': 'Grocery Store',
                                'amount': -45.67,
                                'category': 'Food',
                                'time': '2 hours ago',
                                'icon': Icons.shopping_cart,
                              },
                              {
                                'title': 'Salary',
                                'amount': 3500.00,
                                'category': 'Income',
                                'time': '1 day ago',
                                'icon': Icons.account_balance,
                              },
                              {
                                'title': 'Gas Station',
                                'amount': -32.50,
                                'category': 'Transportation',
                                'time': '2 days ago',
                                'icon': Icons.local_gas_station,
                              },
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Category Breakdown
                          CategoryBreakdown(
                            categories: [
                              {'name': 'Food & Dining', 'amount': 450.00, 'percentage': 35.0, 'color': Colors.red},
                              {'name': 'Transportation', 'amount': 320.00, 'percentage': 25.0, 'color': Colors.blue},
                              {'name': 'Shopping', 'amount': 280.00, 'percentage': 22.0, 'color': Colors.green},
                              {'name': 'Entertainment', 'amount': 150.00, 'percentage': 12.0, 'color': Colors.orange},
                              {'name': 'Others', 'amount': 80.00, 'percentage': 6.0, 'color': Colors.grey},
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Analytics Tab
                    SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          // Spending Chart
                          SpendingChart(
                            data: _getSpendingData(),
                            timeRange: _timeRanges[_selectedTimeRange],
                          ),
                          const SizedBox(height: 16),

                          // Monthly Trends
                          _buildMonthlyTrendsCard(theme),
                          const SizedBox(height: 16),

                          // Goals Progress
                          _buildGoalsProgressCard(theme),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<FlSpot> _getSpendingData() {
    // Mock data for spending chart
    return [
      const FlSpot(0, 200),
      const FlSpot(1, 350),
      const FlSpot(2, 180),
      const FlSpot(3, 420),
      const FlSpot(4, 300),
      const FlSpot(5, 250),
      const FlSpot(6, 380),
    ];
  }

  Widget _buildMonthlyTrendsCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Monthly Trends',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTrendItem(
                    'Income',
                    '\$8,500',
                    '+12%',
                    Colors.green,
                    Icons.trending_up,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTrendItem(
                    'Expenses',
                    '\$6,244',
                    '+8%',
                    Colors.red,
                    Icons.trending_down,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendItem(String label, String value, String change, Color color, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          change,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildGoalsProgressCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Financial Goals',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildGoalProgress(
              'Emergency Fund',
              0.75,
              '\$7,500 / \$10,000',
              Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildGoalProgress(
              'Vacation Fund',
              0.45,
              '\$1,350 / \$3,000',
              Colors.orange,
            ),
            const SizedBox(height: 12),
            _buildGoalProgress(
              'New Car',
              0.20,
              '\$4,000 / \$20,000',
              Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalProgress(String title, double progress, String amount, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              amount,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: color.withOpacity(0.2),
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ],
    );
  }
}
