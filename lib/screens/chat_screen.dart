import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/chat_service.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String title;
  const ChatScreen({super.key, required this.chatId, required this.title});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _message = TextEditingController();
  final _scroll = ScrollController();
  bool _sending = false;

  @override
  void dispose() { _message.dispose(); _scroll.dispose(); super.dispose(); }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (text.isEmpty || _sending) return;
    _message.clear();
    setState(() => _sending = true);
    try {
      await ChatService.instance.sendMessage(widget.chatId, text);
    } catch (e) {
      _message.text = text;
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось отправить: $e')));
    } finally { if (mounted) setState(() => _sending = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          const CircleAvatar(backgroundColor: Color(0xFFFFE1EF),
            child: Icon(Icons.favorite, color: Color(0xFFE94F91))),
          const SizedBox(width: 10),
          Expanded(child: Text(widget.title, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold))),
        ]),
      ),
      body: Column(children: [
        Expanded(child: StreamBuilder(
          stream: ChatService.instance.messages(widget.chatId),
          builder: (context, snapshot) {
            if (snapshot.hasError) return Center(child: Text('${snapshot.error}'));
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final docs = snapshot.data!.docs;
            if (docs.isEmpty) return const Center(child: Text('Начните переписку ❤️'));
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
            });
            return ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final data = docs[index].data();
                final mine = data['senderId'] == ChatService.instance.myId;
                final stamp = data['createdAt'] as Timestamp?;
                final time = stamp == null ? '' :
                  TimeOfDay.fromDateTime(stamp.toDate()).format(context);
                return Align(
                  alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .78),
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: mine ? const Color(0xFFE94F91) : const Color(0xFFF3EAF2),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18), topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(mine ? 18 : 5),
                        bottomRight: Radius.circular(mine ? 5 : 18),
                      ),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(data['text'] ?? '', style: TextStyle(
                        color: mine ? Colors.white : const Color(0xFF302333), fontSize: 15)),
                      const SizedBox(height: 4),
                      Text(time, style: TextStyle(
                        color: mine ? Colors.white70 : Colors.black45, fontSize: 10)),
                    ]),
                  ),
                );
              },
            );
          },
        )),
        SafeArea(top: false, child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Row(children: [
            Expanded(child: TextField(controller: _message,
              minLines: 1, maxLines: 5, textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Сообщение…'),
              onSubmitted: (_) => _send())),
            const SizedBox(width: 8),
            SizedBox(height: 52, width: 52, child: FilledButton(
              onPressed: _sending ? null : _send,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFE94F91),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                padding: EdgeInsets.zero),
              child: const Icon(Icons.send_rounded, color: Colors.white),
            )),
          ]),
        )),
      ]),
    );
  }
}
