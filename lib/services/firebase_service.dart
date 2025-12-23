import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/note.dart';

class FirebaseService {
  final CollectionReference notesRef = FirebaseFirestore.instance.collection(
    'notes',
  );

  Future<void> addNote(Note note) async {
    await notesRef.add(note.toMap());
  }

  Future<void> updateNote(Note note) async {
    await notesRef.doc(note.id).update(note.toMap());
  }

  Future<void> deleteNote(String id) async {
    await notesRef.doc(id).delete();
  }

  Stream<List<Note>> notesStream() {
    return notesRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) =>
                    Note.fromMap(doc.id, doc.data() as Map<String, dynamic>),
              )
              .toList(),
        );
  }
}
