import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class PatientCard extends StatefulWidget {
  final Map<String, dynamic> patient;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onViewDetails;
  final bool enableAnimations;
  final bool enableSwipeActions;

  const PatientCard({
    super.key,
    required this.patient,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onViewDetails,
    this.enableAnimations = true,
    this.enableSwipeActions = true,
  });

  @override
  State<PatientCard> createState() => _PatientCardState();
}

class _PatientCardState extends State<PatientCard>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _slideController;
  late AnimationController _shimmerController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _shimmerAnimation;
  
  bool _isPressed = false;
  bool _isSwiped = false;
  double _swipeOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));

    _shimmerAnimation = Tween<double>(
      begin: -1.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    ));

    _shimmerController.repeat();
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _slideController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  Color _getGenderColor(String gender) {
    final isFemale = gender.toLowerCase().contains('female');
    return isFemale ? const Color(0xFFEC4899) : const Color(0xFF3B82F6);
  }

  IconData _getGenderIcon(String gender) {
    final isFemale = gender.toLowerCase().contains('female');
    return isFemale ? Ionicons.female : Ionicons.male;
  }

  Widget _buildShimmerEffect() {
    if (!widget.enableAnimations) return const SizedBox.shrink();
    
    return AnimatedBuilder(
      animation: _shimmerAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Colors.transparent,
                Colors.white.withOpacity(0.2),
                Colors.transparent,
              ],
              stops: [
                _shimmerAnimation.value - 0.3,
                _shimmerAnimation.value,
                _shimmerAnimation.value + 0.3,
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGenderBadge(String gender) {
    final genderColor = _getGenderColor(gender);
    final genderIcon = _getGenderIcon(gender);
    final isFemale = gender.toLowerCase().contains('female');
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            genderColor.withOpacity(0.1),
            genderColor.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: genderColor.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: genderColor.withOpacity(0.2),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            genderIcon,
            size: 16,
            color: genderColor,
          ),
          const SizedBox(width: 6),
          Text(
            isFemale ? "Female" : "Male",
            style: TextStyle(
              color: genderColor,
              fontWeight: FontWeight.w700,
              fontSize: 12,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientAvatar(String gender) {
    final genderColor = _getGenderColor(gender);
    
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            genderColor.withOpacity(0.2),
            genderColor.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: genderColor.withOpacity(0.3),
            blurRadius: 12,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Icon(
        Ionicons.person,
        color: genderColor,
        size: 28,
      ),
    );
  }

  Widget _buildSwipeActions() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            const Color(0xFF3B82F6).withOpacity(0.1),
            const Color(0xFF10B981).withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.2),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
              ),
              child: const Center(
                child: Icon(
                  Ionicons.eye,
                  color: Color(0xFF3B82F6),
                  size: 28,
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.2),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: const Center(
                child: Icon(
                  Ionicons.create,
                  color: Color(0xFF10B981),
                  size: 28,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return AnimatedBuilder(
      animation: _slideAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - _slideAnimation.value)),
          child: Opacity(
            opacity: _slideAnimation.value,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      icon: Ionicons.eye,
                      label: 'View',
                      color: const Color(0xFF3B82F6),
                      onTap: widget.onViewDetails,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildActionButton(
                      icon: Ionicons.create,
                      label: 'Edit',
                      color: const Color(0xFF10B981),
                      onTap: widget.onEdit,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildActionButton(
                      icon: Ionicons.trash,
                      label: 'Delete',
                      color: const Color(0xFFEF4444),
                      onTap: widget.onDelete,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: color,
                size: 18,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gender = widget.patient['gender']?.toString() ?? 'Unknown';
    final genderColor = _getGenderColor(gender);

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Stack(
              children: [
                // Swipe Actions Background
                if (_isSwiped) _buildSwipeActions(),
                
                // Main Card
                GestureDetector(
                  onTap: () {
                    widget.onTap?.call();
                    if (widget.enableAnimations) {
                      _slideController.forward().then((_) {
                        _slideController.reverse();
                      });
                    }
                  },
                  onTapDown: (_) {
                    if (widget.enableAnimations) {
                      _scaleController.forward();
                    }
                    setState(() {
                      _isPressed = true;
                    });
                  },
                  onTapUp: (_) {
                    if (widget.enableAnimations) {
                      _scaleController.reverse();
                    }
                    setState(() {
                      _isPressed = false;
                    });
                  },
                  onTapCancel: () {
                    if (widget.enableAnimations) {
                      _scaleController.reverse();
                    }
                    setState(() {
                      _isPressed = false;
                    });
                  },
                  onPanUpdate: (details) {
                    if (widget.enableSwipeActions) {
                      setState(() {
                        _swipeOffset += details.delta.dx;
                        _isSwiped = _swipeOffset.abs() > 50;
                      });
                    }
                  },
                  onPanEnd: (details) {
                    if (widget.enableSwipeActions && _swipeOffset.abs() > 100) {
                      if (_swipeOffset > 0) {
                        widget.onViewDetails?.call();
                      } else {
                        widget.onEdit?.call();
                      }
                    }
                    setState(() {
                      _swipeOffset = 0.0;
                      _isSwiped = false;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    transform: Matrix4.identity()..translate(_swipeOffset),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            Colors.grey[50]!,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: genderColor.withOpacity(0.1),
                            blurRadius: 20,
                            spreadRadius: 2,
                            offset: const Offset(0, 8),
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            spreadRadius: 1,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          children: [
                            // Shimmer Effect
                            Positioned.fill(
                              child: _buildShimmerEffect(),
                            ),
                            
                            // Main Content
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  // Header Row
                                  Row(
                                    children: [
                                      // Patient Avatar
                                      _buildPatientAvatar(gender),
                                      const SizedBox(width: 16),
                                      
                                      // Patient Info
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              widget.patient['name'] ?? 'Unknown Patient',
                                              style: const TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF1F2937),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'ID: ${widget.patient['id'] ?? 'N/A'}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      
                                      // Gender Badge
                                      _buildGenderBadge(gender),
                                    ],
                                  ),
                                  
                                  const SizedBox(height: 16),
                                  
                                  // Contact Information
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.blue[50],
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: Colors.blue[200]!,
                                        width: 1,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Ionicons.call,
                                              color: Colors.blue[600],
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              widget.patient['phone'] ?? 'No phone',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.blue[800],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              Ionicons.location,
                                              color: Colors.blue[600],
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                widget.patient['address'] ?? 'No address',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.blue[800],
                                                  height: 1.4,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  
                                  // Quick Actions
                                  if (widget.enableAnimations) ...[
                                    const SizedBox(height: 16),
                                    _buildQuickActions(),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
