import 'package:flutter/material.dart';
import '../../api.dart';
import '../widgets/dashboard/sidebar.dart';
import '../widgets/dashboard/top_nav_bar.dart';
import '../utils/responsive.dart';

class ApiTestScreen extends StatefulWidget {
  const ApiTestScreen({Key? key}) : super(key: key);

  @override
  State<ApiTestScreen> createState() => _ApiTestScreenState();
}

class _ApiTestScreenState extends State<ApiTestScreen> {
  bool _isLoading = false;
  String _testResult = '';
  Map<String, dynamic>? _detailedResult;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final isTablet = Responsive.isTablet(context);
    final isDesktop = Responsive.isDesktop(context);

    return Scaffold(
      key: _scaffoldKey,
      drawer: isMobile ? const Sidebar(currentRoute: '/api_test') : null,
      body: Row(
        children: [
          // Sidebar untuk desktop dan tablet
          if (!isMobile) const Sidebar(currentRoute: '/api_test'),

          // Main content
          Expanded(
            child: Column(
              children: [
                // Top Navigation Bar with Safe Area
                SafeArea(
                  child: TopNavBar(
                    isMobile: isMobile,
                    scaffoldKey: _scaffoldKey,
                    showMenuButton: isMobile,
                    searchController: _searchController,
                    searchHint: 'Search API tests...',
                    onNotificationTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Notifications')),
                      );
                    },
                    onMessageTap: () {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(const SnackBar(content: Text('Messages')));
                    },
                  ),
                ),

                // Main Content with Safe Area
                Expanded(
                  child: SafeArea(
                    child: Container(
                      color: const Color(0xFFFFFFFF),
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(isMobile ? 16 : 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Section
                            _buildHeader(isMobile),

                            const SizedBox(height: 24),

                            // API Information Card
                            _buildApiInfoCard(isMobile),

                            const SizedBox(height: 24),

                            // Test Buttons Section
                            _buildTestButtonsSection(isMobile),

                            const SizedBox(height: 24),

                            // Results Section
                            if (_detailedResult != null)
                              _buildResultsSection(isMobile),

                            const SizedBox(height: 24),

                            // Clear Results Button
                            if (_testResult.isNotEmpty ||
                                _detailedResult != null)
                              _buildClearButton(isMobile),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.wifi_find_outlined,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'API Connection Test',
                    style: TextStyle(
                      fontSize: isMobile ? 24 : 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D3748),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Test and monitor your API connection status',
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildApiInfoCard(bool isMobile) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[600], size: 20),
                const SizedBox(width: 8),
                Text(
                  'API Information',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3748),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Base URL', Api.baseUrl, isMobile),
            const SizedBox(height: 8),
            _buildInfoRow('Status', _getStatusText(), isMobile),
            const SizedBox(height: 8),
            _buildInfoRow('Last Test', _getLastTestTime(), isMobile),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, bool isMobile) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: isMobile ? 80 : 100,
          child: Text(
            '$label:',
            style: TextStyle(
              fontSize: isMobile ? 13 : 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: isMobile ? 13 : 14,
              color: const Color(0xFF2D3748),
              fontFamily: 'monospace',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTestButtonsSection(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Connection Tests',
          style: TextStyle(
            fontSize: isMobile ? 18 : 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3748),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildTestButton(
              'Basic Connection',
              Icons.wifi,
              Colors.green,
              _testBasicConnection,
              isMobile,
            ),
            _buildTestButton(
              'Detailed Test',
              Icons.analytics,
              Colors.blue,
              _testDetailedConnection,
              isMobile,
            ),
            _buildTestButton(
              'Base URL Test',
              Icons.link,
              Colors.orange,
              _testBaseUrlConnection,
              isMobile,
            ),
            _buildTestButton(
              'Timeout Test',
              Icons.timer,
              Colors.purple,
              _testWithTimeout,
              isMobile,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTestButton(
    String title,
    IconData icon,
    Color color,
    VoidCallback onPressed,
    bool isMobile,
  ) {
    return SizedBox(
      width: isMobile ? double.infinity : 200,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : onPressed,
        icon: Icon(icon, size: isMobile ? 18 : 20),
        label: Text(
          title,
          style: TextStyle(
            fontSize: isMobile ? 14 : 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 20,
            vertical: isMobile ? 12 : 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          shadowColor: color.withOpacity(0.3),
        ),
      ),
    );
  }

  Widget _buildResultsSection(bool isMobile) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.assessment, color: Colors.green[600], size: 20),
                const SizedBox(width: 8),
                Text(
                  'Test Results',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3748),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildResultItem(
              'Success',
              _detailedResult!['success'].toString(),
              isMobile,
            ),
            if (_detailedResult!['statusCode'] != null)
              _buildResultItem(
                'Status Code',
                _detailedResult!['statusCode'].toString(),
                isMobile,
              ),
            if (_detailedResult!['url'] != null)
              _buildResultItem('URL', _detailedResult!['url'], isMobile),
            if (_detailedResult!['error'] != null)
              _buildResultItem(
                'Error',
                _detailedResult!['error'],
                isMobile,
                isError: true,
              ),
            if (_detailedResult!['body'] != null &&
                _detailedResult!['body'].isNotEmpty)
              _buildResultItem(
                'Response Body',
                _detailedResult!['body'],
                isMobile,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultItem(
    String label,
    String value,
    bool isMobile, {
    bool isError = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: isMobile ? 80 : 100,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: isMobile ? 13 : 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isError ? Colors.red[50] : Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isError ? Colors.red[200]! : Colors.grey[200]!,
                ),
              ),
              child: Text(
                value,
                style: TextStyle(
                  fontSize: isMobile ? 12 : 13,
                  color: isError ? Colors.red[700] : const Color(0xFF2D3748),
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClearButton(bool isMobile) {
    return Center(
      child: ElevatedButton.icon(
        onPressed: _clearResults,
        icon: const Icon(Icons.clear, size: 18),
        label: Text(
          'Clear Results',
          style: TextStyle(
            fontSize: isMobile ? 14 : 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red[600],
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 20 : 24,
            vertical: isMobile ? 12 : 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
      ),
    );
  }

  String _getStatusText() {
    if (_isLoading) return 'Testing...';
    if (_testResult.isEmpty) return 'Not tested';
    return _testResult;
  }

  String _getLastTestTime() {
    if (_testResult.isEmpty) return 'Never';
    return DateTime.now().toString().substring(11, 19);
  }

  Future<void> _testBasicConnection() async {
    setState(() {
      _isLoading = true;
      _testResult = '';
      _detailedResult = null;
    });

    try {
      final result = await Api.testConnection();
      setState(() {
        _testResult = result ? '✅ Connected' : '❌ Failed to connect';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _testResult = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _testDetailedConnection() async {
    setState(() {
      _isLoading = true;
      _testResult = '';
      _detailedResult = null;
    });

    try {
      final result = await Api.testConnectionDetailed();
      setState(() {
        _detailedResult = result;
        _testResult = result['success'] ? '✅ Connected' : '❌ Failed to connect';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _testResult = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _testBaseUrlConnection() async {
    setState(() {
      _isLoading = true;
      _testResult = '';
      _detailedResult = null;
    });

    try {
      final result = await Api.testBaseUrlConnection();
      setState(() {
        _testResult = result
            ? '✅ Base URL accessible'
            : '❌ Base URL not accessible';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _testResult = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _testWithTimeout() async {
    setState(() {
      _isLoading = true;
      _testResult = '';
      _detailedResult = null;
    });

    try {
      final result = await Api.testConnectionWithTimeout(
        const Duration(seconds: 5),
      );
      setState(() {
        _testResult = result
            ? '✅ Connected (within 5s)'
            : '❌ Timeout or failed';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _testResult = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  void _clearResults() {
    setState(() {
      _testResult = '';
      _detailedResult = null;
    });
  }
}
