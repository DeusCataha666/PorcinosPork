import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/animal.dart';
import '../services/firestore_service.dart';
import 'animal_detail_screen.dart';
import 'alerts_screen.dart';
import 'pig_info_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      drawer: Drawer(
        child: _buildDrawerContent(context),
      ),
      body: StreamBuilder<List<Animal>>(
        stream: Provider.of<FirestoreService>(context).obtenerAnimales(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final animales = snapshot.data ?? [];
          
          // Calcular métricas
          final totalCerdos = animales.length;
          final alertasActivas = animales.where((a) => 
            a.estado == 'Enfermo' || a.estado == 'En tratamiento'
          ).length;
          final enRiesgo = animales.where((a) => 
            a.estado == 'En tratamiento'
          ).length;
          
          // Calcular conversión alimenticia (simulado)
          final conversionAlimenticia = totalCerdos > 0 ? 3.2 : 0.0;

          return Column(
            children: [
              // Header azul
              _buildHeader(context),
              
              // Contenido scrollable
              Expanded(
                child: SingleChildScrollView(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isTablet = constraints.maxWidth > 600;
                      final padding = isTablet ? 32.0 : 20.0;
                      
                      return Padding(
                        padding: EdgeInsets.all(padding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Título de sección
                            Text(
                              'Visión General de la Granja',
                              style: TextStyle(
                                fontSize: isTablet ? 32 : 24,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF1A1A1A),
                              ),
                            ),
                            SizedBox(height: isTablet ? 30 : 20),
                            
                            // Grid de métricas optimizado para tabletas
                            _buildMetricsGrid(
                              totalCerdos: totalCerdos,
                              conversionAlimenticia: conversionAlimenticia,
                              alertasActivas: alertasActivas,
                              enRiesgo: enRiesgo,
                              isTablet: isTablet,
                            ),
                        
                            SizedBox(height: isTablet ? 40 : 30),
                            
                            // Barra de búsqueda
                            _buildSearchBar(isTablet: isTablet),
                            
                            SizedBox(height: isTablet ? 30 : 20),
                            
                            // Tabla de cerdos
                            _buildPigsTable(context, animales, isTablet: isTablet),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AnimalDetailScreen(),
            ),
          );
        },
        backgroundColor: Colors.green,
        icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
        label: const Text(
          'ESCANEAR CERDO',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: const BoxDecoration(
        color: Color(0xFF2196F3), // Azul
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
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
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
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AlertsScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar({required bool isTablet}) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 20 : 15,
        vertical: isTablet ? 4 : 0,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        style: TextStyle(fontSize: isTablet ? 16 : 14),
        decoration: InputDecoration(
          hintText: 'Buscar por ID del cerdo...',
          border: InputBorder.none,
          prefixIcon: Icon(
            Icons.search,
            color: Colors.grey,
            size: isTablet ? 28 : 24,
          ),
          contentPadding: EdgeInsets.symmetric(
            vertical: isTablet ? 16 : 12,
          ),
        ),
      ),
    );
  }

  Widget _buildMetricsGrid({
    required int totalCerdos,
    required double conversionAlimenticia,
    required int alertasActivas,
    required int enRiesgo,
    required bool isTablet,
  }) {
    if (isTablet) {
      // Grid 2x2 para tabletas
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  title: 'TOTAL DE CERDOS',
                  value: totalCerdos.toString(),
                  subtitle: '',
                  icon: Icons.pets,
                  iconColor: Colors.pink,
                  valueColor: Colors.green,
                  isTablet: true,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildMetricCard(
                  title: 'CONVERSIÓN ALIMENTICIA',
                  value: conversionAlimenticia.toStringAsFixed(1),
                  subtitle: 'kg alimento/kg peso',
                  icon: Icons.balance,
                  iconColor: Colors.amber,
                  valueColor: Colors.blue,
                  isTablet: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  title: 'ALERTAS ACTIVAS',
                  value: alertasActivas.toString(),
                  subtitle: '',
                  icon: Icons.warning,
                  iconColor: Colors.yellow,
                  valueColor: Colors.red,
                  isTablet: true,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildMetricCard(
                  title: 'EN RIESGO',
                  value: enRiesgo.toString(),
                  subtitle: 'cerdos',
                  icon: Icons.error_outline,
                  iconColor: Colors.red,
                  valueColor: Colors.orange,
                  isTablet: true,
                ),
              ),
            ],
          ),
        ],
      );
    }
    
    // Para móviles, usar columnas
    return Column(
      children: [
        _buildMetricCard(
          title: 'TOTAL DE CERDOS',
          value: totalCerdos.toString(),
          subtitle: '',
          icon: Icons.pets,
          iconColor: Colors.pink,
          valueColor: Colors.green,
          isTablet: false,
        ),
        const SizedBox(height: 15),
        _buildMetricCard(
          title: 'CONVERSIÓN ALIMENTICIA',
          value: conversionAlimenticia.toStringAsFixed(1),
          subtitle: 'kg alimento/kg peso',
          icon: Icons.balance,
          iconColor: Colors.amber,
          valueColor: Colors.blue,
          isTablet: false,
        ),
        const SizedBox(height: 15),
        _buildMetricCard(
          title: 'ALERTAS ACTIVAS',
          value: alertasActivas.toString(),
          subtitle: '',
          icon: Icons.warning,
          iconColor: Colors.yellow,
          valueColor: Colors.red,
          isTablet: false,
        ),
        const SizedBox(height: 15),
        _buildMetricCard(
          title: 'EN RIESGO',
          value: enRiesgo.toString(),
          subtitle: 'cerdos',
          icon: Icons.error_outline,
          iconColor: Colors.red,
          valueColor: Colors.orange,
          isTablet: false,
        ),
      ],
    );
  }


  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color valueColor,
    required bool isTablet,
  }) {
    return Container(
      padding: EdgeInsets.all(isTablet ? 24 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: isTablet ? 13 : 11,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: EdgeInsets.all(isTablet ? 10 : 6),
                decoration: BoxDecoration(
                  // ignore: deprecated_member_use
                  color: iconColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: isTablet ? 28 : 20),
              ),
            ],
          ),
          SizedBox(height: isTablet ? 15 : 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: isTablet ? 40 : 28,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ),
          if (subtitle.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: isTablet ? 8 : 4),
              child: Text(
                subtitle,
                style: TextStyle(
                  fontSize: isTablet ? 13 : 11,
                  color: Colors.grey,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPigsTable(BuildContext context, List<Animal> animales, {required bool isTablet}) {
    if (animales.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text(
            'No hay cerdos registrados',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Encabezados de tabla
          Container(
            padding: EdgeInsets.all(isTablet ? 20 : 15),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'ID CERDO',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isTablet ? 14 : 12,
                      color: Colors.grey,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'PESO ACTUAL',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isTablet ? 14 : 12,
                      color: Colors.grey,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'ESTADO',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isTablet ? 14 : 12,
                      color: Colors.grey,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'ÚLTIMA ALIMENTACIÓN',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isTablet ? 14 : 12,
                      color: Colors.grey,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'ACCIONES',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isTablet ? 14 : 12,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Filas de datos
          ...animales.take(10).map((animal) => _buildTableRow(context, animal, isTablet: isTablet)),
        ],
      ),
    );
  }

  Widget _buildTableRow(BuildContext context, Animal animal, {required bool isTablet}) {
    final idCerdo = animal.idCerdo ?? '#${animal.id?.substring(0, 3) ?? '000'}';
    final ultimaAlimentacion = animal.ultimaAlimentacion ?? animal.fechaRegistro;
    final tiempoTranscurrido = _getTimeAgo(ultimaAlimentacion);
    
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

    return Container(
      padding: EdgeInsets.all(isTablet ? 18 : 15),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              idCerdo,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: isTablet ? 16 : 14,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${animal.peso.toStringAsFixed(0)} kg',
              style: TextStyle(fontSize: isTablet ? 16 : 14),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  width: isTablet ? 14 : 12,
                  height: isTablet ? 14 : 12,
                  decoration: BoxDecoration(
                    color: estadoColor,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: isTablet ? 10 : 8),
                Flexible(
                  child: Text(
                    animal.estado,
                    style: TextStyle(fontSize: isTablet ? 16 : 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              tiempoTranscurrido,
              style: TextStyle(
                fontSize: isTablet ? 16 : 14,
                color: Colors.grey,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PigInfoScreen(animal: animal),
                  ),
                );
              },
              icon: Icon(Icons.visibility, size: isTablet ? 20 : 16),
              label: Text(
                'Ver Detalles',
                style: TextStyle(fontSize: isTablet ? 14 : 12),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 16 : 12,
                  vertical: isTablet ? 12 : 8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return 'Hace ${difference.inDays} día${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return 'Hace ${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return 'Hace ${difference.inMinutes}m';
    } else {
      return 'Hace un momento';
    }
  }

  Widget _buildDrawerContent(BuildContext context) {
    return Column(
        children: [
          // Header del drawer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: const BoxDecoration(
              color: Color(0xFF2196F3),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Precision Pork',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Sistema de Gestión',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          // Menú
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  context,
                  icon: Icons.dashboard,
                  title: 'Dashboard',
                  onTap: () => Navigator.pop(context),
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.warning,
                  title: 'Alertas',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AlertsScreen()),
                    );
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.bar_chart,
                  title: 'Reportes',
                  onTap: () => Navigator.pop(context),
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.settings,
                  title: 'Configuración',
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          // Footer del drawer
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Usuario: Admin',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Última sesión: Hoy',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[700]),
      title: Text(
        title,
        style: TextStyle(color: Colors.grey[800]),
      ),
      onTap: onTap,
    );
  }
}
