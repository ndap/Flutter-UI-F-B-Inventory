import 'package:flutter/material.dart';
import 'status_chip.dart';
import '../../../../services/masterDataService/dropdown_store_position_area.dart';
import '../../../../services/user/user_service.dart';
import '../../../../config/theme_config.dart';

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

    if (widget.user['status'] == 'inactive') {
      _selectedPositionId = widget.user['position_id'] ?? _selectedPositionId;
      _selectedStoreLocationId =
          widget.user['store_location_id'] ?? _selectedStoreLocationId;
      _selectedAreaId = widget.user['area_id'] ?? _selectedAreaId;
    }

    _updateFilteredStoreLocations();
  }

  Future<void> _loadDropdownData() async {
    setState(() {
      _isLoadingDropdowns = true;
    });

    try {
      final positionsResult = await DropdownService.getPositions();
      if (positionsResult['success']) {
        _positions = List<Map<String, dynamic>>.from(positionsResult['data']);
      }

      final storeLocationsResult = await DropdownService.getStoreLocations();
      if (storeLocationsResult['success']) {
        _storeLocations = List<Map<String, dynamic>>.from(
          storeLocationsResult['data'],
        );
      }

      final areasResult = await DropdownService.getAreas();
      if (areasResult['success']) {
        _areas = List<Map<String, dynamic>>.from(areasResult['data']);
      }

      _updateFilteredStoreLocations();
    } catch (e) {
      print('Error loading dropdown data: $e');
    } finally {
      setState(() {
        _isLoadingDropdowns = false;
      });
    }
  }

  void _updateFilteredStoreLocations() {
    if (widget.user['status'] == 'inactive') {
      _filteredStoreLocations = _storeLocations;
      setState(() {});
      return;
    }

    if (_selectedAreaId != null && _selectedAreaId!.isNotEmpty) {
      _filteredStoreLocations = _storeLocations.where((store) {
        final storeAreaId =
            store['area_id']?.toString() ??
            store['area']?['area_id']?.toString() ??
            store['areaId']?.toString();
        final selectedAreaId = _selectedAreaId.toString();
        return storeAreaId == selectedAreaId;
      }).toList();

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
      _filteredStoreLocations = _storeLocations;
      _selectedStoreLocationId = null;
    }

    setState(() {});
  }

  void _onAreaChanged(String? areaId) {
    setState(() {
      _selectedAreaId = areaId;
      if (widget.user['status'] != 'inactive') {
        _selectedStoreLocationId = null;
      }
    });
    _updateFilteredStoreLocations();
  }

  bool _validateForm() {
    if (_isUserActive()) {
      setState(() {
        _validationError = null;
      });
      return true;
    }

    if (widget.user['status'] == 'inactive') {
      setState(() {
        _validationError = null;
      });
      return true;
    }

    final hasPosition =
        _selectedPositionId != null && _selectedPositionId!.isNotEmpty;
    final hasStoreLocation =
        _selectedStoreLocationId != null &&
        _selectedStoreLocationId!.isNotEmpty;
    final hasArea = _selectedAreaId != null && _selectedAreaId!.isNotEmpty;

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

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Data user berhasil diupdate'),
              backgroundColor: AppTheme.primaryColor,
            ),
          );
        }
      }

      if (widget.onApprove != null) {
        widget.onApprove!();
      }

      if (widget.onDataUpdated != null) {
        final updatedUserData = Map<String, dynamic>.from(widget.user);
        updatedUserData['position_id'] = _selectedPositionId;
        updatedUserData['store_location_id'] = _selectedStoreLocationId;
        updatedUserData['area_id'] = _selectedAreaId;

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

        updatedUserData['id'] = widget.user['id'];
        updatedUserData['employee_id'] =
            widget.user['employee_id'] ?? widget.user['id'];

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

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Data user berhasil diupdate'),
              backgroundColor: AppTheme.primaryColor,
            ),
          );
        }
      }

      if (widget.onReactivate != null) {
        widget.onReactivate!();
      }

      if (widget.onDataUpdated != null) {
        final updatedUserData = Map<String, dynamic>.from(widget.user);
        updatedUserData['position_id'] = _selectedPositionId;
        updatedUserData['store_location_id'] = _selectedStoreLocationId;
        updatedUserData['area_id'] = _selectedAreaId;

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

        updatedUserData['id'] = widget.user['id'];
        updatedUserData['employee_id'] =
            widget.user['employee_id'] ?? widget.user['id'];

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
            Container(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      backgroundColor: AppTheme.primaryColor,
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

                    if (_isUserActive()) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppTheme.primaryColor.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              color: AppTheme.primaryColor,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'User sudah aktif dan tidak memerlukan approval',
                                style: TextStyle(
                                  color: AppTheme.primaryColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    if (widget.user['status'] == 'inactive' &&
                        !_isUserActive()) ...[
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
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: Colors.grey.shade100,
          ),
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
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: Colors.grey.shade100,
          ),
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
    final bool isUserActive = _isUserActive();
    final bool isUserInactive = widget.user['status'] == 'inactive';

    final bool isNullValue =
        currentValue == 'Unknown Position' ||
        currentValue == 'Unknown Store Location' ||
        currentValue == 'N/A';

    final bool isOutletDisabled =
        !isUserActive &&
        !isUserInactive &&
        label == 'Outlet' &&
        (_selectedAreaId == null || _selectedAreaId!.isEmpty);

    final bool shouldShowDropdown =
        (!isUserActive && isNullValue) || isUserInactive;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 20,
              color: isOutletDisabled
                  ? Colors.grey.shade400
                  : AppTheme.primaryColor,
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
                            AppTheme.primaryColor,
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
          color: isDisabled ? Colors.grey.shade400 : AppTheme.primaryColor,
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
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: AppTheme.primaryColor),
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

  Widget _buildActionButtons() {
    final bool isUserActive = _isUserActive();
    final bool isPending = widget.user['status'] == 'pending';
    final bool isInactive = widget.user['status'] == 'inactive';

    if (isPending) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _isSubmitting ? null : widget.onReject,
              icon: const Icon(Icons.close, size: 18),
              label: const Text('Reject'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
                side: const BorderSide(
                  color: AppTheme.primaryColor,
                  width: 1.5,
                ),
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
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
                shadowColor: AppTheme.primaryColor.withOpacity(0.3),
              ),
            ),
          ),
        ],
      );
    }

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
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
                shadowColor: AppTheme.primaryColor.withOpacity(0.3),
              ),
            ),
          ),
        ],
      );
    }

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

    return const SizedBox.shrink();
  }

  String _getAreaName() {
    if (widget.user['area'] != null && widget.user['area'] is Map) {
      final areaData = widget.user['area'] as Map<String, dynamic>;
      if (areaData['area_name'] != null) {
        return areaData['area_name'];
      }
    }

    final outlet = widget.user['outlet'];
    if (outlet != null &&
        outlet != 'Unknown Store Location' &&
        outlet != 'N/A') {
      return outlet;
    }

    return 'N/A';
  }
}
