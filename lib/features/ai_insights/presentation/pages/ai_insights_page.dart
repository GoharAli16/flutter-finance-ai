import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/providers.dart';
import '../widgets/insight_card.dart';
import '../widgets/insight_filter.dart';
import '../widgets/ai_chat_widget.dart';
import '../widgets/spending_analysis.dart';
import '../widgets/budget_recommendations.dart';

class AIInsightsPage extends ConsumerStatefulWidget {
  const AIInsightsPage({super.key});

  @override
  ConsumerState<AIInsightsPage> createState() => _AIInsightsPageState();
}

class _AIInsightsPageState extends ConsumerState<AIInsightsPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = 'All';
  bool _isGeneratingInsights = false;

  final List<String> _filterOptions = ['All', 'High Priority', 'Budget', 'Savings', 'Trends'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
                          'AI Insights',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: _generateNewInsights,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Filter Chips
                  InsightFilter(
                    selectedFilter: _selectedFilter,
                    filters: _filterOptions,
                    onFilterChanged: (filter) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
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
                  Tab(text: 'Insights'),
                  Tab(text: 'Analysis'),
                  Tab(text: 'Chat'),
                ],
              ),
            ),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildInsightsTab(theme),
                  _buildAnalysisTab(theme),
                  _buildChatTab(theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightsTab(ThemeData theme) {
    return RefreshIndicator(
      onRefresh: _generateNewInsights,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // AI Insights Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary.withOpacity(0.1),
                  theme.colorScheme.secondary.withOpacity(0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.psychology,
                  size: 48,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  'AI-Powered Financial Insights',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Get personalized recommendations based on your spending patterns',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Insights List
          ..._getFilteredInsights().map((insight) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: InsightCard(
                  insight: insight,
                  onDismiss: () => _dismissInsight(insight['id']),
                  onAction: () => _handleInsightAction(insight),
                ),
              )),

          // Generate New Insights Button
          if (_isGeneratingInsights)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              ),
            )
          else
            Center(
              child: ElevatedButton.icon(
                onPressed: _generateNewInsights,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Generate New Insights'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAnalysisTab(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Spending Analysis
          SpendingAnalysis(
            monthlySpending: 6243.67,
            averageDaily: 208.12,
            topCategory: 'Food & Dining',
            categoryBreakdown: {
              'Food & Dining': 35.0,
              'Transportation': 25.0,
              'Shopping': 22.0,
              'Entertainment': 12.0,
              'Others': 6.0,
            },
          ),
          const SizedBox(height: 24),

          // Budget Recommendations
          BudgetRecommendations(
            recommendations: [
              {
                'title': 'Reduce Dining Out',
                'description': 'You spend 35% of your budget on food. Consider cooking more at home.',
                'potentialSavings': 450.0,
                'difficulty': 'Easy',
                'category': 'Food & Dining',
              },
              {
                'title': 'Optimize Transportation',
                'description': 'Consider carpooling or public transport to save on gas.',
                'potentialSavings': 120.0,
                'difficulty': 'Medium',
                'category': 'Transportation',
              },
              {
                'title': 'Review Subscriptions',
                'description': 'Cancel unused subscriptions to save monthly.',
                'potentialSavings': 80.0,
                'difficulty': 'Easy',
                'category': 'Entertainment',
              },
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChatTab(ThemeData theme) {
    return const AIChatWidget();
  }

  List<Map<String, dynamic>> _getFilteredInsights() {
    final allInsights = [
      {
        'id': '1',
        'type': 'budget_alert',
        'title': 'Budget Alert: Food & Dining',
        'description': 'You\'ve spent 85% of your monthly food budget. Consider reducing dining out this week.',
        'priority': 'high',
        'action': 'View Budget',
        'confidence': 0.92,
        'category': 'Budget',
      },
      {
        'id': '2',
        'type': 'savings_opportunity',
        'title': 'Savings Opportunity',
        'description': 'You could save \$200/month by cooking at home 3 more times per week.',
        'priority': 'medium',
        'action': 'See Details',
        'confidence': 0.78,
        'category': 'Savings',
      },
      {
        'id': '3',
        'type': 'spending_trend',
        'title': 'Spending Trend Analysis',
        'description': 'Your entertainment spending increased 40% this month compared to last month.',
        'priority': 'medium',
        'action': 'View Trends',
        'confidence': 0.85,
        'category': 'Trends',
      },
      {
        'id': '4',
        'type': 'unusual_activity',
        'title': 'Unusual Spending Detected',
        'description': 'A \$500 transaction at an electronics store is unusual for your spending pattern.',
        'priority': 'high',
        'action': 'Verify Transaction',
        'confidence': 0.95,
        'category': 'Budget',
      },
      {
        'id': '5',
        'type': 'goal_progress',
        'title': 'Goal Progress Update',
        'description': 'Great job! You\'re 75% towards your emergency fund goal.',
        'priority': 'low',
        'action': 'View Goals',
        'confidence': 0.88,
        'category': 'Savings',
      },
    ];

    if (_selectedFilter == 'All') return allInsights;

    return allInsights.where((insight) {
      switch (_selectedFilter) {
        case 'High Priority':
          return insight['priority'] == 'high';
        case 'Budget':
          return insight['category'] == 'Budget';
        case 'Savings':
          return insight['category'] == 'Savings';
        case 'Trends':
          return insight['category'] == 'Trends';
        default:
          return true;
      }
    }).toList();
  }

  Future<void> _generateNewInsights() async {
    setState(() {
      _isGeneratingInsights = true;
    });

    // Simulate AI processing time
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isGeneratingInsights = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('New insights generated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _dismissInsight(String insightId) {
    setState(() {
      // Remove insight from list
    });
  }

  void _handleInsightAction(Map<String, dynamic> insight) {
    // Handle insight action based on type
    final action = insight['action'] as String;
    
    switch (action) {
      case 'View Budget':
        // Navigate to budget page
        break;
      case 'See Details':
        // Show detailed analysis
        break;
      case 'View Trends':
        // Navigate to trends page
        break;
      case 'Verify Transaction':
        // Navigate to transaction details
        break;
      case 'View Goals':
        // Navigate to goals page
        break;
    }
  }
}
