import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  bool _searching = false;
  bool _loading = false;
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _results = [];
  String? _searchError;

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  Future<void> _find() async {
    setState(() { _loading = true; _searchError = null; _results = []; });
    try {
      _results = await ChatService.instance.findUsers(_search.text);
      if (_results.isEmpty) _searchError = 'Пользователь не найден. Пока поиск работает по точному имени.';
    } catch (e) { _searchError = e.toString(); }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _openUser(QueryDocumentSnapshot<Map<String, dynamic>> user) async {
    final chatId = await ChatService.instance.openChat(user.id);
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(
      chatId: chatId, title: user.data()['displayName'] ?? 'Пользователь',
    )));
  }

  Future<void> _openExisting(QueryDocumentSnapshot<Map<String, dynamic>> chat) async {
    final members = List<String>.from(chat.data()['members'] ?? []);
    final other = members.firstWhere((id) => id != ChatService.instance.myId, orElse: () => '');
    if (other.isEmpty) return;
    final profile = await FirebaseFirestore.instance.collection('users').doc(other).get();
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(
      chatId: chat.id, title: profile.data()?['displayName'] ?? 'Пользователь',
    )));
  }

  @override
  Widget build(BuildContext context) {
    final name = AuthService.instance.user?.displayName ?? 'друг';
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Container(width: 36, height: 36,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(colors: [Color(0xFFFF8DBB), Color(0xFF9A78EF)])),
            child: const Icon(Icons.favorite, color: Colors.white, size: 21)),
          const SizedBox(width: 10),
          const Text('Heartgram', style: TextStyle(fontWeight: FontWeight.w900,
            color: Color(0xFFE94F91), letterSpacing: -.5)),
        ]),
        actions: [IconButton(
          tooltip: 'Выйти', onPressed: AuthService.instance.logout,
          icon: const Icon(Icons.logout_rounded))],
      ),
      body: SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Привет, $name 👋', style: const TextStyle(
            fontSize: 25, fontWeight: FontWeight.w800, color: Color(0xFF302333))),
          const SizedBox(height: 5),
          const Text('Твои близкие всегда на связи',
            style: TextStyle(color: Color(0xFF988B98))),
          const SizedBox(height: 20),
          TextField(controller: _search,
            decoration: InputDecoration(
              hintText: 'Найти человека по имени',
              prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFE94F91)),
              suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward_rounded),
                onPressed: _find),
            ),
            onSubmitted: (_) => _find()),
          if (_loading) const LinearProgressIndicator(),
          if (_searchError != null) Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_searchError!, style: const TextStyle(color: Color(0xFF9A7187))),
          ),
          if (_results.isNotEmpty) ...[
            const Padding(padding: EdgeInsets.only(top: 18, bottom: 8),
              child: Text('Результаты поиска', style: TextStyle(fontWeight: FontWeight.bold))),
            ..._results.map((u) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(backgroundColor: Color(0xFFFFE1EF),
                child: Icon(Icons.favorite, color: Color(0xFFE94F91))),
              title: Text(u.data()['displayName'] ?? 'Пользователь'),
              subtitle: Text('@${u.data()['username'] ?? ''}'),
              trailing: const Icon(Icons.chat_bubble_outline, color: Color(0xFFE94F91)),
              onTap: () => _openUser(u),
            )),
            const Divider(),
          ],
          const SizedBox(height: 12),
          const Text('Сообщения', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Expanded(child: StreamBuilder(
            stream: ChatService.instance.chats(),
            builder: (context, snapshot) {
              if (snapshot.hasError) return Center(child: Text('Ошибка: ${snapshot.error}'));
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final docs = snapshot.data!.docs;
              if (docs.isEmpty) return const _EmptyChats();
              return ListView.separated(
                itemCount: docs.length,
                separatorBuilder: (_, __) => const Divider(height: 1, indent: 68),
                itemBuilder: (context, index) {
                  final data = docs[index].data();
                  final members = List<String>.from(data['members'] ?? []);
                  final other = members.firstWhere((id) => id != ChatService.instance.myId, orElse: () => '');
                  return FutureBuilder(
                    future: FirebaseFirestore.instance.collection('users').doc(other).get(),
                    builder: (context, profile) {
                      final title = profile.data?.data()?['displayName'] ?? 'Heartgram пользователь';
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 5),
                        leading: const CircleAvatar(radius: 25,
                          backgroundColor: Color(0xFFFFE1EF),
                          child: Icon(Icons.favorite, color: Color(0xFFE94F91))),
                        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(data['lastMessage'] ?? 'Начни общение ❤️',
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _openExisting(docs[index]),
                      );
                    },
                  );
                },
              );
            },
          )),
        ]),
      )),
    );
  }
}

class _EmptyChats extends StatelessWidget {
  const _EmptyChats();
  @override
  Widget build(BuildContext context) => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: const [
      Icon(Icons.forum_outlined, size: 58, color: Color(0xFFE9B4CF)),
      SizedBox(height: 12),
      Text('Пока нет чатов', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      SizedBox(height: 5),
      Text('Найди человека выше и напиши ему ❤️',
        style: TextStyle(color: Color(0xFF988B98)), textAlign: TextAlign.center),
    ],
  ));
}
