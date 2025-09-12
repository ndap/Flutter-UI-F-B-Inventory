import 'package:flutter/material.dart';
import 'status_chip.dart';
import '../../../../services/dropdown_service.dart';
import '../../../../services/user_service.dart';

class UserDetailDialog extends StatefulWidget {
  final Map<String, dynamic> user;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onInactive;
  final VoidCallback? onReactivate;
  final Function(Map<String, dynamic>)? onDataUpdated;

  const UserDetailDialog({
    super.key,
    required this.user,
    this.onApprove,
    this.onReject,
    this.onInactive,
    this.onReactivate,
    this.onDataUpdated,
  });

  @override
  State<UserDetailDialog> createState() => _UserDetailDialogState();
}

class _UserDetailDialogState extends State<UserDetailDialog> {
  String? _selectedPositionId;
  String? _selectedStoreLocationId;
  String? _selectedAreaId;

  List<Map<String, dynamic>> _positions = [];
  List<Map<String, dynamic>> _storeLocations = [];
  List<Map<String, dynamic>> _areas = [];

  // Filtered store locations based on selected area
  List<Map<String, dynamic>> _filteredStoreLocations = [];

  bool _isLoadingDropdowns = false;
  bool _isSubmitting = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _initializeFormData();
    _loadDropdownData();
  }

  void _initializeFormData() {
    // Initialize form data from user data
    if (widget.user['position'] != null &&
        widget.user['position'] != 'Unknown Position') {
      _selectedPositionId = widget.user['position_id'];
    }
    if (widget.user['outlet'] != null &&
        widget.user['outlet'] != 'Unknown Store Location') {
      _selectedStoreLocationId = widget.user['store_location_id'];
    }
    if (widget.user['area'] != null && widget.user['area'] != 'N/A') {
      _selectedAreaId = widget.user['area_id'];
    }

    // For inactive users, always initialize with current values if available
    if (widget.user['status'] == 'inactive') {
      _selectedPositionId = widget.user['position_id'] ?? _selectedPositionId;
      _selectedStoreLocationId = widget.user['store_location_id'] ?? _selectedStoreLocationId;
      _selectedAreaId = widget.user['area_id'] ?? _selectedAreaId;
    }

    // Initialize filtered store locations
    _updateFilteredStoreLocations();
  }

  Future<void> _loadDropdownData() async {
    setState(() {
      _isLoadingDropdowns = true;
    });

    try {
      // Load positions
      final positionsResult = await DropdownService.getPositions();
      if (positionsResult['success']) {
        _positions = List<Map<String, dynamic>>.from(positionsResult['data']);
      }

      // Load store locations
      final storeLocationsResult = await DropdownService.getStoreLocations();
      if (storeLocationsResult['success']) {
        _storeLocations = List<Map<String, dynamic>>.from(
          storeLocationsResult['data'],
        );
      }

      // Load areas
      final areasResult = await DropdownService.getAreas();
      if (areasResult['success']) {
        _areas = List<Map<String, dynamic>>.from(areasResult['data']);
      }

      // Update filtered store locations after loading data
      _updateFilteredStoreLocations();
    } catch (e) {
      // Handle error silently
    } finally {
      setState(() {
        _isLoadingDropdowns = false;
      });
    }
  }

  /// Update filtered store locations based on selected area
  void _updateFilteredStoreLocations() {
    // For inactive users, show all store locations without filtering
    if (widget.user['status'] == 'inactive') {
      _filteredStoreLocations = _storeLocations;
      setState(() {});
      return;
    }

    if (_selectedAreaId != null && _selectedAreaId!.isNotEmpty) {
      // Filter store locations by selected area
      _filteredStoreLocations = _storeLocations.where((store) {
        // Try different possible field names for area_id
        final storeAreaId =
            store['area_id']?.toString() ??
            store['area']?['area_id']?.toString() ??
            store['areaId']?.toString();
        final selectedAreaId = _selectedAreaId.toString();
        return storeAreaId == selectedAreaId;
      }).toList();

      // Clear outlet selection if it's not in the filtered list
      if (_selectedStoreLocationId != null) {
        final isValidOutlet = _filteredStoreLocations.any(
          (store) =>
              store['store_location_id']?.toString() ==
              _selectedStoreLocationId,
        );
        if (!isValidOutlet) {
          _selectedStoreLocationId = null;
        }
      }
    } else {
      // If no area selected, show all store locations but disable selection
      _filteredStoreLocations = _storeLocations;
      _selectedStoreLocationId = null;
    }

    setState(() {});
  }

  /// Handle area selection change
  void _onAreaChanged(String? areaId) {
    setState(() {
      _selectedAreaId = areaId;
      // Only clear outlet when area changes for pending users, not for inactive users
      if (widget.user['status'] != 'inactive') {
        _selectedStoreLocationId = null; // Clear outlet when area changes
      }
    });
    _updateFilteredStoreLocations();
  }

  bool _validateForm() {
    // If user is already active, no validation needed
    if (_isUserActive()) {
      setState(() {
        _validationError = null;
      });
      return true;
    }

    // If user is inactive, no validation needed (they already have valid data)
    if (widget.user['status'] == 'inactive') {
      setState(() {
        _validationError = null;
      });
      return true;
    }

    // Check if any required fields are missing (only for pending users)
    final hasPosition =
        _selectedPositionId != null && _selectedPositionId!.isNotEmpty;
    final hasStoreLocation =
        _selectedStoreLocationId != null &&
        _selectedStoreLocationId!.isNotEmpty;
    final hasArea = _selectedAreaId != null && _selectedAreaId!.isNotEmpty;

    // Check if any fields that were previously null are still null
    final needsPosition =
        widget.user['position'] == 'Unknown Position' && !hasPosition;
    final needsStoreLocation =
        widget.user['outlet'] == 'Unknown Store Location' && !hasStoreLocation;
    final needsArea = _getAreaName() == 'N/A' && !hasArea;

    if (needsPosition || needsArea) {
      setState(() {
        _validationError = 'Semua field harus diisi sebelum approve user';
      });
      return false;
    }

    setState(() {
      _validationError = null;
    });
    return true;
  }

  Future<void> _handleApprove() async {
    if (!_validateForm()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Update user data if any fields were changed
      final hasChanges = _hasFormChanges();

      if (hasChanges) {
        final updateResult = await _updateUserData();
        if (!updateResult['success']) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Gagal update data user: ${updateResult['message']}',
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        // Show success message for update
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Data user berhasil diupdate'),
              backgroundColor: const Color(0xFFE91E63),
            ),
          );
        }
      }

      // Call the original onApprove callback
      if (widget.onApprove != null) {
        widget.onApprove!();
      }

      // Notify parent about data update
      if (widget.onDataUpdated != null) {
        final updatedUserData = Map<String, dynamic>.from(widget.user);
        updatedUserData['position_id'] = _selectedPositionId;
        updatedUserData['store_location_id'] = _selectedStoreLocationId;
        updatedUserData['area_id'] = _selectedAreaId;

        // Update display values
        if (_selectedPositionId != null) {
          final position = _positions.firstWhere(
            (p) => p['position_id'] == _selectedPositionId,
            orElse: () => {'position_name': 'Unknown Position'},
          );
          updatedUserData['position'] = position['position_name'];
        }

        if (_selectedStoreLocationId != null) {
          final storeLocation = _storeLocations.firstWhere(
            (s) => s['store_location_id'] == _selectedStoreLocationId,
            orElse: () => {'store_name': 'Unknown Store Location'},
          );
          updatedUserData['outlet'] = storeLocation['store_name'];
        }

        if (_selectedAreaId != null) {
          final area = _areas.firstWhere(
            (a) => a['area_id'] == _selectedAreaId,
            orElse: () => {'area_name': 'N/A'},
          );
          updatedUserData['area'] = area;
        }

        // Ensure the ID is correct for finding the user
        updatedUserData['id'] = widget.user['id'];
        updatedUserData['employee_id'] = widget.user['employee_id'] ?? widget.user['id'];

        widget.onDataUpdated!(updatedUserData);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _handleReactivate() async {
    if (!_validateForm()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Update user data if any fields were changed
      final hasChanges = _hasFormChanges();

      if (hasChanges) {
        final updateResult = await _updateUserData();
        if (!updateResult['success']) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Gagal update data user: ${updateResult['message']}',
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        // Show success message for update
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Data user berhasil diupdate'),
              backgroundColor: const Color(0xFFE91E63),
            ),
          );
        }
      }

      // Call the original onReactivate callback
      if (widget.onReactivate != null) {
        widget.onReactivate!();
      }

      // Notify parent about data update
      if (widget.onDataUpdated != null) {
        final updatedUserData = Map<String, dynamic>.from(widget.user);
        updatedUserData['position_id'] = _selectedPositionId;
        updatedUserData['store_location_id'] = _selectedStoreLocationId;
        updatedUserData['area_id'] = _selectedAreaId;

        // Update display values
        if (_selectedPositionId != null) {
          final position = _positions.firstWhere(
            (p) => p['position_id'] == _selectedPositionId,
            orElse: () => {'position_name': 'Unknown Position'},
          );
          updatedUserData['position'] = position['position_name'];
        }

        if (_selectedStoreLocationId != null) {
          final storeLocation = _storeLocations.firstWhere(
            (s) => s['store_location_id'] == _selectedStoreLocationId,
            orElse: () => {'store_name': 'Unknown Store Location'},
          );
          updatedUserData['outlet'] = storeLocation['store_name'];
        }

        if (_selectedAreaId != null) {
          final area = _areas.firstWhere(
            (a) => a['area_id'] == _selectedAreaId,
            orElse: () => {'area_name': 'N/A'},
          );
          updatedUserData['area'] = area;
        }

        // Ensure the ID is correct for finding the user
        updatedUserData['id'] = widget.user['id'];
        updatedUserData['employee_id'] = widget.user['employee_id'] ?? widget.user['id'];

        widget.onDataUpdated!(updatedUserData);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  bool _hasFormChanges() {
    return _selectedPositionId != widget.user['position_id'] ||
        _selectedStoreLocationId != widget.user['store_location_id'] ||
        _selectedAreaId != widget.user['area_id'];
  }

  Future<Map<String, dynamic>> _updateUserData() async {
    try {
      // Use UserService to update user data
      final result = await UserService.updateUserData(
        widget.user['id'],
        positionId: _selectedPositionId,
        storeLocationId: _selectedStoreLocationId,
        areaId: _selectedAreaId,
      );

      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error updating user data: ${e.toString()}',
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 8,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 750),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with title and close button
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'User Details',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.grey.shade100,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // User Avatar and Basic Info
            Container(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                children: [
                  // Avatar with enhanced styling
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE91E63).withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      backgroundColor: const Color(0xFFE91E63),
                      radius: 36,
                      child: Text(
                        widget.user['avatar'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 28,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // User name and email
                  Text(
                    widget.user['name'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.user['email'],
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF6B7280),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  StatusChip(status: widget.user['status']),
                ],
              ),
            ),
            // Divider
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.grey.shade300,
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            // User Details
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Contact Information',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildDetailCard([
                      _buildDetailItem(
                        'Phone',
                        widget.user['phone'],
                        Icons.phone,
                      ),
                      _buildDetailItem(
                        'Email',
                        widget.user['email'],
                        Icons.email,
                      ),
                    ]),
                    const SizedBox(height: 20),
                    const Text(
                      'Work Information',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildWorkInformationCard(),
                    const SizedBox(height: 20),
                    const Text(
                      'Registration',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildDetailCard([
                      _buildDetailItem(
                        'Registered Date',
                        widget.user['registeredDate'],
                        Icons.calendar_today,
                      ),
                    ]),
                    // Validation Error Display - Only show if user is not active
                    if (_validationError != null && !_isUserActive()) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.red.shade600,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _validationError!,
                                style: TextStyle(
                                  color: Colors.red.shade700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Info message when user is already active
                    if (_isUserActive()) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE91E63).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFE91E63).withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              color: Color(0xFFE91E63),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'User sudah aktif dan tidak memerlukan approval',
                                style: TextStyle(
                                  color: Color(0xFFE91E63),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Info message when user is inactive (can edit work information)
                    if (widget.user['status'] == 'inactive' && !_isUserActive()) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.blue.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.edit_outlined,
                              color: Colors.blue,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'User tidak aktif. Anda dapat mengubah informasi kerja (posisi, area, outlet) sebelum mengaktifkan kembali.',
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Action Buttons
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: _buildActionButtons(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkInformationCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Position
          _buildWorkInfoItem(
            'Position',
            widget.user['position'],
            Icons.work,
            _selectedPositionId,
            _positions,
            (value) => setState(() => _selectedPositionId = value),
            'position_id',
            'position_name',
          ),
          // Divider
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: Colors.grey.shade100,
          ),
          // Area
          _buildWorkInfoItem(
            'Area',
            _getAreaName(),
            Icons.location_on,
            _selectedAreaId,
            _areas,
            (value) => _onAreaChanged(value),
            'area_id',
            'area_name',
          ),
          // Divider
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: Colors.grey.shade100,
          ),
          // Outlet
          _buildWorkInfoItem(
            'Outlet',
            widget.user['outlet'],
            Icons.store,
            _selectedStoreLocationId,
            _filteredStoreLocations,
            (value) => setState(() => _selectedStoreLocationId = value),
            'store_location_id',
            'store_name',
          ),
        ],
      ),
    );
  }

  Widget _buildWorkInfoItem(
    String label,
    String currentValue,
    IconData icon,
    String? selectedId,
    List<Map<String, dynamic>> dropdownItems,
    Function(String?) onChanged,
    String idKey,
    String nameKey,
  ) {
    // Check if user is already active (isActive = 1 or true)
    final bool isUserActive = _isUserActive();
    
    // Check if user is inactive (status = 'inactive')
    final bool isUserInactive = widget.user['status'] == 'inactive';

    final bool isNullValue =
        currentValue == 'Unknown Position' ||
        currentValue == 'Unknown Store Location' ||
        currentValue == 'N/A';

    // Check if outlet should be disabled (when area is not selected) - only for pending users
    final bool isOutletDisabled =
        !isUserActive &&
        !isUserInactive &&
        label == 'Outlet' &&
        (_selectedAreaId == null || _selectedAreaId!.isEmpty);

    // Show dropdown if:
    // 1. User is not active AND has null values (original logic for pending users)
    // 2. User is inactive (regardless of null values) - NEW: Allow editing for inactive users
    final bool shouldShowDropdown = (!isUserActive && isNullValue) || isUserInactive;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFE91E63).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 20,
              color: isOutletDisabled
                  ? Colors.grey.shade400
                  : const Color(0xFFE91E63),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isOutletDisabled
                            ? Colors.grey.shade400
                            : const Color(0xFF6B7280),
                      ),
                    ),
                    if (isOutletDisabled) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Pilih area dulu',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.orange.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                if (shouldShowDropdown && !_isLoadingDropdowns)
                  _buildDropdown(
                    selectedId,
                    dropdownItems,
                    onChanged,
                    idKey,
                    nameKey,
                    label,
                    isDisabled: isOutletDisabled,
                  )
                else if (_isLoadingDropdowns)
                  const SizedBox(
                    height: 20,
                    child: Center(
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFFE91E63),
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  Text(
                    currentValue,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isOutletDisabled
                          ? Colors.grey.shade400
                          : const Color(0xFF111827),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    String? selectedId,
    List<Map<String, dynamic>> items,
    Function(String?) onChanged,
    String idKey,
    String nameKey,
    String label, {
    bool isDisabled = false,
  }) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: isDisabled ? Colors.grey.shade100 : Colors.white,
      ),
      child: DropdownButtonFormField<String>(
        value: selectedId,
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          border: InputBorder.none,
        ),
        hint: Text(
          isDisabled ? 'Pilih area dulu' : 'Select $label',
          style: TextStyle(
            fontSize: 14,
            color: isDisabled ? Colors.grey.shade500 : Colors.grey.shade600,
          ),
        ),
        items: items.map((item) {
          return DropdownMenuItem<String>(
            value: item[idKey]?.toString(),
            child: Text(
              item[nameKey]?.toString() ?? 'Unknown',
              style: TextStyle(
                fontSize: 14,
                color: isDisabled
                    ? Colors.grey.shade400
                    : const Color(0xFF111827),
              ),
            ),
          );
        }).toList(),
        onChanged: isDisabled ? null : onChanged,
        dropdownColor: Colors.white,
        icon: Icon(
          Icons.arrow_drop_down,
          color: isDisabled ? Colors.grey.shade400 : const Color(0xFFE91E63),
        ),
        style: TextStyle(
          fontSize: 14,
          color: isDisabled ? Colors.grey.shade400 : const Color(0xFF111827),
        ),
      ),
    );
  }

  Widget _buildDetailCard(List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Column(
            children: [
              item,
              if (index < items.length - 1)
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  color: Colors.grey.shade100,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFE91E63).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: const Color(0xFFE91E63)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111827),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Check if user is already active (isActive = 1 or true)
  bool _isUserActive() {
    final isActive = widget.user['isActive'];
    if (isActive == null) return false;
    if (isActive == true || isActive == 1) return true;
    if (isActive == false || isActive == 0) return false;
    if (isActive is String) {
      return isActive.toLowerCase() == 'true' || isActive == '1';
    }
    return false;
  }

  /// Build action buttons based on user status
  Widget _buildActionButtons() {
    final bool isUserActive = _isUserActive();
    final bool isPending = widget.user['status'] == 'pending';
    final bool isInactive = widget.user['status'] == 'inactive';

    // If user is pending, show approve/reject buttons
    if (isPending) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _isSubmitting ? null : widget.onReject,
              icon: const Icon(Icons.close, size: 18),
              label: const Text('Reject'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFE91E63),
                side: const BorderSide(color: Color(0xFFE91E63), width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _handleApprove,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.check, size: 18),
              label: Text(_isSubmitting ? 'Processing...' : 'Approve'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E63),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
                shadowColor: const Color(0xFFE91E63).withOpacity(0.3),
              ),
            ),
          ),
        ],
      );
    }

    // If user is approved (active), show inactive button
    if (isUserActive && widget.user['status'] == 'approved') {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _isSubmitting ? null : widget.onInactive,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.block, size: 18),
              label: Text(_isSubmitting ? 'Processing...' : 'Set Inactive'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E63),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
                shadowColor: const Color(0xFFE91E63).withOpacity(0.3),
              ),
            ),
          ),
        ],
      );
    }

    // If user is inactive, show reactivate button
    if (isInactive) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _handleReactivate,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.refresh, size: 18),
              label: Text(_isSubmitting ? 'Processing...' : 'Reactivate'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
                shadowColor: Colors.green.withOpacity(0.3),
              ),
            ),
          ),
        ],
      );
    }

    // If user is rejected or other status, show no buttons
    return const SizedBox.shrink();
  }

  String _getAreaName() {
    // Check if user has area data
    if (widget.user['area'] != null && widget.user['area'] is Map) {
      final areaData = widget.user['area'] as Map<String, dynamic>;
      if (areaData['area_name'] != null) {
        return areaData['area_name'];
      }
    }

    // Fallback: check if outlet contains area information
    final outlet = widget.user['outlet'];
    if (outlet != null &&
        outlet != 'Unknown Store Location' &&
        outlet != 'N/A') {
      return outlet;
    }

    return 'N/A';
  }
}
