import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/market/price_bloc.dart';
import '../../bloc/market/price_event.dart';
import '../../bloc/market/price_state.dart';
import '../../models/market/commodity.dart';
import '../../models/market/geography.dart';
import '../../models/market/market.dart';
import '../../models/market/price.dart';

class MarketPricesScreen extends StatefulWidget {
  const MarketPricesScreen({super.key});

  @override
  State<MarketPricesScreen> createState() => _MarketPricesScreenState();
}

class _MarketPricesScreenState extends State<MarketPricesScreen> {
  Commodity? _selectedCommodity;
  Geography? _selectedState;
  Geography? _selectedDistrict;
  Market? _selectedMarket;

  // Active display identifiers
  String _activeCommodityName = 'Tomato';
  String _activeMarketName = 'Azadpur Mandi';
  String _activeStateName = 'Delhi / Punjab';

  // Popular quick-access crops
  final List<Map<String, dynamic>> _quickCrops = [
    {'id': 1, 'name': 'Tomato', 'icon': '🍅'},
    {'id': 2, 'name': 'Potato', 'icon': '🥔'},
    {'id': 3, 'name': 'Onion', 'icon': '🧅'},
    {'id': 4, 'name': 'Wheat', 'icon': '🌾'},
    {'id': 5, 'name': 'Paddy (Rice)', 'icon': '🍚'},
    {'id': 7, 'name': 'Cotton', 'icon': '☁️'},
    {'id': 9, 'name': 'Soybean', 'icon': '🌱'},
    {'id': 8, 'name': 'Mustard', 'icon': '🌼'},
    {'id': 6, 'name': 'Maize', 'icon': '🌽'},
    {'id': 10, 'name': 'Moong Dal', 'icon': '🧆'},
    {'id': 13, 'name': 'Brinjal', 'icon': '🍆'},
    {'id': 14, 'name': 'Apple', 'icon': '🍎'},
    {'id': 15, 'name': 'Banana', 'icon': '🍌'},
  ];

  @override
  void initState() {
    super.initState();
    context.read<PriceBloc>().add(LoadCommodities());
    context.read<PriceBloc>().add(LoadGeographies());

    // Default fetch for Tomato
    _fetchPricesForCommodity(1, 'Tomato');
  }

