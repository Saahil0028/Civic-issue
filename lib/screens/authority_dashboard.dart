import 'package:flutter/material.dart';
import '../models/issue.dart';

class AuthorityDashboard extends StatefulWidget {
  const AuthorityDashboard({super.key});

  @override
  State<AuthorityDashboard> createState() => _AuthorityDashboardState();
}

class _AuthorityDashboardState extends State<AuthorityDashboard> {
  // Sample data for prototype
  List<Issue> allIssues = [
    Issue(
      id: '1',
      title: 'Pothole on Main Street',
      description: 'Large pothole causing traffic issues',
      category: 'Roads',
      location: 'Bhayandar',
      reportedDate: DateTime.now().subtract(const Duration(days: 2)),
      reportedBy: 'Zuizz',
      status: IssueStatus.inProgress,
    ),
    Issue(
      id: '2',
      title: 'Street Light Not Working',
      description: 'Street light has been off for 3 days',
      category: 'Street Lights',
      location: 'Sanpada',
      reportedDate: DateTime.now().subtract(const Duration(days: 5)),
      reportedBy: 'Atharva',
      status: IssueStatus.pending,
    ),
    Issue(
      id: '3',
      title: 'Garbage Collection Delayed',
      description: 'Garbage not collected for 2 weeks',
      category: 'Garbage',
      location: 'Nerul',
      reportedDate: DateTime.now().subtract(const Duration(days: 14)),
      reportedBy: 'Priyanka',
      status: IssueStatus.pending,
    ),
    Issue(
      id: '4',
      title: 'Water Leak',
      description: 'Water pipe leak near school',
      category: 'Water',
      location: 'Vashi',
      reportedDate: DateTime.now().subtract(const Duration(days: 1)),
      reportedBy: 'Elamurugu',
      status: IssueStatus.resolved,
    ),
  ];

  String selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final filteredIssues = _getFilteredIssues();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Authority Dashboard'),
        backgroundColor: const Color(0xFF2E7CE4),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF8FAFC),
              Color(0xFFFEF3C7),
              Color(0xFFFEF9C3),
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Overview
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Issues',
                    allIssues.length.toString(),
                    Icons.report_problem,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Pending',
                    allIssues
                        .where((i) => i.status == IssueStatus.pending)
                        .length
                        .toString(),
                    Icons.pending,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Resolved',
                    allIssues
                        .where((i) => i.status == IssueStatus.resolved)
                        .length
                        .toString(),
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Filter Chips
            const Text(
              'Filter Issues',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Pending', 'In Progress', 'Resolved'].map((filter) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(filter),
                      selected: selectedFilter == filter,
                      onSelected: (selected) {
                        setState(() {
                          selectedFilter = filter;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
            // Issues List
            Text(
              'Issues (${filteredIssues.length})',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredIssues.length,
              itemBuilder: (context, index) {
                final issue = filteredIssues[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: _getStatusColor(issue.status),
                      child: Icon(
                        _getCategoryIcon(issue.category),
                        color: Colors.white,
                      ),
                    ),
                    title: Text(issue.title),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(issue.location),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _buildStatusChip(issue.status),
                            const Spacer(),
                            Text(
                              'By: ${issue.reportedBy}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Description:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(issue.description),
                            const SizedBox(height: 12),
                            Text(
                              'Reported: ${issue.reportedDate.day}/${issue.reportedDate.month}/${issue.reportedDate.year}',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            const SizedBox(height: 16),
                            // Action Buttons
                            if (issue.status != IssueStatus.resolved)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  if (issue.status == IssueStatus.pending)
                                    ElevatedButton(
                                      onPressed: () => _updateIssueStatus(issue.id, IssueStatus.inProgress),
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                                      child: const Text('Start Work', style: TextStyle(color: Colors.white)),
                                    ),
                                  if (issue.status == IssueStatus.inProgress)
                                    ElevatedButton(
                                      onPressed: () => _updateIssueStatus(issue.id, IssueStatus.resolved),
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                      child: const Text('Mark Resolved', style: TextStyle(color: Colors.white)),
                                    ),
                                  ElevatedButton(
                                    onPressed: () => _updateIssueStatus(issue.id, IssueStatus.rejected),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                    child: const Text('Reject', style: TextStyle(color: Colors.white)),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        ),
      ),
    );
  }

  List<Issue> _getFilteredIssues() {
    switch (selectedFilter) {
      case 'Pending':
        return allIssues.where((i) => i.status == IssueStatus.pending).toList();
      case 'In Progress':
        return allIssues.where((i) => i.status == IssueStatus.inProgress).toList();
      case 'Resolved':
        return allIssues.where((i) => i.status == IssueStatus.resolved).toList();
      default:
        return allIssues;
    }
  }

  void _updateIssueStatus(String issueId, IssueStatus newStatus) {
    setState(() {
      final index = allIssues.indexWhere((issue) => issue.id == issueId);
      if (index != -1) {
        allIssues[index] = Issue(
          id: allIssues[index].id,
          title: allIssues[index].title,
          description: allIssues[index].description,
          category: allIssues[index].category,
          location: allIssues[index].location,
          reportedDate: allIssues[index].reportedDate,
          reportedBy: allIssues[index].reportedBy,
          status: newStatus,
          imagePath: allIssues[index].imagePath,
        );
      }
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Issue status updated to ${newStatus.name}'),
        backgroundColor: _getStatusColor(newStatus),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 8,
      shadowColor: color.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              color.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Icon(icon, size: 28, color: color),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(IssueStatus status) {
    Color color;
    String text;
    switch (status) {
      case IssueStatus.pending:
        color = Colors.orange;
        text = 'Pending';
        break;
      case IssueStatus.inProgress:
        color = Colors.blue;
        text = 'In Progress';
        break;
      case IssueStatus.resolved:
        color = Colors.green;
        text = 'Resolved';
        break;
      case IssueStatus.rejected:
        color = Colors.red;
        text = 'Rejected';
        break;
    }
    return Chip(
      label: Text(text, style: const TextStyle(fontSize: 12)),
      backgroundColor: color.withValues(alpha: 0.1),
      labelStyle: TextStyle(color: color),
    );
  }

  Color _getStatusColor(IssueStatus status) {
    switch (status) {
      case IssueStatus.pending:
        return Colors.orange;
      case IssueStatus.inProgress:
        return Colors.blue;
      case IssueStatus.resolved:
        return Colors.green;
      case IssueStatus.rejected:
        return Colors.red;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Roads':
        return Icons.construction;
      case 'Street Lights':
        return Icons.lightbulb;
      case 'Water':
        return Icons.water;
      case 'Garbage':
        return Icons.delete;
      default:
        return Icons.report;
    }
  }
}
