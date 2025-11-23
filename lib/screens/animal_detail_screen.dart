import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/animal.dart';
import '../services/firestore_service.dart';

class AnimalDetailScreen extends StatefulWidget {
  final Animal? animal;

  const AnimalDetailScreen({Key? key, this.animal}) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _AnimalDetailScreenState createState() => _AnimalDetailScreenState();
}

class _AnimalDetailScreenState extends State<AnimalDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _numeroSerialController = TextEditingController();
  final _razaController = TextEditingController();
  final _pesoController = TextEditingController();
  final _observacionesController = TextEditingController();

  DateTime _fechaNacimiento = DateTime.now();
  String _sexo = 'Macho';
  String _estado = 'Saludable';
  File? _imagenSeleccionada;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.animal != null) {
      _cargarDatosAnimal();
    }
  }

  void _cargarDatosAnimal() {
    final animal = widget.animal!;
    _numeroSerialController.text = animal.numeroSerial;
    _razaController.text = animal.raza;
    _pesoController.text = animal.peso.toString();
    _fechaNacimiento = animal.fechaNacimiento;
    _sexo = animal.sexo;
    _estado = animal.estado;
    _observacionesController.text = animal.observaciones ?? '';
  }

  Future<void> _seleccionarImagen() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imagenSeleccionada = File(pickedFile.path);
      });
    }
  }

  Future<void> _seleccionarFecha() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaNacimiento,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _fechaNacimiento) {
      setState(() {
        _fechaNacimiento = picked;
      });
    }
  }

  Future<void> _guardarAnimal() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final animal = Animal(
        id: widget.animal?.id,
        numeroSerial: _numeroSerialController.text,
        raza: _razaController.text,
        fechaNacimiento: _fechaNacimiento,
        peso: double.parse(_pesoController.text),
        sexo: _sexo,
        estado: _estado,
        fechaRegistro: widget.animal?.fechaRegistro ?? DateTime.now(),
        observaciones: _observacionesController.text.isEmpty
            ? null
            : _observacionesController.text,
      );

      final firestoreService =
          Provider.of<FirestoreService>(context, listen: false);

      if (widget.animal == null) {
        await firestoreService.agregarAnimal(animal);
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Animal registrado exitosamente')),
        );
      } else {
        await firestoreService.actualizarAnimal(animal);
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Animal actualizado exitosamente')),
        );
      }

      // ignore: use_build_context_synchronously
      Navigator.pop(context);
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF2196F3),
        title: Text(
          widget.animal == null ? 'Registrar Animal' : 'Editar Animal',
          style: const TextStyle(color: Colors.white),
        ),
        actions: widget.animal != null
            ? [
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.white),
                  onPressed: _eliminarAnimal,
                ),
              ]
            : null,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(isTablet ? 32 : 16),
              child: Form(
                key: _formKey,
                child: isTablet
                    ? _buildTabletLayout()
                    : _buildMobileLayout(),
              ),
            ),
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
                    // Sección de imagen
                    GestureDetector(
                      onTap: _seleccionarImagen,
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: const Color(0xFF1E1E1E),
                        child: _imagenSeleccionada != null
                            ? ClipOval(
                                child: Image.file(
                                  _imagenSeleccionada!,
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : widget.animal?.imagenUrl != null
                                ? ClipOval(
                                    child: Image.network(
                                      widget.animal!.imagenUrl!,
                                      width: 120,
                                      height: 120,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : const Icon(
                                    Icons.add_a_photo,
                                    color: Colors.grey,
                                    size: 40,
                                  ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Campo Número de Serial
                    _buildTextField(
                      controller: _numeroSerialController,
                      label: 'Número de Serial de Identificación',
                      icon: Icons.qr_code,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa el número de serial';
                        }
                        return null;
                      },
                    ),

                    // Campo Raza
                    _buildTextField(
                      controller: _razaController,
                      label: 'Raza',
                      icon: Icons.category,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa la raza';
                        }
                        return null;
                      },
                    ),

                    // Campo Peso
                    _buildTextField(
                      controller: _pesoController,
                      label: 'Peso (kg)',
                      icon: Icons.monitor_weight,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa el peso';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Por favor ingresa un peso válido';
                        }
                        return null;
                      },
                    ),

                    // Selector de Fecha de Nacimiento
                    _buildDateField(),

                    // Selector de Sexo
                    _buildDropdownField(
                      value: _sexo,
                      items: ['Macho', 'Hembra'],
                      label: 'Sexo',
                      icon: Icons.face,
                      onChanged: (value) {
                        setState(() {
                          _sexo = value!;
                        });
                      },
                    ),

                    // Selector de Estado
                    _buildDropdownField(
                      value: _estado,
                      items: ['Saludable', 'En tratamiento', 'Enfermo'],
                      label: 'Estado de salud',
                      icon: Icons.health_and_safety,
                      onChanged: (value) {
                        setState(() {
                          _estado = value!;
                        });
                      },
                    ),

                    // Campo Observaciones
                    _buildTextField(
                      controller: _observacionesController,
                      label: 'Observaciones',
                      icon: Icons.note,
                      maxLines: 3,
                    ),

                    const SizedBox(height: 32),

                    // Botón Guardar
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2196F3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _guardarAnimal,
                        child: Text(
                          widget.animal == null ? 'REGISTRAR' : 'ACTUALIZAR',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
      ],
    );
  }

  Widget _buildTabletLayout() {
    return Column(
      children: [
        // Sección de imagen centrada
        Center(
          child: GestureDetector(
            onTap: _seleccionarImagen,
            child: CircleAvatar(
              radius: 80,
              backgroundColor: Colors.white,
              child: _imagenSeleccionada != null
                  ? ClipOval(
                      child: Image.file(
                        _imagenSeleccionada!,
                        width: 160,
                        height: 160,
                        fit: BoxFit.cover,
                      ),
                    )
                  : widget.animal?.imagenUrl != null
                      ? ClipOval(
                          child: Image.network(
                            widget.animal!.imagenUrl!,
                            width: 160,
                            height: 160,
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Icon(
                          Icons.add_a_photo,
                          color: Colors.grey,
                          size: 50,
                        ),
            ),
          ),
        ),
        const SizedBox(height: 32),
        
        // Layout de dos columnas para tabletas
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  _buildTextField(
                    controller: _numeroSerialController,
                    label: 'Número de Serial de Identificación',
                    icon: Icons.qr_code,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingresa el número de serial';
                      }
                      return null;
                    },
                    isTablet: true,
                  ),
                  _buildTextField(
                    controller: _razaController,
                    label: 'Raza',
                    icon: Icons.category,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingresa la raza';
                      }
                      return null;
                    },
                    isTablet: true,
                  ),
                  _buildTextField(
                    controller: _pesoController,
                    label: 'Peso (kg)',
                    icon: Icons.monitor_weight,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingresa el peso';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Por favor ingresa un peso válido';
                      }
                      return null;
                    },
                    isTablet: true,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                children: [
                  _buildDateField(isTablet: true),
                  _buildDropdownField(
                    value: _sexo,
                    items: ['Macho', 'Hembra'],
                    label: 'Sexo',
                    icon: Icons.face,
                    onChanged: (value) {
                      setState(() {
                        _sexo = value!;
                      });
                    },
                    isTablet: true,
                  ),
                  _buildDropdownField(
                    value: _estado,
                    items: ['Saludable', 'En tratamiento', 'Enfermo'],
                    label: 'Estado de salud',
                    icon: Icons.health_and_safety,
                    onChanged: (value) {
                      setState(() {
                        _estado = value!;
                      });
                    },
                    isTablet: true,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _buildTextField(
          controller: _observacionesController,
          label: 'Observaciones',
          icon: Icons.note,
          maxLines: 3,
          isTablet: true,
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: 400,
          height: 56,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2196F3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _guardarAnimal,
            child: Text(
              widget.animal == null ? 'REGISTRAR' : 'ACTUALIZAR',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
    bool isTablet = false,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: isTablet ? 20 : 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: TextStyle(
          color: Colors.black87,
          fontSize: isTablet ? 16 : 14,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: Colors.grey[600],
            fontSize: isTablet ? 15 : 14,
          ),
          prefixIcon: Icon(icon, color: Colors.grey[600], size: isTablet ? 24 : 20),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2196F3), width: 2),
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: isTablet ? 20 : 16,
            vertical: isTablet ? 18 : 16,
          ),
        ),
        validator: validator,
      ),
    );
  }

  Widget _buildDateField({bool isTablet = false}) {
    return Container(
      margin: EdgeInsets.only(bottom: isTablet ? 20 : 16),
      child: InkWell(
        onTap: _seleccionarFecha,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: 'Fecha de Nacimiento',
            labelStyle: TextStyle(
              color: Colors.grey[600],
              fontSize: isTablet ? 15 : 14,
            ),
            prefixIcon: Icon(
              Icons.calendar_today,
              color: Colors.grey[600],
              size: isTablet ? 24 : 20,
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF2196F3), width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: isTablet ? 20 : 16,
              vertical: isTablet ? 18 : 16,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('dd/MM/yyyy').format(_fechaNacimiento),
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: isTablet ? 16 : 14,
                ),
              ),
              Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String value,
    required List<String> items,
    required String label,
    required IconData icon,
    required Function(String?) onChanged,
    bool isTablet = false,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: isTablet ? 20 : 16),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        items: items.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value,
              style: TextStyle(
                color: Colors.black87,
                fontSize: isTablet ? 16 : 14,
              ),
            ),
          );
        }).toList(),
        onChanged: onChanged,
        dropdownColor: Colors.white,
        style: TextStyle(
          color: Colors.black87,
          fontSize: isTablet ? 16 : 14,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: Colors.grey[600],
            fontSize: isTablet ? 15 : 14,
          ),
          prefixIcon: Icon(icon, color: Colors.grey[600], size: isTablet ? 24 : 20),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2196F3), width: 2),
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: isTablet ? 20 : 16,
            vertical: isTablet ? 18 : 16,
          ),
        ),
        icon: Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
      ),
    );
  }

  Future<void> _eliminarAnimal() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          'Eliminar Animal',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          '¿Estás seguro de que quieres eliminar este animal? Esta acción no se puede deshacer.',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _isLoading = true;
      });

      try {
        final firestoreService =
            // ignore: use_build_context_synchronously
            Provider.of<FirestoreService>(context, listen: false);
        await firestoreService.eliminarAnimal(widget.animal!.id!);
        
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Animal eliminado exitosamente')),
        );
        
        // ignore: use_build_context_synchronously
        Navigator.pop(context);
      } catch (e) {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al eliminar: $e')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _numeroSerialController.dispose();
    _razaController.dispose();
    _pesoController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }
}