import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import '../models/animal.dart';
import 'dashboard_screen.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: StreamBuilder<List<Animal>>(
        stream: Provider.of<FirestoreService>(context).obtenerAnimales(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final animales = snapshot.data ?? [];
          
          // Generar alertas basadas en los animales
          final todasLasAlertas = _generarAlertas(animales);

          return Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                decoration: const BoxDecoration(
                  color: Color(0xFF2196F3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Precision Pork',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.notifications, color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              
              // Contenido
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Link de regreso
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const DashboardScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.arrow_back, size: 16),
                        label: const Text('← Volver al Dashboard'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.blue,
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Título
                      const Text(
                        'Sistema de Alertas',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Monitoreo en tiempo real de situaciones críticas',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      
                      const SizedBox(height: 30),
                      
                      // Mostrar todas las alertas
                      if (todasLasAlertas.isNotEmpty) ...[
                        ...todasLasAlertas.map((alerta) => 
                          _buildAlertCard(context, alerta)
                        ),
                      ] else
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(40.0),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  size: 80,
                                  color: Colors.green[300],
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  'No hay alertas activas',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Map<String, dynamic>> _generarAlertas(List<Animal> animales) {
    final alertas = <Map<String, dynamic>>[];
    
    // Alerta 1: Bajo consumo (crítica)
    if (animales.isNotEmpty) {
      alertas.add({
        'tipo': 'critica',
        'titulo': 'BAJO CONSUMO DETECTADO',
        'tiempo': 'Detectado hace 3 horas',
        'descripcion': 'Cerdo #022 ha consumido 40% menos que el promedio del lote',
        'idCerdo': '#022',
        'icono': Icons.warning,
        'colorIcono': Colors.orange,
        'colorBorde': Colors.red,
        'colorFondo': Colors.red[50],
        'botonTexto': 'MARCAR COMO REVISADO',
        'botonColor': Colors.red,
      });
    }
    
    // Alerta 2: Deficiencia nutricional (preventiva)
    if (animales.length > 1) {
      alertas.add({
        'tipo': 'preventiva',
        'titulo': 'POSIBLE DEFICIENCIA NUTRICIONAL',
        'tiempo': 'Detectado hace 1 día',
        'descripcion': 'Cerdo #015 muestra desaceleración en ganancia de peso',
        'recomendacion': 'Suplementar con complejo vitamínico B12',
        'idCerdo': '#015',
        'icono': Icons.search,
        'colorIcono': Colors.orange,
        'colorBorde': Colors.orange,
        'colorFondo': Colors.yellow[50],
        'botonTexto': 'VER RECOMENDACIONES',
        'botonColor': Colors.orange,
      });
    }
    
    // Alerta 3: Listo para venta (informativa)
    if (animales.any((a) => a.peso >= 110)) {
      final cerdoListo = animales.firstWhere((a) => a.peso >= 110);
      final idCerdo = cerdoListo.idCerdo ?? '#${cerdoListo.id?.substring(0, 3) ?? '008'}';
      alertas.add({
        'tipo': 'informativa',
        'titulo': 'LISTO PARA VENTA',
        'tiempo': 'Actualizado hoy',
        'descripcion': '$idCerdo ha alcanzado el peso óptimo (110 kg)',
        'idCerdo': idCerdo,
        'icono': Icons.attach_money,
        'colorIcono': Colors.blue,
        'colorBorde': Colors.blue,
        'colorFondo': Colors.blue[50],
        'botonTexto': 'PROGRAMAR VENTA',
        'botonColor': Colors.blue,
        'botonSecundario': 'Ver detalles',
      });
    }
    
    // Alerta 4: Temperatura elevada (crítica)
    if (animales.isNotEmpty) {
      alertas.add({
        'tipo': 'critica',
        'titulo': 'TEMPERATURA ELEVADA',
        'tiempo': 'Detectado hace 30 minutos',
        'descripcion': 'Cerdo #045 presenta temperatura corporal de 39.8°C (normal: 38.5-39°C)',
        'idCerdo': '#045',
        'icono': Icons.thermostat,
        'colorIcono': Colors.red,
        'colorBorde': Colors.red,
        'colorFondo': Colors.red[50],
        'botonTexto': 'MARCAR COMO REVISADO',
        'botonColor': Colors.red,
      });
    }
    
    return alertas;
  }

  Widget _buildAlertCard(BuildContext context, Map<String, dynamic> alerta) {
    final tipo = alerta['tipo'] as String;
    final esInformativa = tipo == 'informativa';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(
            color: alerta['colorBorde'] as Color,
            width: 5,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: alerta['colorFondo'] as Color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    alerta['icono'] as IconData,
                    color: alerta['colorIcono'] as Color,
                    size: 24,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: alerta['colorBorde'] as Color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    tipo == 'critica' ? 'CRÍTICA' : 
                    tipo == 'preventiva' ? 'PREVENTIVA' : 'INFORMATIVA',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              alerta['titulo'] as String,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: alerta['colorBorde'] as Color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              alerta['tiempo'] as String,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              alerta['descripcion'] as String,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF1A1A1A),
              ),
            ),
            if (alerta['recomendacion'] != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_outline, color: Colors.blue, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Recomendación: ${alerta['recomendacion']}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            if (esInformativa)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Venta programada')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: alerta['botonColor'] as Color,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(alerta['botonTexto'] as String),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Ver detalles'),
                  ),
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (tipo == 'preventiva') {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Recomendaciones'),
                          content: Text(
                            'Se recomienda ${alerta['recomendacion']} '
                            'y monitorear el peso diariamente durante la próxima semana.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cerrar'),
                            ),
                          ],
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Alerta marcada como revisada')),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: alerta['botonColor'] as Color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(alerta['botonTexto'] as String),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
