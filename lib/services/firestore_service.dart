import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/animal.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Crear un nuevo animal
  Future<void> agregarAnimal(Animal animal) async {
    try {
      await _firestore.collection('animales').add(animal.toMap());
    } catch (e) {
      throw Exception('Error al agregar animal: $e');
    }
  }

  // Obtener todos los animales
  Stream<List<Animal>> obtenerAnimales() {
    return _firestore
        .collection('animales')
        .orderBy('fechaRegistro', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Animal.fromMap(doc.id, doc.data()))
            .toList());
  }

  // Obtener un animal por ID
  Future<Animal?> obtenerAnimalPorId(String id) async {
    try {
      final doc = await _firestore.collection('animales').doc(id).get();
      if (doc.exists) {
        return Animal.fromMap(doc.id, doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Error al obtener animal: $e');
    }
  }

  // Actualizar un animal
  Future<void> actualizarAnimal(Animal animal) async {
    try {
      await _firestore
          .collection('animales')
          .doc(animal.id)
          .update(animal.toMap());
    } catch (e) {
      throw Exception('Error al actualizar animal: $e');
    }
  }

  // Eliminar un animal
  Future<void> eliminarAnimal(String id) async {
    try {
      await _firestore.collection('animales').doc(id).delete();
    } catch (e) {
      throw Exception('Error al eliminar animal: $e');
    }
  }
}