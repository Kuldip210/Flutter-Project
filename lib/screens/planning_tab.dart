import 'package:flutter/material.dart';
import 'package:smart_agri_app/screens/planning_details_screen.dart';

import '../models/planning/crop_planning.dart';
import '../service/crop_service.dart';
import '../utils/create_planning_dialog.dart';

class PlanningTab extends StatefulWidget {
  final CropService cropService;

  const PlanningTab({super.key, required this.cropService});

  @override
  State<PlanningTab> createState() => _PlanningTabState();
}

class _PlanningTabState extends State<PlanningTab> {
  late Future<List<CropPlanning>> futurePlanning;

  @override
  void initState() {
    super.initState();
    futurePlanning = widget.cropService.getCropPlannings();
  }

  void _refreshPlanning() {
    setState(() {
      futurePlanning = widget.cropService.getCropPlannings();
    });
  }

  Future<void> _deletePlanning(CropPlanning planning) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Crop Plan'),
        content: Text('Are you sure you want to delete the plan for "${planning.cropName ?? 'this crop'}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await widget.cropService.deleteCropPlanning(planning.id);
        _refreshPlanning();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Crop plan deleted successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete: $e')),
          );
        }
      }
    }
  }

  Future<void> _createQuickTemplatePlan(int cropId, String cropName, int durationDays) async {
    final now = DateTime.now();
    final harvest = now.add(Duration(days: durationDays));
    final plan = CropPlanning(
      id: 0,
      userId: 0,
      cropId: cropId,
      startDate: now.toIso8601String().substring(0, 10),
      expectedHarvestDate: harvest.toIso8601String().substring(0, 10),
      notes: "Quick starter plan for $cropName with scheduled tasks.",
      irrigationReminder: true,
      fertilizerReminder: true,
      cropName: cropName,
    );

    try {
      await widget.cropService.createCropPlanning(plan);
      _refreshPlanning();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Started $cropName plan with automated tasks!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error creating plan: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: () async {
            _refreshPlanning();
            await futurePlanning;
          },
          child: FutureBuilder<List<CropPlanning>>(
            future: futurePlanning,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_note, size: 60, color: Colors.orange.shade400),
                        const SizedBox(height: 12),
                        const Text(
                          'Crop Planning',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${snapshot.error}'.replaceAll('Exception: ', ''),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.black54, fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _refreshPlanning,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry Connection'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _showCreatePlanningDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('Create New Plan'),
                        ),
                      ],
                    ),
                  ),
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return _buildEmptyState();
              } else {
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final planning = snapshot.data![index];
                    return _buildPlanCard(planning);
                  },
                );
              }
            },
          ),
        ),
        Positioned(
          bottom: 16,
          right: 16,
          child: FloatingActionButton.extended(
            backgroundColor: Colors.green.shade700,
            foregroundColor: Colors.white,
            onPressed: _showCreatePlanningDialog,
            icon: const Icon(Icons.add),
            label: const Text("New Plan"),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green.shade700, Colors.teal.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.calendar_month, color: Colors.white, size: 28),
                    SizedBox(width: 10),
                    Text(
                      'Crop Lifecycle Planner',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Manage sowing dates, watering schedules, fertilizer cycles, and track harvest milestones all in one place.',
                  style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _showCreatePlanningDialog,
                  icon: const Icon(Icons.add_task),
                  label: const Text('Create Custom Plan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.green.shade800,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Quick Starter Templates',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          _buildTemplateTile(
            title: '🌾 Wheat (Rabi Season)',
            duration: '120 days cycle',
            cropId: 1,
            cropName: 'Wheat',
            days: 120,
          ),
          _buildTemplateTile(
            title: '🍅 Tomato (Hybrid Kharif)',
            duration: '90 days cycle',
            cropId: 3,
            cropName: 'Tomato',
            days: 90,
          ),
          _buildTemplateTile(
            title: '🍚 Rice / Paddy (Monsoon)',
            duration: '135 days cycle',
            cropId: 2,
            cropName: 'Rice',
            days: 135,
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateTile({
    required String title,
    required String duration,
    required int cropId,
    required String cropName,
    required int days,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 1,
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(duration, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        trailing: TextButton.icon(
          onPressed: () => _createQuickTemplatePlan(cropId, cropName, days),
          icon: const Icon(Icons.flash_on, size: 16, color: Colors.green),
          label: const Text('Start', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildPlanCard(CropPlanning planning) {
    final double progress = _calculateProgress(planning.startDate, planning.expectedHarvestDate);
    final int daysLeft = _calculateDaysRemaining(planning.expectedHarvestDate);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PlanningDetailsScreen(
                planning: planning,
                cropService: widget.cropService,
              ),
            ),
          ).then((_) => _refreshPlanning());
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.green.shade50,
                    radius: 22,
                    child: const Icon(Icons.eco, color: Colors.green, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          planning.cropName ?? 'Crop #${planning.cropId}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          daysLeft > 0 ? '$daysLeft days until harvest' : 'Harvest period reached',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: daysLeft > 0 ? Colors.green.shade700 : Colors.deepOrange,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.grey),
                    onSelected: (val) {
                      if (val == 'delete') {
                        _deletePlanning(planning);
                      } else if (val == 'view') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PlanningDetailsScreen(
                              planning: planning,
                              cropService: widget.cropService,
                            ),
                          ),
                        ).then((_) => _refreshPlanning());
                      }
                    },
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(
                        value: 'view',
                        child: Row(
                          children: [
                            Icon(Icons.list_alt, size: 18, color: Colors.green),
                            SizedBox(width: 8),
                            Text('View Tasks & Timeline'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete Plan', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    progress >= 1.0 ? Colors.deepOrange : Colors.green.shade600,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Dates Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.play_circle_outline, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        "Sown: ${_formatDate(planning.startDate)}",
                        style: const TextStyle(color: Colors.black54, fontSize: 12),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(Icons.agriculture_outlined, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        "Harvest: ${_formatDate(planning.expectedHarvestDate)}",
                        style: const TextStyle(color: Colors.black54, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),

              if (planning.notes != null && planning.notes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  planning.notes!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontStyle: FontStyle.italic),
                ),
              ],

              const SizedBox(height: 10),
              // Badges
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (planning.irrigationReminder)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.water_drop, size: 12, color: Colors.blue),
                          SizedBox(width: 4),
                          Text("Irrigation Alert", style: TextStyle(fontSize: 11, color: Colors.blue)),
                        ],
                      ),
                    ),
                  if (planning.fertilizerReminder)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.eco, size: 12, color: Colors.green),
                          SizedBox(width: 4),
                          Text("Fertilizer Alert", style: TextStyle(fontSize: 11, color: Colors.green)),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _calculateProgress(String startStr, String harvestStr) {
    try {
      final start = DateTime.parse(startStr);
      final harvest = DateTime.parse(harvestStr);
      final now = DateTime.now();

      final totalDuration = harvest.difference(start).inSeconds;
      if (totalDuration <= 0) return 1.0;

      final elapsed = now.difference(start).inSeconds;
      if (elapsed <= 0) return 0.05;
      return (elapsed / totalDuration).clamp(0.05, 1.0);
    } catch (_) {
      return 0.3;
    }
  }

  int _calculateDaysRemaining(String harvestStr) {
    try {
      final harvest = DateTime.parse(harvestStr);
      final now = DateTime.now();
      return harvest.difference(now).inDays;
    } catch (_) {
      return 0;
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  void _showCreatePlanningDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CreatePlanningDialog(
          cropService: widget.cropService,
          onPlanningCreated: _refreshPlanning,
        );
      },
    );
  }
}