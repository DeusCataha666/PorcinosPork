import 'package:cloud_firestore/cloud_firestore.dart';

class Animal {
  String? id;
  String numeroSerial; // Número de serial de identificación del animal
  String raza;
  DateTime fechaNacimiento;
  double peso;
  String? imagenUrl;
  String sexo;
  String estado;
  DateTime fechaRegistro;
  String? observaciones;
  String? idCerdo; // ID único del cerdo (ej: #015)
  DateTime? ultimaAlimentacion; // Fecha y hora de la última alimentación

  Animal({
    this.id,
    required this.numeroSerial,
    required this.raza,
    required this.fechaNacimiento,
    required this.peso,
    this.imagenUrl,
    required this.sexo,
    required this.estado,
    required this.fechaRegistro,
    this.observaciones,
    this.idCerdo,
    this.ultimaAlimentacion,
  });

  Map<String, dynamic> toMap() {
    return {
      'numeroSerial': numeroSerial,
      'nombre': numeroSerial, // Mantener compatibilidad con datos antiguos
      'raza': raza,
      'fechaNacimiento': fechaNacimiento,
      'peso': peso,
      'imagenUrl': imagenUrl,
      'sexo': sexo,
      'estado': estado,
      'fechaRegistro': fechaRegistro,
      'observaciones': observaciones,
      'idCerdo': idCerdo,
      'ultimaAlimentacion': ultimaAlimentacion,
    };
  }

  factory Animal.fromMap(String id, Map<String, dynamic> map) {
    return Animal(
      id: id,
      numeroSerial: map['numeroSerial'] ?? map['nombre'] ?? '', // Compatibilidad con datos antiguos
      raza: map['raza'],
      fechaNacimiento: (map['fechaNacimiento'] as Timestamp).toDate(),
      peso: map['peso'].toDouble(),
      imagenUrl: map['imagenUrl'],
      sexo: map['sexo'],
      estado: map['estado'],
      fechaRegistro: (map['fechaRegistro'] as Timestamp).toDate(),
      observaciones: map['observaciones'],
      idCerdo: map['idCerdo'],
      ultimaAlimentacion: map['ultimaAlimentacion'] != null
          ? (map['ultimaAlimentacion'] as Timestamp).toDate()
          : null,
    );
  }
}