  void _fetchPricesForCommodity(int commodityId, String commodityName) {
    setState(() {
      _activeCommodityName = commodityName;
    });

    final now = DateTime.now();
    final from = now.subtract(const Duration(days: 7));

    context.read<PriceBloc>().add(LoadPrices(
      commodityId: commodityId,
      stateId: _selectedState?.censusStateId ?? 1,
      districtId: [_selectedDistrict?.censusDistrictId ?? 101],
      marketId: [_selectedMarket?.marketId ?? 1011],
      fromDate: from.toIso8601String().substring(0, 10),
      toDate: now.toIso8601String().substring(0, 10),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: BlocBuilder<PriceBloc, PriceState>(
        builder: (context, state) {
          return CustomScrollView(
            slivers: [
              // Top App Bar / Header
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Mandi Market Rates",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade900,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Agmarknet daily wholesale commodity prices",
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.tune, color: Colors.green.shade800, size: 20),
                            ),
                            tooltip: "Filter Mandi & State",
                            onPressed: () => _openFilterDialog(state),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Horizontal Quick Crop Selector Chips
                      SizedBox(
                        height: 38,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _quickCrops.length,
                          itemBuilder: (context, index) {
                            final crop = _quickCrops[index];
                            final bool isSelected = crop['name'] == _activeCommodityName;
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
                                backgroundColor: Colors.grey.shade100,
                                showCheckmark: false,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: isSelected ? Colors.green.shade700 : Colors.grey.shade300,
                                  ),
                                ),
                                onSelected: (selected) {
                                  if (selected) {
                                    _fetchPricesForCommodity(crop['id'], crop['name']);
                                  }
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content Body
              if (state.loading && state.prices.isEmpty)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state.prices.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.storefront_outlined, size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            "No Mandi rates found for $_activeCommodityName",
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            "Try picking a different commodity or changing the market location.",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => _openFilterDialog(state),
                            icon: const Icon(Icons.filter_alt),
                            label: const Text("Change Market"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildListDelegate([
                    // Commodity Hero Header Card
                    _buildHeroOverview(state.prices),

                    // Price Trend Graph
                    _buildTrendGraph(state.prices),

                    // Detailed Rates Table / List
                    _buildDetailedPriceList(state.prices),

                    const SizedBox(height: 40),
                  ]),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openFilterDialog(context.read<PriceBloc>().state),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.filter_alt_outlined),
        label: const Text("Filter Mandi"),
      ),
    );
  }

  // Hero Card with active commodity, market name, current modal rate, and retail conversion
  Widget _buildHeroOverview(List<PriceData> prices) {
    final latestPrice = prices.last;
    final double modalQtl = latestPrice.modalPrice;
    final double retailKg = (modalQtl / 100.0) * 1.25; // standard ~25% retail mark-up
    final double minQtl = latestPrice.minPrice;
    final double maxQtl = latestPrice.maxPrice;

    // Calculate 7-day trend
    double trendPercent = 0.0;
    if (prices.length >= 2) {
      final firstPrice = prices.first.modalPrice;
      if (firstPrice > 0) {
        trendPercent = ((modalQtl - firstPrice) / firstPrice) * 100.0;
      }
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade800, Colors.teal.shade700],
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "Market: $_activeMarketName ($_activeStateName)",
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _activeCommodityName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: trendPercent >= 0 ? Colors.green.shade400 : Colors.redAccent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      trendPercent >= 0 ? Icons.trending_up : Icons.trending_down,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "${trendPercent >= 0 ? '+' : ''}${trendPercent.toStringAsFixed(1)}%",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Price Metrics Row
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Modal Wholesale Rate",
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "₹${modalQtl.toStringAsFixed(0)} / Qtl",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "≈ ₹${retailKg.toStringAsFixed(1)} / kg retail",
                        style: TextStyle(color: Colors.yellow.shade200, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Container(height: 40, width: 1, color: Colors.white24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Today's Mandi Range",
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "₹${minQtl.toStringAsFixed(0)} - ₹${maxQtl.toStringAsFixed(0)}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Text(
                        "Per Quintal (100 kg)",
                        style: TextStyle(color: Colors.white60, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Price Trend Chart Card
  Widget _buildTrendGraph(List<PriceData> prices) {
    if (prices.length < 2) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "7-Day Price Trend (₹/Quintal)",
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  _buildLegendItem(Colors.green.shade600, "Modal"),
                  const SizedBox(width: 10),
                  _buildLegendItem(Colors.blueAccent, "Max"),
                  const SizedBox(width: 10),
                  _buildLegendItem(Colors.redAccent, "Min"),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.grey.withValues(alpha: 0.15),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: (prices.length / 4).clamp(1.0, 10.0),
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < prices.length) {
                          final date = prices[index].date;
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '${date.day}/${date.month}',
                              style: const TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 45,
                      getTitlesWidget: (value, meta) => Text(
                        "₹${value.toInt()}",
                        style: const TextStyle(fontSize: 9, color: Colors.grey),
                      ),
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  // Min Price Line
                  LineChartBarData(
                    spots: prices.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.minPrice)).toList(),
                    isCurved: true,
                    color: Colors.redAccent.withValues(alpha: 0.7),
                    barWidth: 1.5,
                    dotData: const FlDotData(show: false),
                  ),
                  // Max Price Line
                  LineChartBarData(
                    spots: prices.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.maxPrice)).toList(),
                    isCurved: true,
                    color: Colors.blueAccent.withValues(alpha: 0.7),
                    barWidth: 1.5,
                    dotData: const FlDotData(show: false),
                  ),
                  // Modal Price Line
                  LineChartBarData(
                    spots: prices.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.modalPrice)).toList(),
                    isCurved: true,
                    color: Colors.green.shade600,
                    barWidth: 3,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 3,
                          color: Colors.green.shade700,
                          strokeWidth: 1,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Detailed Mandi Rates List
  Widget _buildDetailedPriceList(List<PriceData> prices) {
    final reversedPrices = prices.reversed.toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Daily Mandi Rates Record",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade900,
                ),
              ),
              Text(
                "${prices.length} records",
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: reversedPrices.length,
            itemBuilder: (context, index) {
              final price = reversedPrices[index];
              final retailKg = (price.modalPrice / 100.0) * 1.25;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Text(
                            "${price.date.day}",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade800,
                            ),
                          ),
                          Text(
                            _getMonthAbbr(price.date.month),
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "$_activeCommodityName (Standard Grade)",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "$_activeMarketName • Range: ₹${price.minPrice.toInt()} - ₹${price.maxPrice.toInt()}",
                            style: const TextStyle(color: Colors.black54, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "₹${price.modalPrice.toInt()}",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                          ),
                        ),
                        Text(
                          "₹${retailKg.toStringAsFixed(1)}/kg",
                          style: const TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  String _getMonthAbbr(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return (month >= 1 && month <= 12) ? months[month - 1] : '';
  }

  void _openFilterDialog(PriceState state) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: StatefulBuilder(
            builder: (ctx, setDialogState) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.filter_list, color: Colors.green.shade700),
                        const SizedBox(width: 8),
                        Text(
                          "Select Mandi & Crop",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.green.shade900,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),

                    // Commodity Dropdown
                    _buildDropdown<Commodity>(
                      items: state.commodities,
                      value: _selectedCommodity,
                      onChanged: (value) {
                        setDialogState(() => _selectedCommodity = value);
                      },
                      hint: 'Select Commodity',
                      displayString: (c) => c.commodityName,
                    ),
                    const SizedBox(height: 12),

                    // State Dropdown
                    _buildDropdown<Geography>(
                      items: state.geographies
                          .map((g) => g.censusStateId)
                          .toSet()
                          .map((id) => state.geographies.firstWhere((g) => g.censusStateId == id))
                          .toList(),
                      value: _selectedState,
                      onChanged: (value) {
                        setDialogState(() {
                          _selectedState = value;
                          _selectedDistrict = null;
                          _selectedMarket = null;
                        });
                      },
                      hint: 'Select State',
                      displayString: (g) => g.censusStateName,
                    ),
                    const SizedBox(height: 12),

                    // District Dropdown
                    if (_selectedState != null)
                      _buildDropdown<Geography>(
                        items: state.geographies
                            .where((g) => g.censusStateId == _selectedState!.censusStateId)
                            .map((g) => g.censusDistrictId)
                            .toSet()
                            .map((id) => state.geographies.firstWhere((g) => g.censusDistrictId == id))
                            .toList(),
                        value: _selectedDistrict,
                        onChanged: (value) {
                          setDialogState(() {
                            _selectedDistrict = value;
                            _selectedMarket = null;
                          });
                          if (_selectedCommodity != null && value != null) {
                            context.read<PriceBloc>().add(LoadMarkets(
                              commodityId: _selectedCommodity!.commodityId,
                              stateId: _selectedState!.censusStateId,
                              districtId: value.censusDistrictId,
                            ));
                          }
                        },
                        hint: 'Select District',
                        displayString: (g) => g.censusDistrictName,
                      ),
                    const SizedBox(height: 16),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        if (_selectedCommodity != null) {
                          setState(() {
                            _activeCommodityName = _selectedCommodity!.commodityName;
                            if (_selectedState != null) {
                              _activeStateName = _selectedState!.censusStateName;
                            }
                            if (_selectedDistrict != null) {
                              _activeMarketName = "${_selectedDistrict!.censusDistrictName} Mandi";
                            }
                          });
                          _fetchPricesForCommodity(
                            _selectedCommodity!.commodityId,
                            _selectedCommodity!.commodityName,
                          );
                        }
                        Navigator.pop(ctx);
                      },
                      child: const Text("Apply Filter", style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildDropdown<T>({
    required List<T> items,
    required T? value,
    required Function(T?) onChanged,
    required String hint,
    required String Function(T) displayString,
  }) {
    return DropdownButtonFormField<T>(
      isExpanded: true,
      initialValue: value,
      onChanged: onChanged,
      items: items.map((T item) {
        return DropdownMenuItem<T>(
          value: item,
          child: Text(displayString(item), style: const TextStyle(fontSize: 14)),
        );
      }).toList(),
      decoration: InputDecoration(
        labelText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }
}
