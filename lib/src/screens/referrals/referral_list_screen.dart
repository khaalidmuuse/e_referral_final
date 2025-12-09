import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ionicons/ionicons.dart';
import 'package:intl/intl.dart';
import '../../models/referral_model.dart';
import '../../providers/referral_provider.dart';
import '../../config/app_theme.dart';
import 'advanced_referral_screen.dart';
import 'referral_detail_screen.dart';

class ReferralListScreen extends ConsumerStatefulWidget {
  final String userRole; // 🧑‍⚕️ Role (Admin, Doctor, Nurse, etc.)
  const ReferralListScreen({super.key, this.userRole = 'Doctor'});

  @override
  ConsumerState<ReferralListScreen> createState() => _ReferralListScreenState();
}

class _ReferralListScreenState extends ConsumerState<ReferralListScreen>
    with SingleTickerProviderStateMixin {
  String _selectedFilter = 'all';
  String _searchQuery = '';
  String _sortBy = 'newest';
  String _selectedPriority = 'all';
  String _selectedFromFacility = 'all';
  String _selectedToFacility = 'all';
  DateTimeRange? _selectedDateRange;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Referral> _applyFiltersAndSort(List<Referral> referrals) {
    // Apply search + filter
    var filtered = referrals.where((referral) {
      if (_selectedFilter != 'all' &&
          referral.status.toLowerCase() != _selectedFilter) {
        return false;
      }
      if (_selectedPriority != 'all' &&
          referral.priority.toLowerCase() != _selectedPriority) {
        final priority = referral.priority.toLowerCase();
        if (_selectedPriority == 'urgent') {
          if (!(priority == 'urgent' || referral.isUrgent)) return false;
        } else {
          if (priority != _selectedPriority) return false;
        }
      }
      if (_selectedFromFacility != 'all' &&
          referral.fromFacilityName.toLowerCase() !=
              _selectedFromFacility.toLowerCase()) {
        return false;
      }
      if (_selectedToFacility != 'all' &&
          referral.toFacilityName.toLowerCase() !=
              _selectedToFacility.toLowerCase()) {
        return false;
      }
      if (_selectedDateRange != null &&
          !_isWithinRange(referral.createdAt, _selectedDateRange!)) {
        return false;
      }
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return referral.patientName.toLowerCase().contains(q) ||
          referral.toFacilityName.toLowerCase().contains(q) ||
          (referral.reason?.toLowerCase().contains(q) ?? false);
    }).toList();

    // Apply sorting
    switch (_sortBy) {
      case 'priority':
        filtered.sort(
          (a, b) =>
              _priorityRank(b.priority, b.isUrgent) -
              _priorityRank(a.priority, a.isUrgent),
        );
        break;
      case 'oldest':
        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case 'patient':
        filtered.sort(
          (a, b) => a.patientName.toLowerCase().compareTo(
            b.patientName.toLowerCase(),
          ),
        );
        break;
      default: // newest
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final referrals = ref.watch(referralListProvider);
    final filteredReferrals = _applyFiltersAndSort(referrals);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FF),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildFilterChips(),
          Expanded(child: _buildReferralList(filteredReferrals)),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  // ============================= SEARCH =============================
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by patient, facility, or reason...',
                    prefixIcon: const Icon(Ionicons.search_outline),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Ionicons.close_outline),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
              ),
              const SizedBox(width: 12),
              _buildSortButton(),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _openAdvancedFilters,
                  icon: const Icon(Ionicons.filter_outline, size: 18),
                  label: const Text('Advanced Filters'),
                ),
              ),
              const SizedBox(width: 12),
              if (_hasActiveAdvancedFilters())
                OutlinedButton(
                  onPressed: _clearAdvancedFilters,
                  child: const Text('Reset'),
                ),
            ],
          ),
          if (_hasActiveAdvancedFilters()) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _buildActiveFilterChips(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSortButton() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        tooltip: 'Sort referrals',
        icon: const Icon(Ionicons.options_outline, color: AppTheme.primaryColor),
        onPressed: _showSortDialog,
      ),
    );
  }

  // ============================= FILTERS =============================
  Widget _buildFilterChips() {
    final filters = [
      {'label': 'All', 'value': 'all'},
      {'label': 'Pending', 'value': 'pending'},
      {'label': 'Approved', 'value': 'approved'},
      {'label': 'Declined', 'value': 'rejected'},
      {'label': 'Completed', 'value': 'completed'},
      {'label': 'Transferred', 'value': 'transferred'},
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((f) {
            final isSelected = _selectedFilter == f['value'];
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(f['label']!),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() => _selectedFilter = f['value']!);
                },
                selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                checkmarkColor: AppTheme.primaryColor,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: isSelected
                      ? AppTheme.primaryColor
                      : Colors.grey.shade300,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ============================= REFERRAL LIST =============================
  Widget _buildReferralList(List<Referral> referrals) {
    if (referrals.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: referrals.length,
      itemBuilder: (context, i) => _buildReferralCard(referrals[i]),
    );
  }

  Widget _buildReferralCard(Referral referral) {
    final color = _getStatusColor(referral.status);
    final formattedDate = DateFormat(
      'dd MMM yyyy • hh:mm a',
    ).format(referral.createdAt);
    final hasAttachments = referral.attachments.isNotEmpty;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _navigateToDetail(referral),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusIcon(referral.status),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          referral.patientName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Referral ID: ${referral.id}',
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildPriorityChip(referral),
                      const SizedBox(height: 8),
                      _buildStatusChip(referral.status),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Ionicons.swap_horizontal, color: color, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(color: Colors.black87),
                        children: [
                          TextSpan(
                            text: referral.fromFacilityName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const TextSpan(text: '  →  '),
                          TextSpan(
                            text: referral.toFacilityName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (referral.reason != null && referral.reason!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  referral.reason!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black87),
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _buildInfoPill(
                    Ionicons.business_outline,
                    referral.referralType.toUpperCase(),
                  ),
                  _buildInfoPill(Ionicons.person_outline, referral.referredBy),
                  if (referral.notes != null && referral.notes!.isNotEmpty)
                    _buildInfoPill(Ionicons.clipboard_outline, 'Notes'),
                  if (referral.department != null &&
                      referral.department!.isNotEmpty)
                    _buildInfoPill(
                      Ionicons.business_outline,
                      'Dept: ${referral.department}',
                    ),
                  if (hasAttachments)
                    _buildInfoPill(
                      Ionicons.attach_outline,
                      '${referral.attachments.length} attachment${referral.attachments.length == 1 ? '' : 's'}',
                    ),
                  if (referral.isUrgent)
                    _buildInfoPill(Ionicons.warning_outline, 'Urgent'),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Ionicons.time_outline,
                    color: Colors.grey.shade600,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    formattedDate,
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => _navigateToDetail(referral),
                    icon: const Icon(Ionicons.arrow_forward_outline, size: 16),
                    label: const Text('View details'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================= HELPERS =============================
  Widget _buildStatusIcon(String status) {
    // Use only blue variations for all status icons
    final color = _getStatusColor(status);
    switch (status.toLowerCase()) {
      case 'approved':
        return Icon(Ionicons.checkmark_circle, color: color);
      case 'rejected':
        return Icon(Ionicons.close_circle, color: color);
      case 'pending':
        return Icon(Ionicons.time_outline, color: color);
      case 'completed':
        return Icon(Ionicons.checkmark_done, color: color);
      default:
        return Icon(Ionicons.help_circle_outline, color: color);
    }
  }

  Widget _buildStatusChip(String status) {
    final color = _getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    // Use only blue variations for all statuses
    switch (status.toLowerCase()) {
      case 'approved':
        return AppTheme.primaryColor;
      case 'rejected':
        return AppTheme.primaryColor.withOpacity(0.6);
      case 'pending':
        return AppTheme.primaryColor.withOpacity(0.8);
      case 'completed':
        return AppTheme.primaryColor;
      default:
        return AppTheme.primaryColor.withOpacity(0.5);
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Ionicons.document_text_outline,
            size: 70,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          const Text(
            'No referrals found',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            'You can create a new referral below.',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // ============================= ACTIONS =============================
  Widget _buildFloatingActionButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: FloatingActionButton.extended(
        onPressed: _navigateToCreate,
        backgroundColor: Colors.transparent,
        elevation: 0,
        icon: const Icon(Ionicons.add, color: Colors.white),
        label: Text(
          'New Referral',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  void _navigateToCreate() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AdvancedReferralScreen()),
    );
  }

  void _navigateToDetail(Referral referral) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReferralDetailScreen(referral: referral),
      ),
    );
  }

  void _showSortDialog() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Sort Referrals',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            _buildSortOption('Newest first', 'newest'),
            _buildSortOption('Oldest first', 'oldest'),
            _buildSortOption('Highest priority first', 'priority'),
            _buildSortOption('Patient name A-Z', 'patient'),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOption(String label, String value) {
    final selected = _sortBy == value;
    return ListTile(
      leading: Icon(
        selected ? Ionicons.radio_button_on : Ionicons.radio_button_off,
        color: selected ? Colors.indigo : Colors.grey,
      ),
      title: Text(label),
      onTap: () {
        setState(() => _sortBy = value);
        Navigator.pop(context);
      },
    );
  }

  // ============================= ROLE HELPERS =============================
  bool _canCreate(String role) =>
      ['Doctor', 'Admin', 'Coordinator'].contains(role);

  int _priorityRank(String priority, bool isUrgent) {
    if (isUrgent) return 4;
    switch (priority.toLowerCase()) {
      case 'urgent':
        return 4;
      case 'high':
        return 3;
      case 'medium':
        return 2;
      case 'low':
        return 1;
      default:
        return 0;
    }
  }

  bool _isWithinRange(DateTime date, DateTimeRange range) {
    final start = DateTime(
      range.start.year,
      range.start.month,
      range.start.day,
    );
    final end = DateTime(
      range.end.year,
      range.end.month,
      range.end.day,
      23,
      59,
      59,
    );
    return (date.isAfter(start) || date.isAtSameMomentAs(start)) &&
        (date.isBefore(end) || date.isAtSameMomentAs(end));
  }

  bool _hasActiveAdvancedFilters() {
    return _selectedPriority != 'all' ||
        _selectedFromFacility != 'all' ||
        _selectedToFacility != 'all' ||
        _selectedDateRange != null;
  }

  void _clearAdvancedFilters() {
    setState(() {
      _selectedPriority = 'all';
      _selectedFromFacility = 'all';
      _selectedToFacility = 'all';
      _selectedDateRange = null;
    });
  }

  List<Widget> _buildActiveFilterChips() {
    final chips = <Widget>[];
    if (_selectedPriority != 'all') {
      chips.add(
        InputChip(
          avatar: const Icon(Ionicons.flash_outline, size: 18),
          label: Text('Priority: ${_capitalize(_selectedPriority)}'),
          onDeleted: () => setState(() => _selectedPriority = 'all'),
        ),
      );
    }
    if (_selectedFromFacility != 'all') {
      chips.add(
        InputChip(
          avatar: const Icon(Ionicons.arrow_forward_outline, size: 18),
          label: Text('From: $_selectedFromFacility'),
          onDeleted: () => setState(() => _selectedFromFacility = 'all'),
        ),
      );
    }
    if (_selectedToFacility != 'all') {
      chips.add(
        InputChip(
          avatar: const Icon(Ionicons.arrow_forward_outline, size: 18),
          label: Text('To: $_selectedToFacility'),
          onDeleted: () => setState(() => _selectedToFacility = 'all'),
        ),
      );
    }
    if (_selectedDateRange != null) {
      chips.add(
        InputChip(
          avatar: const Icon(Ionicons.calendar_outline, size: 18),
          label: Text('Date: ${_formatRange(_selectedDateRange!)}'),
          onDeleted: () => setState(() => _selectedDateRange = null),
        ),
      );
    }
    return chips;
  }

  void _openAdvancedFilters() {
    final referrals = ref.read(referralListProvider);
    final fromFacilities = <String>{};
    final toFacilities = <String>{};
    for (final r in referrals) {
      if (r.fromFacilityName.trim().isNotEmpty) {
        fromFacilities.add(r.fromFacilityName.trim());
      }
      if (r.toFacilityName.trim().isNotEmpty) {
        toFacilities.add(r.toFacilityName.trim());
      }
    }
    final fromList = ['all', ...fromFacilities.toList()..sort()];
    final toList = ['all', ...toFacilities.toList()..sort()];

    String tempPriority = _selectedPriority;
    String tempFromFacility = _selectedFromFacility;
    String tempToFacility = _selectedToFacility;
    DateTimeRange? tempRange = _selectedDateRange;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Advanced filters',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Ionicons.close_outline),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Priority',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: tempPriority,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text('All priorities'),
                        ),
                        DropdownMenuItem(value: 'low', child: Text('Low')),
                        DropdownMenuItem(
                          value: 'medium',
                          child: Text('Medium'),
                        ),
                        DropdownMenuItem(value: 'high', child: Text('High')),
                        DropdownMenuItem(
                          value: 'urgent',
                          child: Text('Urgent'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setModalState(() => tempPriority = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'From facility',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: tempFromFacility,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: fromList
                          .map(
                            (facility) => DropdownMenuItem(
                              value: facility,
                              child: Text(
                                facility == 'all'
                                    ? 'All sending facilities'
                                    : facility,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setModalState(() => tempFromFacility = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'To facility',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: tempToFacility,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: toList
                          .map(
                            (facility) => DropdownMenuItem(
                              value: facility,
                              child: Text(
                                facility == 'all'
                                    ? 'All receiving facilities'
                                    : facility,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setModalState(() => tempToFacility = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Date range',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Ionicons.calendar_outline,
                        color: AppTheme.primaryColor,
                      ),
                      title: Text(
                        tempRange == null
                            ? 'Any date'
                            : _formatRange(tempRange!),
                      ),
                      trailing: tempRange != null
                          ? TextButton(
                              onPressed: () =>
                                  setModalState(() => tempRange = null),
                              child: const Text('Clear'),
                            )
                          : null,
                      onTap: () async {
                        final now = DateTime.now();
                        final picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(now.year - 1),
                          lastDate: DateTime(now.year + 2),
                          initialDateRange: tempRange,
                        );
                        if (picked != null) {
                          setModalState(() => tempRange = picked);
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setModalState(() {
                                tempPriority = 'all';
                                tempFromFacility = 'all';
                                tempToFacility = 'all';
                                tempRange = null;
                              });
                            },
                            child: const Text('Reset'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _selectedPriority = tempPriority;
                                _selectedFromFacility = tempFromFacility;
                                _selectedToFacility = tempToFacility;
                                _selectedDateRange = tempRange;
                              });
                              Navigator.of(context).pop();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Apply filters'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPriorityChip(Referral referral) {
    final color = _getPriorityColor(referral.priority);
    final label = referral.isUrgent
        ? 'URGENT'
        : referral.priority.toUpperCase();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildInfoPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.grey.shade100,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey.shade700),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade800, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    // Use only blue variations for all priorities
    switch (priority.toLowerCase()) {
      case 'high':
        return AppTheme.primaryColor;
      case 'urgent':
        return AppTheme.primaryColor;
      case 'medium':
        return AppTheme.primaryColor.withOpacity(0.8);
      case 'low':
        return AppTheme.primaryColor.withOpacity(0.6);
      default:
        return AppTheme.primaryColor.withOpacity(0.5);
    }
  }

  String _capitalize(String value) =>
      value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);

  String _formatRange(DateTimeRange range) {
    final formatter = DateFormat('dd MMM');
    final sameMonth =
        range.start.month == range.end.month &&
        range.start.year == range.end.year;
    if (sameMonth) {
      return '${range.start.day}-${range.end.day} ${DateFormat('MMM yyyy').format(range.start)}';
    }
    return '${formatter.format(range.start)} - ${formatter.format(range.end)}';
  }
}
