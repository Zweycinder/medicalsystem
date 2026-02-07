import 'package:flutter/material.dart';
import '../../models/audit_log.dart';
import '../../services/audit_service.dart';

class AuditLogsPage extends StatefulWidget {
  const AuditLogsPage({super.key});

  @override
  State<AuditLogsPage> createState() => _AuditLogsPageState();
}

class _AuditLogsPageState extends State<AuditLogsPage> {
  final AuditService _auditService = AuditService();
  List<AuditLog> _auditLogs = [];
  Map<String, dynamic> _statistics = {};
  bool _isLoading = true;
  bool _isLoadingStats = true;
  int _currentPage = 1;
  final int _pageSize = 50;
  bool _hasMore = true;

  TextEditingController t = TextEditingController();

  // Filters
  String _searchQuery = '';
  String _selectedAction = 'all';
  String _selectedTable = 'all';
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;

  @override
  void initState() {
    super.initState();
    _loadAuditLogs();
    _loadStatistics();
  }

  Future<void> _loadAuditLogs({bool reset = false}) async {
    if (reset) {
      setState(() {
        _currentPage = 1;
        _auditLogs = [];
        _isLoading = true;
      });
    }

    try {
      List<AuditLog> newLogs;

      if (_searchQuery.isNotEmpty) {
        newLogs = await _auditService.searchAuditLogs(_searchQuery);
      } else if (_selectedAction != 'all' || _selectedTable != 'all' || _selectedStartDate != null) {
        // Apply filters
        var allLogs = await _auditService.getAuditLogs(page: _currentPage, pageSize: _pageSize);

        // Apply client-side filtering
        newLogs = allLogs.where((log) {
          bool matches = true;
          if (_selectedAction != 'all') {
            matches = matches && log.action == _selectedAction;
          }
          if (_selectedTable != 'all') {
            matches = matches && log.tableName == _selectedTable;
          }
          if (_selectedStartDate != null) {
            matches = matches && log.createdAt.isAfter(_selectedStartDate!);
          }
          if (_selectedEndDate != null) {
            matches = matches && log.createdAt.isBefore(_selectedEndDate!.add(const Duration(days: 1)));
          }
          return matches;
        }).toList();
      } else {
        newLogs = await _auditService.getAuditLogs(page: _currentPage, pageSize: _pageSize);
      }

      setState(() {
        if (reset) {
          _auditLogs = newLogs;
        } else {
          _auditLogs.addAll(newLogs);
        }
        _hasMore = newLogs.length == _pageSize;
        _isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading audit logs: $e'), backgroundColor: Colors.red));
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadStatistics() async {
    setState(() => _isLoadingStats = true);
    try {
      _statistics = await _auditService.getAuditStatistics();
    } catch (e) {
      print('Error loading statistics: $e');
    } finally {
      setState(() => _isLoadingStats = false);
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _selectedStartDate ?? DateTime.now() : _selectedEndDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _selectedStartDate = picked;
        } else {
          _selectedEndDate = picked;
        }
      });
      _loadAuditLogs(reset: true);
    }
  }

  void _clearFilters() {
    setState(() {
      t.clear();
      _searchQuery = '';
      _selectedAction = 'all';
      _selectedTable = 'all';
      _selectedStartDate = null;
      _selectedEndDate = null;
    });
    _loadAuditLogs(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header Section
          _buildHeaderSection(),

          // Statistics Section
          _buildStatisticsSection(),

          // Filters Section
          _buildFiltersSection(),

          // Logs List
          Expanded(child: _buildLogsList()),
        ],
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
      decoration: BoxDecoration(
        color: Colors.blue.shade700,
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.assessment, color: Colors.white, size: 32),
              SizedBox(width: 12),
              Text(
                'Audit Logs',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('System activity monitoring and security tracking', style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.8))),
        ],
      ),
    );
  }

  Widget _buildStatisticsSection() {
    return Padding(padding: const EdgeInsets.all(24), child: _isLoadingStats ? _buildLoadingStatistics() : _buildStatisticsGrid());
  }

  Widget _buildLoadingStatistics() {
    return Card(
      elevation: 2,
      child: Container(
        padding: const EdgeInsets.all(24),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Loading statistics...', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsGrid() {
    return Card(
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.analytics, color: Colors.blue, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Activity Overview',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                SizedBox(width: 20,),
                ElevatedButton.icon(
                  label: Text('Refresh',style: TextStyle(color: Colors.blue),),
                  icon: Icon(Icons.refresh,color: Colors.blue,),
                  onPressed: () {
                    _loadAuditLogs(reset: true);
                    _loadStatistics();
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 20,
              runSpacing: 20,
              children: [
                _buildStatCard('Total Logs', _statistics['totalLogs']?.toString() ?? '0', Icons.list_alt, Colors.blue),
                _buildStatCard('Today', _statistics['todayLogs']?.toString() ?? '0', Icons.today, Colors.green),
                _buildStatCard('Yesterday', _statistics['yesterdayLogs']?.toString() ?? '0', Icons.history, Colors.orange),
                _buildStatCard('Last Week', _statistics['lastWeekLogs']?.toString() ?? '0', Icons.calendar_view_week, Colors.purple),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withOpacity(0.2), shape: BoxShape.circle),
                child: Icon(icon, size: 20, color: color),
              ),
              const Spacer(),
              Text(
                value,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Card(
        elevation: 2,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Search and Clear
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
                      ),
                      child: TextField(
                        controller: t,
                        onChanged: (value) {
                          _searchQuery = value;
                          _loadAuditLogs(reset: true);
                        },
                        decoration: InputDecoration(
                          hintText: 'Search audit logs...',
                          border: InputBorder.none,
                          prefixIcon: Icon(Icons.search, color: Colors.blue.shade700),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: Icon(Icons.clear, color: Colors.grey.shade600),
                                  onPressed: () => _searchPatients(''),
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Tooltip(
                    message: 'Clear all filters',
                    child: ElevatedButton.icon(
                      onPressed: _clearFilters,
                      icon: const Icon(Icons.filter_alt_off),
                      label: const Text('Clear'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade200, foregroundColor: Colors.grey.shade700, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Filter Row
              Row(
                children: [
                  Expanded(child: _buildFilterDropdown('Action', _selectedAction, ['all', 'INSERT', 'UPDATE', 'DELETE'], Icons.play_arrow)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildFilterDropdown('Table', _selectedTable, ['all', 'patients', 'appointments', 'encounters', 'medications', 'orders', 'users', 'problems', 'vitals'], Icons.table_chart),
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: _buildDateFilter('Start Date', true)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildDateFilter('End Date', false)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterDropdown(String label, String value, List<String> options, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: Icon(Icons.arrow_drop_down, color: Colors.blue.shade700),
              items: options.map((option) {
                return DropdownMenuItem(
                  value: option,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(option == 'all' ? 'All ${label}s' : option, style: TextStyle(color: option == 'all' ? Colors.grey.shade600 : Colors.black87)),
                  ),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  if (label == 'Action') {
                    _selectedAction = newValue!;
                  } else {
                    _selectedTable = newValue!;
                  }
                });
                _loadAuditLogs(reset: true);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateFilter(String label, bool isStartDate) {
    final selectedDate = isStartDate ? _selectedStartDate : _selectedEndDate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _selectDate(context, isStartDate),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, size: 20, color: Colors.blue.shade700),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    selectedDate == null ? 'Select date' : '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                    style: TextStyle(color: selectedDate == null ? Colors.grey.shade500 : Colors.black87),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogsList() {
    if (_isLoading && _auditLogs.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading audit logs...', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    if (_auditLogs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_searchQuery.isEmpty && _selectedAction == 'all' && _selectedTable == 'all' ? Icons.assignment : Icons.search_off, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty && _selectedAction == 'all' && _selectedTable == 'all' ? 'No Audit Logs' : 'No Matching Logs',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isEmpty && _selectedAction == 'all' && _selectedTable == 'all' ? 'System activity will appear here' : 'Try adjusting your filters or search terms',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: RefreshIndicator(
        onRefresh: () => _loadAuditLogs(reset: true),
        child: ListView.separated(
          itemCount: _auditLogs.length + (_hasMore ? 1 : 0),
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == _auditLogs.length) {
              _loadAuditLogs();
              return const Center(
                child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
              );
            }

            final log = _auditLogs[index];
            return _buildLogCard(log);
          },
        ),
      ),
    );
  }

  Widget _buildLogCard(AuditLog log) {
    return Card(
      elevation: 1,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showLogDetails(log),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: _getActionColor(log.action), width: 4)),
          ),
          child: Row(
            children: [
              // Action Icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(color: _getActionColor(log.action).withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(_getActionIcon(log.action), color: _getActionColor(log.action), size: 24),
              ),
              const SizedBox(width: 16),

              // Log Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${log.action} on ${log.tableName}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: _getActionColor(log.action).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            log.action,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _getActionColor(log.action)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Record: ${log.recordId}', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.person, size: 14, color: Colors.grey.shade500),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text('${log.userDisplayName} • ${log.userDisplayRole}', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 14, color: Colors.grey.shade500),
                        const SizedBox(width: 4),
                        Text(_formatDateTime(log.createdAt), style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                      ],
                    ),
                  ],
                ),
              ),

              // View Details Button
              IconButton(
                icon: Icon(Icons.visibility, color: Colors.blue.shade700),
                onPressed: () => _showLogDetails(log),
                tooltip: 'View Details',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getActionColor(String action) {
    switch (action) {
      case 'INSERT':
        return Colors.green;
      case 'UPDATE':
        return Colors.blue;
      case 'DELETE':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getActionIcon(String action) {
    switch (action) {
      case 'INSERT':
        return Icons.add;
      case 'UPDATE':
        return Icons.edit;
      case 'DELETE':
        return Icons.delete;
      default:
        return Icons.info;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _showLogDetails(AuditLog log) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(24),
            width: 800,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: _getActionColor(log.action).withOpacity(0.1), shape: BoxShape.circle),
                      child: Icon(_getActionIcon(log.action), color: _getActionColor(log.action)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('${log.action} on ${log.tableName}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const SizedBox(height: 24),
                _buildDetailRow('Record ID', log.recordId),
                _buildDetailRow('User', '${log.userDisplayName} (${log.userEmail})'),
                _buildDetailRow('Role', log.userDisplayRole),
                _buildDetailRow('Time', log.createdAt.toString()),
          
                if (log.oldValues != null && log.oldValues!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Old Values:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Text(_formatJson(log.oldValues!), style: const TextStyle(fontFamily: 'Monospace')),
                  ),
                ],
          
                if (log.newValues != null && log.newValues!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('New Values:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Text(_formatJson(log.newValues!), style: const TextStyle(fontFamily: 'Monospace')),
                  ),
                ],
          
                const SizedBox(height: 24),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _formatJson(Map<String, dynamic> json) {
    final buffer = StringBuffer();
    json.forEach((key, value) {
      buffer.writeln('  $key: $value');
    });
    return buffer.toString();
  }

  void _searchPatients(String query) {
    _searchQuery = query;
    _loadAuditLogs(reset: true);
  }
}
