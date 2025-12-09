import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import '../models/patient_model.dart';

class PatientTile extends StatefulWidget {
  final Patient patient;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool enableAnimations;
  final bool enableSwipeActions;

  const PatientTile({
    super.key,
    required this.patient,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.enableAnimations = true,
    this.enableSwipeActions = true,
  });

  @override
  State<PatientTile> createState() => _PatientTileState();
}

class _PatientTileState extends State<PatientTile>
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
      duration: const Duration(milliseconds: 1800),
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

  Color _getAgeGroupColor(String ageGroup) {
    switch (ageGroup.toLowerCase()) {
      case 'child':
        return const Color(0xFF10B981);
      case 'adult':
        return const Color(0xFF3B82F6);
      case 'senior':
        return const Color(0xFF8B5CF6);
      default:
        return const Color(0xFF6B7280);
    }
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

  Widget _buildPatientAvatar() {
    final genderColor = _getGenderColor(widget.patient.gender);
    
    return Container(
      width: 48,
      height: 48,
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
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Text(
          widget.patient.initials,
          style: TextStyle(
            color: genderColor,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildGenderBadge() {
    final genderColor = _getGenderColor(widget.patient.gender);
    final genderIcon = _getGenderIcon(widget.patient.gender);
    final isFemale = widget.patient.gender.toLowerCase().contains('female');
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            genderColor.withOpacity(0.1),
            genderColor.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: genderColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            genderIcon,
            size: 12,
            color: genderColor,
          ),
          const SizedBox(width: 4),
          Text(
            isFemale ? "F" : "M",
            style: TextStyle(
              color: genderColor,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgeGroupBadge() {
    final ageGroupColor = _getAgeGroupColor(widget.patient.ageGroup);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ageGroupColor.withOpacity(0.1),
            ageGroupColor.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ageGroupColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        widget.patient.ageGroup.toUpperCase(),
        style: TextStyle(
          color: ageGroupColor,
          fontWeight: FontWeight.w700,
          fontSize: 10,
        ),
      ),
    );
  }

  Widget _buildAllergyBadge() {
    if (!widget.patient.hasAllergies) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.red.withOpacity(0.1),
            Colors.red.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.red.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Ionicons.warning,
            size: 12,
            color: Colors.red[600],
          ),
          const SizedBox(width: 4),
          Text(
            'ALLERGIES',
            style: TextStyle(
              color: Colors.red[600],
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwipeActions() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            const Color(0xFF3B82F6).withOpacity(0.1),
            const Color(0xFFEF4444).withOpacity(0.1),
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
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
              child: const Center(
                child: Icon(
                  Ionicons.create,
                  color: Color(0xFF3B82F6),
                  size: 24,
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withOpacity(0.2),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: const Center(
                child: Icon(
                  Ionicons.trash,
                  color: Color(0xFFEF4444),
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final genderColor = _getGenderColor(widget.patient.gender);

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
            child: Stack(
              children: [
                // Swipe Actions Background
                if (_isSwiped) _buildSwipeActions(),
                
                // Main Tile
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
                        _isSwiped = _swipeOffset.abs() > 30;
                      });
                    }
                  },
                  onPanEnd: (details) {
                    if (widget.enableSwipeActions && _swipeOffset.abs() > 80) {
                      if (_swipeOffset > 0) {
                        widget.onEdit?.call();
                      } else {
                        widget.onDelete?.call();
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
                        borderRadius: BorderRadius.circular(16),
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
                            blurRadius: 12,
                            spreadRadius: 1,
                            offset: const Offset(0, 4),
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                            spreadRadius: 1,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Stack(
                          children: [
                            // Shimmer Effect
                            Positioned.fill(
                              child: _buildShimmerEffect(),
                            ),
                            
                            // Main Content
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  // Patient Avatar
                                  _buildPatientAvatar(),
                                  const SizedBox(width: 16),
                                  
                                  // Patient Info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Name and Badges
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                widget.patient.fullName,
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF1F2937),
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            _buildGenderBadge(),
                                            const SizedBox(width: 4),
                                            _buildAgeGroupBadge(),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        
                                        // Age and Gender
                                        Row(
                                          children: [
                                            Icon(
                                              Ionicons.calendar,
                                              size: 14,
                                              color: Colors.grey[600],
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${widget.patient.age} years',
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey[700],
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Icon(
                                              _getGenderIcon(widget.patient.gender),
                                              size: 14,
                                              color: Colors.grey[600],
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              widget.patient.genderDisplayName,
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey[700],
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                        
                                        // Contact Info
                                        if (widget.patient.email != null || widget.patient.phoneNumber != null) ...[
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              if (widget.patient.email != null) ...[
                                                Icon(
                                                  Ionicons.mail,
                                                  size: 14,
                                                  color: Colors.grey[600],
                                                ),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    widget.patient.email!,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.grey[600],
                                                    ),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                              if (widget.patient.phoneNumber != null) ...[
                                                if (widget.patient.email != null) const SizedBox(width: 16),
                                                Icon(
                                                  Ionicons.call,
                                                  size: 14,
                                                  color: Colors.grey[600],
                                                ),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    widget.patient.phoneNumber!,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.grey[600],
                                                    ),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                        
                                        // Allergy Badge
                                        if (widget.patient.hasAllergies) ...[
                                          const SizedBox(height: 8),
                                          _buildAllergyBadge(),
                                        ],
                                      ],
                                    ),
                                  ),
                                  
                                  // Arrow Icon
                                  Icon(
                                    Ionicons.chevron_forward,
                                    size: 16,
                                    color: Colors.grey[400],
                                  ),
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
