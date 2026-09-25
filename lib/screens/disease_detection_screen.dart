import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_agri_app/bloc/disease/disease_bloc.dart';
import 'package:smart_agri_app/bloc/disease/disease_event.dart';
import 'package:smart_agri_app/bloc/disease/disease_state.dart';

class DiseaseDetectionScreen extends StatelessWidget {
  const DiseaseDetectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DiseaseBloc(),
      child: const DiseaseView(),
    );
  }
}

class DiseaseView extends StatefulWidget {
  const DiseaseView({super.key});

  @override
  State<DiseaseView> createState() => _DiseaseViewState();
}

class _DiseaseViewState extends State<DiseaseView> {
  String _selectedCrop = 'Tomato';

  final List<Map<String, String>> _supportedCrops = [
    {'name': 'Tomato', 'icon': '🍅'},
    {'name': 'Potato', 'icon': '🥔'},
    {'name': 'Rice (Paddy)', 'icon': '🍚'},
    {'name': 'Wheat', 'icon': '🌾'},
    {'name': 'Corn (Maize)', 'icon': '🌽'},
    {'name': 'Cabbage', 'icon': '🥬'},
    {'name': 'Pepper (Chilli)', 'icon': '🌶️'},
    {'name': 'Apple', 'icon': '🍏'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "AI Plant Disease Diagnosis",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              "Instant leaf pathology & agronomy remedies",
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.green),
            tooltip: "Reset",
            onPressed: () => context.read<DiseaseBloc>().add(ResetEvent()),
          )
        ],
      ),
      body: BlocBuilder<DiseaseBloc, DiseaseState>(
        builder: (context, state) {
          if (state is DiseaseLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Colors.green),
                  const SizedBox(height: 16),
                  Text(
                    "Analyzing leaf pathology for $_selectedCrop...",
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "Inspecting color spectrum, lesion spots & tissue patterns",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            );
          } else if (state is DiseaseSuccess) {
            return _buildResult(context, state);
          } else if (state is DiseaseError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                    const SizedBox(height: 12),
                    Text(state.error, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<DiseaseBloc>().add(ResetEvent()),
                      child: const Text("Try Again"),
                    ),
                  ],
                ),
              ),
            );
          }
          return _buildInputScreen(context);
        },
      ),
    );
  }

  // Camera & Gallery Scanner Home View
  Widget _buildInputScreen(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Crop Selector Header
          const Text(
            "1. Select Target Crop",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _supportedCrops.length,
              itemBuilder: (context, index) {
                final crop = _supportedCrops[index];
                final bool isSelected = crop['name'] == _selectedCrop;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(
                      "${crop['icon']} ${crop['name']}",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: Colors.green.shade700,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: isSelected ? Colors.green.shade700 : Colors.grey.shade300),
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedCrop = crop['name']!);
                      }
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // Upload Card Hero
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.green.shade100),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.document_scanner, size: 54, color: Colors.green.shade700),
                ),
                const SizedBox(height: 16),
                Text(
                  "Scan $_selectedCrop Foliage",
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Take a clear, close-up photo of the affected leaf showing both the healthy and diseased spots.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.4),
                ),
                const SizedBox(height: 24),

                // Action Buttons Row
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          context.read<DiseaseBloc>().add(
                            PickImageEvent(
                              source: ImageSource.camera,
                              cropHint: _selectedCrop,
                            ),
                          );
                        },
                        icon: const Icon(Icons.camera_alt),
                        label: const Text("Camera", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.green.shade800,
                          side: BorderSide(color: Colors.green.shade700, width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          context.read<DiseaseBloc>().add(
                            PickImageEvent(
                              source: ImageSource.gallery,
                              cropHint: _selectedCrop,
                            ),
                          );
                        },
                        icon: const Icon(Icons.photo_library),
                        label: const Text("Gallery", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Photography tips
          const Text(
            "Tips for Best Accuracy",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          _buildTipRow(Icons.wb_sunny_outlined, "Ensure ample natural daylight without heavy shadows."),
          _buildTipRow(Icons.crop_free, "Keep the leaf centered and fill at least 70% of the camera frame."),
          _buildTipRow(Icons.filter_center_focus, "Tap on screen to focus clearly on the discolored spots."),
        ],
      ),
    );
  }

  Widget _buildTipRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.green.shade700),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 12, color: Colors.black87)),
          ),
        ],
      ),
    );
  }

  // Diagnosis Results View (Wrapped in SingleChildScrollView so pixels NEVER overflow!)
  Widget _buildResult(BuildContext context, DiseaseSuccess state) {
    final bool isHealthy = state.disease.toLowerCase().contains("healthy");
    final Color statusColor = isHealthy ? Colors.green.shade700 : Colors.red.shade700;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Leaf Photo Box
          if (state.selectedImage != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                state.selectedImage!,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 16),

          // Diagnosis Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isHealthy ? Colors.green.shade50 : Colors.red.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: statusColor.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isHealthy ? "HEALTHY CROP" : "DISEASE DETECTED",
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      "Confidence: ${(state.confidence * 100).toStringAsFixed(0)}%",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: statusColor),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  state.disease,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: statusColor),
                ),
                if (state.crop != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    "Crop: ${state.crop}",
                    style: const TextStyle(fontSize: 13, color: Colors.black54, fontWeight: FontWeight.w500),
                  ),
                ],
                if (state.cause != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    "Cause: ${state.cause}",
                    style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.3),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Chemical / Recommended Treatment Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.medical_services_outlined, color: Colors.blue.shade700, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      "Recommended Treatment",
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  state.advice,
                  style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Organic Treatment Card
          if (state.organicTreatment != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.eco, color: Colors.green.shade700, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        "Organic & Biological Control",
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.organicTreatment!,
                    style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Scan another button
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => context.read<DiseaseBloc>().add(ResetEvent()),
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text("Scan Another Leaf", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
