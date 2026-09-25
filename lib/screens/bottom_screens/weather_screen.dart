import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_agri_app/bloc/weather/weather_bloc.dart';
import 'package:smart_agri_app/bloc/weather/weather_event.dart';
import 'package:smart_agri_app/bloc/weather/weather_state.dart';
import 'package:smart_agri_app/models/weather/weather_model.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  // Preset prominent agricultural hubs across India
  static final List<Map<String, dynamic>> _agriLocations = [
    {'city': 'Ludhiana', 'state': 'Punjab', 'lat': 30.90, 'lon': 75.85, 'crop': 'Wheat & Rice Hub'},
    {'city': 'Nashik', 'state': 'Maharashtra', 'lat': 19.99, 'lon': 73.78, 'crop': 'Onion & Grape Belt'},
    {'city': 'Indore', 'state': 'Madhya Pradesh', 'lat': 22.71, 'lon': 75.85, 'crop': 'Soybean & Wheat'},
    {'city': 'Karnal', 'state': 'Haryana', 'lat': 29.68, 'lon': 76.99, 'crop': 'Basmati Rice Hub'},
    {'city': 'Agra', 'state': 'Uttar Pradesh', 'lat': 27.17, 'lon': 78.00, 'crop': 'Potato & Mustard'},
    {'city': 'Rajkot', 'state': 'Gujarat', 'lat': 22.30, 'lon': 70.80, 'crop': 'Cotton & Groundnut'},
    {'city': 'Guntur', 'state': 'Andhra Pradesh', 'lat': 16.30, 'lon': 80.43, 'crop': 'Chilli & Tobacco'},
    {'city': 'Guwahati', 'state': 'Assam', 'lat': 26.18, 'lon': 91.73, 'crop': 'Tea & Paddy'},
    {'city': 'Bengaluru Rural', 'state': 'Karnataka', 'lat': 12.97, 'lon': 77.59, 'crop': 'Horticulture & Ragi'},
    {'city': 'Varanasi', 'state': 'Uttar Pradesh', 'lat': 25.31, 'lon': 82.97, 'crop': 'Vegetables & Rice'},
    {'city': 'Jaipur', 'state': 'Rajasthan', 'lat': 26.91, 'lon': 75.78, 'crop': 'Mustard & Millets'},
    {'city': 'Patna', 'state': 'Bihar', 'lat': 25.59, 'lon': 85.13, 'crop': 'Maize & Pulses'},
    {'city': 'New Delhi', 'state': 'Delhi NCR', 'lat': 28.61, 'lon': 77.20, 'crop': 'Central Zone'},
  ];

  late Map<String, dynamic> _selectedLocation;

  @override
  void initState() {
    super.initState();
    _selectedLocation = _agriLocations[0]; // Default: Ludhiana, Punjab
    _loadWeatherForLocation(_selectedLocation);
  }

  void _loadWeatherForLocation(Map<String, dynamic> location) {
    setState(() {
      _selectedLocation = location;
    });

    context.read<WeatherBloc>().add(
      FetchWeatherForecast(
        lat: location['lat'] as double,
        lon: location['lon'] as double,
        days: 7,
        cityName: location['city'] as String,
        stateName: location['state'] as String,
      ),
    );
  }

  void _showLocationPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Select Farm Location",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade900,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: _agriLocations.length,
                  itemBuilder: (context, index) {
                    final loc = _agriLocations[index];
                    final bool isSelected = loc['city'] == _selectedLocation['city'];

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isSelected ? Colors.green : Colors.grey.shade100,
                        child: Icon(
                          Icons.location_on,
                          color: isSelected ? Colors.white : Colors.green.shade700,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        "${loc['city']}, ${loc['state']}",
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? Colors.green.shade800 : Colors.black87,
                        ),
                      ),
                      subtitle: Text(
                        loc['crop'] as String,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
                      onTap: () {
                        Navigator.pop(ctx);
                        _loadWeatherForLocation(loc);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: BlocBuilder<WeatherBloc, WeatherState>(
        builder: (context, state) {
          if (state is WeatherLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is WeatherLoaded) {
            final weather = state.weatherResponse;
            return RefreshIndicator(
              onRefresh: () async => _loadWeatherForLocation(_selectedLocation),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Location bar
                    _buildLocationSelectorBar(),
                    const SizedBox(height: 12),

                    // Current Weather Hero Card
                    _buildCurrentWeatherHero(weather),
                    const SizedBox(height: 14),

                    // Key Weather Metrics Grid (Humidity, Wind, Rain, UV)
                    _buildMetricsGrid(weather),
                    const SizedBox(height: 14),

                    // Smart Farm Weather Advisory Card
                    _buildAgriculturalAdvisory(weather),
                    const SizedBox(height: 18),

                    // 7-Day Forecast Section
                    if (weather.forecast != null) ..._build7DayForecast(weather.forecast!),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            );
          } else if (state is WeatherError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.cloud_off, size: 60, color: Colors.orange.shade400),
                    const SizedBox(height: 12),
                    Text(
                      "Weather data currently unavailable",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
                    ),
                    const SizedBox(height: 8),
                    Text(state.message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                      onPressed: () => _loadWeatherForLocation(_selectedLocation),
                      icon: const Icon(Icons.refresh),
                      label: const Text("Retry Connection"),
                    ),
                  ],
                ),
              ),
            );
          }
          return const Center(child: Text("Select location to view farm weather"));
        },
      ),
    );
  }

  // Location selector ribbon
  Widget _buildLocationSelectorBar() {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: _showLocationPicker,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.shade200),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 4, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Icon(Icons.location_on, color: Colors.green.shade700, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${_selectedLocation['city']}, ${_selectedLocation['state']}",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  Text(
                    "Region: ${_selectedLocation['crop']}",
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Change", style: TextStyle(color: Colors.green.shade800, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 2),
                  Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.green.shade800),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Current Weather Hero Card
  Widget _buildCurrentWeatherHero(WeatherResponse weather) {
    final current = weather.currentWather;
    final String conditionText = current.condition.text;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    weather.location.name,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  Text(
                    "${weather.location.region}, ${weather.location.country}",
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${current.tempC.toStringAsFixed(1)}°",
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        "C",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.white70),
                      ),
                    ],
                  ),
                  if (current.feelsLikeC != null)
                    Text(
                      "Feels like ${current.feelsLikeC!.toStringAsFixed(1)}°C",
                      style: TextStyle(fontSize: 12, color: Colors.yellow.shade200),
                    ),
                ],
              ),
              Column(
                children: [
                  Image.network(
                    'http:${current.condition.icon}',
                    width: 72,
                    height: 72,
                    errorBuilder: (_, __, ___) => const Icon(Icons.wb_sunny, color: Colors.white, size: 64),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    conditionText,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Key Weather Metrics Grid
  Widget _buildMetricsGrid(WeatherResponse weather) {
    final current = weather.currentWather;
    final int humidity = current.humidity;
    final double wind = current.windKph ?? 12.0;
    final int rain = current.rainChance ?? 10;
    final double uv = current.uvIndex ?? 5.0;

    return Row(
      children: [
        Expanded(
          child: _buildMetricTile(
            icon: Icons.water_drop,
            iconColor: Colors.blue,
            title: "Humidity",
            value: "$humidity%",
            subtitle: humidity > 75 ? "High (Fungal Risk)" : "Optimal",
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetricTile(
            icon: Icons.air,
            iconColor: Colors.teal,
            title: "Wind Speed",
            value: "${wind.toStringAsFixed(0)} km/h",
            subtitle: wind < 18 ? "Safe for Spraying" : "Windy",
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetricTile(
            icon: Icons.umbrella,
            iconColor: Colors.indigo,
            title: "Rain Chance",
            value: "$rain%",
            subtitle: rain > 40 ? "Rain Expected" : "Low Risk",
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetricTile(
            icon: Icons.wb_sunny,
            iconColor: Colors.amber.shade800,
            title: "UV Index",
            value: uv.toStringAsFixed(1),
            subtitle: uv > 7 ? "Very High" : "Moderate",
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 9, color: Colors.green.shade800, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // Smart Agricultural Advisory Card
  Widget _buildAgriculturalAdvisory(WeatherResponse weather) {
    final current = weather.currentWather;
    final int rain = current.rainChance ?? 10;
    final double wind = current.windKph ?? 12.0;
    final int humidity = current.humidity;

    String sprayStatus = "✅ Optimal conditions for pesticide & nutrient spraying";
    Color sprayColor = Colors.green.shade700;
    if (wind > 18.0) {
      sprayStatus = "⚠️ High wind ($wind km/h): Postpone spraying to prevent chemical drift.";
      sprayColor = Colors.orange.shade800;
    } else if (rain > 40) {
      sprayStatus = "⚠️ Rain expected ($rain%): Do not spray chemicals today (washout risk).";
      sprayColor = Colors.red.shade700;
    }

    String irrigationStatus = "💧 Normal dry weather: Maintain scheduled field irrigation.";
    if (rain > 50) {
      irrigationStatus = "🌧️ High rain chance: Pause irrigation to avoid waterlogging.";
    }

    String cropHealthStatus = "🌱 Favorable weather for plant photosynthesis and growth.";
    if (humidity > 80) {
      cropHealthStatus = "⚠️ High humidity ($humidity%): Monitor closely for powdery mildew & fungal leaf blight.";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.psychology, color: Colors.green.shade800, size: 22),
              const SizedBox(width: 8),
              Text(
                "Smart Agricultural Advisory",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildAdvisoryRow(Icons.colorize, sprayStatus, sprayColor),
          const SizedBox(height: 8),
          _buildAdvisoryRow(Icons.water_drop_outlined, irrigationStatus, Colors.blue.shade800),
          const SizedBox(height: 8),
          _buildAdvisoryRow(Icons.eco_outlined, cropHealthStatus, Colors.teal.shade800),
        ],
      ),
    );
  }

  Widget _buildAdvisoryRow(IconData icon, String text, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 12, color: color, height: 1.3, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  // 7-Day Forecast Section
  List<Widget> _build7DayForecast(Forecast forecast) {
    return [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "7-Day Agricultural Forecast",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade900,
            ),
          ),
          Text(
            "Daily outlook",
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
      const SizedBox(height: 10),
      ...forecast.forecastday.asMap().entries.map((entry) {
        final index = entry.key;
        final day = entry.value;
        final iconUrl = 'http:${day.day.condition.icon}';
        final String dayTitle = index == 0 ? "Today" : index == 1 ? "Tomorrow" : _formatDayName(day.date);
        final int rainChance = day.day.rainChance ?? 15;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 75,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dayTitle,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: index < 2 ? FontWeight.bold : FontWeight.w600,
                        color: index == 0 ? Colors.green.shade800 : Colors.black87,
                      ),
                    ),
                    Text(
                      _formatDateShort(day.date),
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Image.network(
                iconUrl,
                width: 32,
                height: 32,
                errorBuilder: (_, __, ___) => const Icon(Icons.wb_sunny, color: Colors.orange, size: 24),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      day.day.condition.text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                    Row(
                      children: [
                        Icon(Icons.umbrella, size: 11, color: rainChance > 40 ? Colors.blue : Colors.grey),
                        const SizedBox(width: 3),
                        Text(
                          "$rainChance% rain",
                          style: TextStyle(
                            fontSize: 10,
                            color: rainChance > 40 ? Colors.blue.shade700 : Colors.grey,
                            fontWeight: rainChance > 40 ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${day.day.maxtempC.toStringAsFixed(0)}° / ${day.day.mintempC.toStringAsFixed(0)}°",
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const Text("Max / Min", style: TextStyle(fontSize: 9, color: Colors.grey)),
                ],
              ),
            ],
          ),
        );
      }),
    ];
  }

  String _formatDayName(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[date.weekday - 1];
    } catch (_) {
      return dateStr;
    }
  }

  String _formatDateShort(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return "${date.day}/${date.month}";
    } catch (_) {
      return dateStr;
    }
  }
}
