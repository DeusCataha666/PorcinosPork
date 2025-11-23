import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/animal.dart';

class PigInfoScreen extends StatelessWidget {
  final Animal animal;

  const PigInfoScreen({Key? key, required this.animal}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    final idCerdo = animal.idCerdo ?? '#${animal.id?.substring(0, 3) ?? '015'}';
    final edad = DateTime.now().difference(animal.fechaNacimiento).inDays;
    
    Color estadoColor;
    switch (animal.estado.toLowerCase()) {
      case 'saludable':
        estadoColor = Colors.green;
        break;
      case 'en tratamiento':
        estadoColor = Colors.orange;
        break;
      case 'enfermo':
        estadoColor = Colors.red;
        break;
      default:
        estadoColor = Colors.grey;
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isTablet ? 32 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Link de regreso
            TextButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, size: 16),
              label: const Text('← Volver al Dashboard'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue,
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Header con información del cerdo
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CERDO $idCerdo',
                        style: TextStyle(
                          fontSize: isTablet ? 36 : 28,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildInfoRow('Raza', animal.raza, isTablet: isTablet),
                      const SizedBox(height: 12),
                      _buildInfoRow('Edad', '$edad días', isTablet: isTablet),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        'Peso Actual',
                        '${animal.peso.toStringAsFixed(0)} kg',
                        isTablet: isTablet,
                        valueColor: Colors.green,
                        isBold: true,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            'Estado: ',
                            style: TextStyle(fontSize: isTablet ? 16 : 14),
                          ),
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: estadoColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            animal.estado,
                            style: TextStyle(
                              color: estadoColor,
                              fontWeight: FontWeight.w600,
                              fontSize: isTablet ? 16 : 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        'Última revisión',
                        'Hoy, ${DateFormat('HH:mm').format(DateTime.now())}',
                        isTablet: isTablet,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 40),
            
            // Gráfico de evolución
            Container(
              padding: EdgeInsets.all(isTablet ? 24 : 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'EVOLUCIÓN DE PESO VS. CONSUMO',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '(Últimos 15 días)',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildChart(isTablet: isTablet),
                  const SizedBox(height: 20),
                  _buildChartLegend(),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Tarjetas de acción
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 600) {
                  return Column(
                    children: [
                      _buildActionCard(
                        icon: Icons.monitor_weight,
                        iconColor: Colors.blue,
                        title: 'REGISTRAR PESO',
                        onTap: () => _showRegisterWeightDialog(context),
                      ),
                      const SizedBox(height: 15),
                      _buildActionCard(
                        icon: Icons.eco,
                        iconColor: Colors.green,
                        title: 'REGISTRAR ALIMENTO',
                        onTap: () => _showRegisterFoodDialog(context),
                      ),
                      const SizedBox(height: 15),
                      _buildActionCard(
                        icon: Icons.mic,
                        iconColor: Colors.white,
                        title: 'REGISTRO POR VOZ',
                        backgroundColor: const Color(0xFF2196F3),
                        textColor: Colors.white,
                        onTap: () => _showVoiceRegisterDialog(context),
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(
                      child: _buildActionCard(
                        icon: Icons.monitor_weight,
                        iconColor: Colors.blue,
                        title: 'REGISTRAR PESO',
                        onTap: () => _showRegisterWeightDialog(context),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildActionCard(
                        icon: Icons.eco,
                        iconColor: Colors.green,
                        title: 'REGISTRAR ALIMENTO',
                        onTap: () => _showRegisterFoodDialog(context),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildActionCard(
                        icon: Icons.mic,
                        iconColor: Colors.white,
                        title: 'REGISTRO POR VOZ',
                        backgroundColor: const Color(0xFF2196F3),
                        textColor: Colors.white,
                        onTap: () => _showVoiceRegisterDialog(context),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    required bool isTablet,
    Color? valueColor,
    bool isBold = false,
  }) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: isTablet ? 16 : 14,
            color: Colors.grey[700],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 16 : 14,
            color: valueColor ?? const Color(0xFF1A1A1A),
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildChart({required bool isTablet}) {
    final chartHeight = isTablet ? 300.0 : 250.0;
    
    return Container(
      height: chartHeight,
      padding: const EdgeInsets.all(16),
      child: CustomPaint(
        painter: ChartPainter(),
        child: Container(),
      ),
    );
  }

  Widget _buildChartLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem(Colors.green, 'Alimento (kg)'),
        const SizedBox(width: 30),
        _buildLegendItem(Colors.blue, 'Peso (kg)'),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: label.contains('Peso') ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: label.contains('Peso') ? null : BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
    Color? backgroundColor,
    Color? textColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 40),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor ?? const Color(0xFF1A1A1A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRegisterWeightDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Registrar Peso'),
        content: const Text('Funcionalidad de registro de peso próximamente disponible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showRegisterFoodDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Registrar Alimento'),
        content: const Text('Funcionalidad de registro de alimento próximamente disponible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showVoiceRegisterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Registro por Voz'),
        content: const Text('Funcionalidad de registro por voz próximamente disponible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class ChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..strokeWidth = 2;

    final barWidth = size.width / 15;
    final maxFood = 3.0;
    final maxWeight = 100.0;
    
    final foodData = [2.0, 2.1, 2.2, 2.3, 2.4, 2.5, 2.4, 2.6, 2.5, 2.7, 2.6, 2.8, 2.7, 2.9, 2.8];
    final weightData = [70.0, 71.0, 72.0, 73.0, 74.0, 75.0, 76.0, 77.0, 78.0, 79.0, 80.0, 81.0, 82.0, 83.0, 84.0];

    // Barras de alimento
    paint.color = Colors.green;
    paint.style = PaintingStyle.fill;
    for (int i = 0; i < foodData.length; i++) {
      final barHeight = (foodData[i] / maxFood) * size.height * 0.4;
      final x = (i * barWidth) + (barWidth * 0.2);
      final y = size.height - barHeight;
      canvas.drawRect(
        Rect.fromLTWH(x, y, barWidth * 0.6, barHeight),
        paint,
      );
    }

    // Línea de peso
    paint.color = Colors.blue;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 3;
    final path = Path();
    for (int i = 0; i < weightData.length; i++) {
      final x = (i * barWidth) + (barWidth * 0.5);
      final y = size.height - ((weightData[i] / maxWeight) * size.height * 0.8) - 20;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      paint.style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), 4, paint);
      paint.style = PaintingStyle.stroke;
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
