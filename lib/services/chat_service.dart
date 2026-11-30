import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  ChatService._();
  static final instance = ChatService._();

  final _db = FirebaseFirestore.instance;
  String get myId => FirebaseAuth.instance.currentUser!.uid;

  String _chatId(String a, String b) {
    final ids = [a, b]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> chats() {
    return _db.collection('chats')
        .where('members', arrayContains: myId)
        .snapshots();
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> findUsers(
      String name) async {
    final key = name.trim().toLowerCase();
    if (key.isEmpty) return [];
    final result = await _db.collection('users')
        .where('username', isEqualTo: key).limit(10).get();
    return result.docs.where((d) => d.id != myId).toList();
  }

  Future<String> openChat(String otherId) async {
    final id = _chatId(myId, otherId);
    final ref = _db.collection('chats').doc(id);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({
        'members': [myId, otherId],
        'createdAt': FieldValue.serverTimestamp(),
        'lastMessage': '',
        'lastMessageAt': FieldValue.serverTimestamp(),
      });
    }
    return id;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> messages(String chatId) {
    return _db.collection('chats').doc(chatId).collection('messages')
        .orderBy('createdAt', descending: false).snapshots();
  }

  Future<void> sendMessage(String chatId, String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final chat = _db.collection('chats').doc(chatId);
    await chat.collection('messages').add({
      'text': clean,
      'senderId': myId,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await chat.update({
      'lastMessage': clean,
      'lastMessageAt': FieldValue.serverTimestamp(),
    });
  }
}
