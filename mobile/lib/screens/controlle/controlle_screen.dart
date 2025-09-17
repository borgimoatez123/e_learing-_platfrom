import 'package:flutter/material.dart';
import 'dart:async';
import '../../utils/constants/colors.dart';
import '../../controllers/sensor_controller.dart';
import '../../controllers/led_controller.dart';
import '../../models/sensor.dart';

class ControlleScreen extends StatefulWidget {
  const ControlleScreen({super.key});

  @override
  State<ControlleScreen> createState() => _ControlleScreenState();
}

class _ControlleScreenState extends State<ControlleScreen>
    with TickerProviderStateMixin {
  bool _isLightOn = false;
  bool _isDoorOpen = false;
  late AnimationController _lightAnimationController;
  late AnimationController _doorAnimationController;
  late Animation<double> _lightScaleAnimation;
  late Animation<double> _doorScaleAnimation;
  
  // Sensor data variables
  final SensorController _sensorController = SensorController();
  final LedController _ledController = LedController();
  SensorData? _sensorData;
  bool _isLoadingSensor = false;
  String? _sensorError;
  bool _isControllingLed = false;

  // Real-time update timer
  Timer? _sensorUpdateTimer;
  static const Duration _updateInterval = Duration(seconds: 1);

  @override
  void initState() {
    super.initState();
    _lightAnimationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _doorAnimationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _lightScaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _lightAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    _doorScaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _doorAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    
    // Load sensor data on init and start real-time updates
    _loadSensorData();
    _startRealTimeUpdates();
  }

  @override
  void dispose() {
    _lightAnimationController.dispose();
    _doorAnimationController.dispose();
    _sensorUpdateTimer?.cancel(); // Cancel timer to prevent memory leaks
    super.dispose();
  }

  void _startRealTimeUpdates() {
    _sensorUpdateTimer = Timer.periodic(_updateInterval, (timer) {
      if (mounted) {
        _loadSensorDataSilently();
      }
    });
  }

  void _stopRealTimeUpdates() {
    _sensorUpdateTimer?.cancel();
    _sensorUpdateTimer = null;
  }

  Future<void> _loadSensorData() async {
    setState(() {
      _isLoadingSensor = true;
      _sensorError = null;
    });

    try {
      final sensorData = await _sensorController.getRecentSensorData();
      if (mounted) {
        setState(() {
          _sensorData = sensorData;
          _isLoadingSensor = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _sensorError = e.toString();
          _isLoadingSensor = false;
        });
      }
    }
  }

  // Silent update for real-time refresh (no loading indicator)
  Future<void> _loadSensorDataSilently() async {
    try {
      final sensorData = await _sensorController.getRecentSensorData();
      if (mounted) {
        setState(() {
          _sensorData = sensorData;
          _sensorError = null; // Clear any previous errors
        });
      }
    } catch (e) {
      // Only update error state if we don't have existing data
      if (mounted && _sensorData == null) {
        setState(() {
          _sensorError = e.toString();
        });
      }
    }
  }

  Future<void> _refreshSensorData() async {
    await _loadSensorData();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                Icons.refresh,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text('Sensor data refreshed'),
            ],
          ),
          backgroundColor: TColors.primary,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  void _toggleLight() async {
    if (_isControllingLed) return; // Prevent multiple simultaneous requests
    
    setState(() {
      _isControllingLed = true;
    });

    await _lightAnimationController.forward();
    
    try {
      // Send API request to control LED
      final success = await _ledController.toggleLed(!_isLightOn);
      
      if (success) {
        setState(() {
          _isLightOn = !_isLightOn;
        });
        
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(
                    _isLightOn ? Icons.lightbulb : Icons.lightbulb_outline,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(_isLightOn ? 'Light turned ON' : 'Light turned OFF'),
                ],
              ),
              backgroundColor: _isLightOn ? TColors.success : TColors.darkGrey,
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          );
        }
      } else {
        throw Exception('Failed to control LED');
      }
    } catch (e) {
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  Icons.error_outline,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text('Failed to control light: ${e.toString()}'),
              ],
            ),
            backgroundColor: TColors.error,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
      }
    } finally {
      setState(() {
        _isControllingLed = false;
      });
      await _lightAnimationController.reverse();
    }
  }

  void _toggleDoor() async {
    await _doorAnimationController.forward();
    setState(() {
      _isDoorOpen = !_isDoorOpen;
    });
    await _doorAnimationController.reverse();

    // Add your door control logic here
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              _isDoorOpen
                  ? Icons.door_front_door
                  : Icons.door_front_door_outlined,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(_isDoorOpen ? 'Door OPENED' : 'Door CLOSED'),
          ],
        ),
        backgroundColor: _isDoorOpen ? TColors.success : TColors.darkGrey,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildSensorDataCard(bool isDark, Color cardColor, Color textColor, Color subtitleColor, Color borderColor) {
    if (_isLoadingSensor) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black38 : TColors.shadowColor,
              blurRadius: 12,
              offset: const Offset(0, 4),
              spreadRadius: 0,
            ),
          ],
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Column(
          children: [
            CircularProgressIndicator(
              color: TColors.primary,
              strokeWidth: 3,
            ),
            const SizedBox(height: 12),
            Text(
              'Loading Sensor Data...',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: textColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (_sensorError != null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black38 : TColors.shadowColor,
              blurRadius: 12,
              offset: const Offset(0, 4),
              spreadRadius: 0,
            ),
          ],
          border: Border.all(color: TColors.error.withOpacity(0.3), width: 2),
        ),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 40,
              color: TColors.error,
            ),
            const SizedBox(height: 12),
            Text(
              'Sensor Error',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: TColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Unable to load sensor data',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: subtitleColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _refreshSensorData,
              icon: Icon(Icons.refresh, size: 18),
              label: Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: TColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_sensorData == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black38 : TColors.shadowColor,
              blurRadius: 12,
              offset: const Offset(0, 4),
              spreadRadius: 0,
            ),
          ],
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Column(
          children: [
            Icon(
              Icons.sensors_off,
              size: 40,
              color: subtitleColor,
            ),
            const SizedBox(height: 12),
            Text(
              'No Sensor Data',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: subtitleColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black38 : TColors.shadowColor,
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
        border: Border.all(
          color: _sensorData!.isAirConditioningOn 
              ? TColors.success.withOpacity(0.3) 
              : TColors.warning.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          // Header with refresh button and real-time indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Environmental Sensors',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: textColor,
                        fontSize: 18,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: TColors.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Live (1s)',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: TColors.success,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _refreshSensorData,
                icon: Icon(
                  Icons.refresh,
                  color: TColors.primary,
                  size: 20,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: TColors.primary.withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Temperature and Humidity Row
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.orange.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.thermostat,
                        size: 28,
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        child: Text(
                          '${_sensorData!.temperature.toStringAsFixed(1)}°C',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                            fontSize: 20,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Temperature',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: subtitleColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.blue.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.water_drop,
                        size: 28,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        child: Text(
                          '${_sensorData!.humidity.toStringAsFixed(1)}%',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                            fontSize: 20,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Humidity',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: subtitleColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Air Conditioning Status
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _sensorData!.isAirConditioningOn 
                  ? TColors.success.withOpacity(0.1)
                  : TColors.warning.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _sensorData!.isAirConditioningOn 
                    ? TColors.success.withOpacity(0.3)
                    : TColors.warning.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  _sensorData!.isAirConditioningOn 
                      ? Icons.ac_unit 
                      : Icons.ac_unit_outlined,
                  size: 32,
                  color: _sensorData!.isAirConditioningOn 
                      ? TColors.success 
                      : TColors.warning,
                ),
                const SizedBox(height: 8),
                Text(
                  _sensorData!.isAirConditioningOn 
                      ? 'Air Conditioning Working' 
                      : 'Air Conditioning Not Working',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _sensorData!.isAirConditioningOn 
                        ? TColors.success 
                        : TColors.warning,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _sensorData!.isAirConditioningOn 
                        ? TColors.success.withOpacity(0.2)
                        : TColors.warning.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Relay: ${_sensorData!.relay}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _sensorData!.isAirConditioningOn 
                          ? TColors.success 
                          : TColors.warning,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? TColors.dark : TColors.light;
    final cardColor = isDark ? TColors.darkContainer : Colors.white;
    final textColor = isDark ? Colors.white : TColors.textSecondary;
    final subtitleColor = isDark ? Colors.white70 : TColors.textDarkGrey;
    final borderColor = isDark ? TColors.darkBorder : TColors.lightBorder;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Smart Control',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        backgroundColor: TColors.primary,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Section
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      TColors.primary.withOpacity(0.08),
                      TColors.secondary.withOpacity(0.04),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: TColors.primary.withOpacity(0.15),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: TColors.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.settings_remote,
                        size: 40,
                        color: TColors.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Smart Control Panel',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: TColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Control your environment with precision monitoring',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: subtitleColor,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Sensor Data Card
              _buildSensorDataCard(isDark, cardColor, textColor, subtitleColor, borderColor),
              const SizedBox(height: 24),

              // Control Cards Section
              // Light Control Card
              AnimatedBuilder(
                animation: _lightScaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _lightScaleAnimation.value,
                    child: _buildProfessionalControlCard(
                      context: context,
                      title: 'Light Control',
                      subtitle: _isLightOn ? 'Currently ON' : 'Currently OFF',
                      icon: _isLightOn
                          ? Icons.lightbulb
                          : Icons.lightbulb_outline,
                      iconColor: _isLightOn
                          ? Colors.amber
                          : (isDark ? Colors.white54 : TColors.grey),
                      buttonText: _isLightOn ? 'Turn OFF' : 'Turn ON',
                      buttonColor: _isLightOn
                          ? TColors.warning
                          : TColors.primary,
                      onPressed: _toggleLight,
                      isActive: _isLightOn,
                      cardColor: cardColor,
                      textColor: textColor,
                      subtitleColor: subtitleColor,
                      borderColor: borderColor,
                      isDark: isDark,
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Door Control Card
              AnimatedBuilder(
                animation: _doorScaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _doorScaleAnimation.value,
                    child: _buildProfessionalControlCard(
                      context: context,
                      title: 'Door Control',
                      subtitle: _isDoorOpen
                          ? 'Currently OPEN'
                          : 'Currently CLOSED',
                      icon: _isDoorOpen
                          ? Icons.door_front_door
                          : Icons.door_front_door_outlined,
                      iconColor: _isDoorOpen
                          ? TColors.success
                          : (isDark ? Colors.white54 : TColors.grey),
                      buttonText: _isDoorOpen ? 'Close' : 'Open',
                      buttonColor: _isDoorOpen
                          ? TColors.error
                          : TColors.primary,
                      onPressed: _toggleDoor,
                      isActive: _isDoorOpen,
                      cardColor: cardColor,
                      textColor: textColor,
                      subtitleColor: subtitleColor,
                      borderColor: borderColor,
                      isDark: isDark,
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),

              // Status Footer
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark
                      ? TColors.darkContainer.withOpacity(0.4)
                      : TColors.lightContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor, width: 1),
                ),
                child: Column(
                  children: [
                    Text(
                      'System Status',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatusIndicator(
                          'Light',
                          _isLightOn,
                          Icons.lightbulb,
                          isDark,
                        ),
                        Container(width: 1, height: 32, color: borderColor),
                        _buildStatusIndicator(
                          'Door',
                          _isDoorOpen,
                          Icons.door_front_door,
                          isDark,
                        ),
                        Container(width: 1, height: 32, color: borderColor),
                        _buildStatusIndicator(
                          'AC',
                          _sensorData?.isAirConditioningOn ?? false,
                          Icons.ac_unit,
                          isDark,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfessionalControlCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required String buttonText,
    required Color buttonColor,
    required VoidCallback onPressed,
    required bool isActive,
    required Color cardColor,
    required Color textColor,
    required Color subtitleColor,
    required Color borderColor,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black38 : TColors.shadowColor,
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
        border: Border.all(
          color: isActive ? buttonColor.withOpacity(0.3) : borderColor,
          width: isActive ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: iconColor.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Icon(icon, size: 32, color: iconColor),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: textColor,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isActive
                            ? buttonColor.withOpacity(0.1)
                            : subtitleColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isActive
                              ? buttonColor.withOpacity(0.3)
                              : subtitleColor.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isActive ? buttonColor : subtitleColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: onPressed,
              style:
                  ElevatedButton.styleFrom(
                    backgroundColor: buttonColor,
                    foregroundColor: Colors.white,
                    elevation: isActive ? 8 : 4,
                    shadowColor: buttonColor.withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                  ).copyWith(
                    overlayColor: WidgetStateProperty.resolveWith<Color?>((
                      Set<WidgetState> states,
                    ) {
                      if (states.contains(WidgetState.pressed)) {
                        return Colors.white.withOpacity(0.2);
                      }
                      if (states.contains(WidgetState.hovered)) {
                        return Colors.white.withOpacity(0.1);
                      }
                      return null;
                    }),
                  ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isActive
                        ? Icons.power_settings_new
                        : Icons.power_settings_new_outlined,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    buttonText,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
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

  Widget _buildStatusIndicator(
    String label,
    bool isActive,
    IconData icon,
    bool isDark,
  ) {
    final activeColor = TColors.success;
    final inactiveColor = isDark ? Colors.white54 : TColors.grey;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (isActive ? activeColor : inactiveColor).withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: (isActive ? activeColor : inactiveColor).withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            size: 20,
            color: isActive ? activeColor : inactiveColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isActive ? activeColor : inactiveColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: isActive ? activeColor : inactiveColor,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}
