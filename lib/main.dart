import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nearby/nearby.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'services/local_database.dart';

const Color navy = Color(0xFF090D16);
const Color panel = Color(0xFF111C2D);
const Color blue = Color(0xFF379AFF);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BatTrapApp());
}

class BatTrapApp extends StatelessWidget {
  const BatTrapApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'BatTrap Messenger', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, brightness: Brightness.dark, scaffoldBackgroundColor: navy,
      colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.dark)),
    home: const HomeScreen(),
  );
}

class ChatMessage {
  ChatMessage(this.text, this.time);
  final String text;
  final DateTime time;
  Map<String, dynamic> toJson() => {'text': text, 'time': time.toIso8601String()};
  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    json['text'] as String? ?? '', DateTime.tryParse(json['time'] as String? ?? '') ?? DateTime.now());
}

class ChatThread {
  ChatThread(this.id, this.name, [List<ChatMessage>? messages]) : messages = messages ?? [];
  final String id;
  String name;
  final List<ChatMessage> messages;
  String get preview => messages.isEmpty ? 'Aucun message' : messages.last.text;
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'messages': messages.map((m) => m.toJson()).toList()};
  factory ChatThread.fromJson(Map<String, dynamic> json) => ChatThread(
    json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
    json['name'] as String? ?? 'Contact',
    (json['messages'] as List<dynamic>? ?? []).whereType<Map<String, dynamic>>().map(ChatMessage.fromJson).toList());
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  bool loading = true;
  String username = 'Utilisateur BatTrap';
  List<ChatThread> chats = [];
  LocalDatabase? database;

  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final localDatabase = await LocalDatabase.open();
    database = localDatabase;
    final migrated = prefs.getBool('battrap_sqlite_migrated') ?? false;
    if (!migrated) {
      final raw = prefs.getString('battrap_chats');
      if (raw != null) {
        try {
          chats = (jsonDecode(raw) as List<dynamic>)
              .whereType<Map<String, dynamic>>()
              .map(ChatThread.fromJson)
              .toList();
        } catch (_) {
          chats = [];
        }
      }
      await localDatabase.saveChats(chats);
      await prefs.setBool('battrap_sqlite_migrated', true);
    } else {
      chats = await localDatabase.loadChats();
    }
    if (!mounted) return;
    setState(() {
      username = prefs.getString('battrap_username') ?? username;
      loading = false;
    });
  }
  Future<void> _save() async {
    final localDatabase = database;
    if (localDatabase != null) {
      await localDatabase.saveChats(chats);
    }
  }
  Future<void> _newChat() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(context: context, builder: (context) => AlertDialog(
      title: const Text('Nouvelle conversation'),
      content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'Nom du contact')),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Créer'))]));
    controller.dispose();
    if (name == null || name.isEmpty) return;
    final chat = ChatThread(DateTime.now().microsecondsSinceEpoch.toString(), name);
    setState(() => chats.insert(0, chat)); await _save();
    if (mounted) _openChat(chat);
  }
  Future<void> _openChat(ChatThread chat) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ChatPage(chat: chat, save: _save)));
    if (mounted) setState(() {});
  }
  Future<void> _editName() async {
    final c = TextEditingController(text: username);
    final value = await showDialog<String>(context: context, builder: (context) => AlertDialog(
      title: const Text('Modifier mon profil'), content: TextField(controller: c, maxLength: 28, autofocus: true),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('Enregistrer'))]));
    c.dispose(); if (value == null || value.isEmpty) return;
    final prefs = await SharedPreferences.getInstance(); await prefs.setString('battrap_username', value);
    if (mounted) setState(() => username = value);
  }
  @override Widget build(BuildContext context) {
    final pages = [_messages(), const NearbyPage(), _profile()];
    return Scaffold(
      body: SafeArea(child: loading ? const Center(child: CircularProgressIndicator()) : pages[selectedIndex]),
      floatingActionButton: selectedIndex == 0 && !loading ? FloatingActionButton(
        onPressed: _newChat, backgroundColor: const Color(0xFF1677E8), child: const Icon(Icons.edit)) : null,
      bottomNavigationBar: NavigationBar(backgroundColor: const Color(0xFF101725), selectedIndex: selectedIndex,
        onDestinationSelected: (i) => setState(() => selectedIndex = i), destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Messages'),
          NavigationDestination(icon: Icon(Icons.radar), label: 'À proximité'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil')]),
    );
  }
  Widget _messages() => Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SizedBox(height: 15), const BrandHeader(), const SizedBox(height: 38),
    const Text('Messages', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8), Text('Tes conversations, sans Internet.', style: TextStyle(color: Colors.grey[500])),
    const SizedBox(height: 25), InkWell(borderRadius: BorderRadius.circular(20), onTap: () => setState(() => selectedIndex = 1),
      child: Container(width: double.infinity, padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF20344F))),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.bluetooth_searching, color: blue, size: 35),
          SizedBox(height: 14), Text('Connecte-toi à proximité', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          SizedBox(height: 7), Text('Trouve des appareils BatTrap autour de toi.', style: TextStyle(color: Colors.white70)),
          SizedBox(height: 13), Text('Ouvrir À proximité  →', style: TextStyle(color: blue))]))),
    const SizedBox(height: 30), const Text('CONVERSATIONS', style: TextStyle(color: Colors.grey, letterSpacing: 1.5, fontSize: 12)),
    const SizedBox(height: 12), Expanded(child: chats.isEmpty ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.forum_outlined, size: 55, color: Colors.grey[700]), const SizedBox(height: 15),
      Text('Aucune conversation', style: TextStyle(color: Colors.grey[400])), const SizedBox(height: 6),
      Text('Appuie sur + pour en créer une.', style: TextStyle(color: Colors.grey, fontSize: 12))]))
      : ListView.separated(itemCount: chats.length, separatorBuilder: (_, __) => const Divider(color: Color(0xFF1D293A)),
        itemBuilder: (context, i) { final chat = chats[i]; return ListTile(
          leading: CircleAvatar(backgroundColor: const Color(0xFF17365B), child: Text(chat.name[0].toUpperCase(), style: const TextStyle(color: blue))),
          title: Text(chat.name), subtitle: Text(chat.preview, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: const Icon(Icons.chevron_right), onTap: () => _openChat(chat)); })),
  ]));
  Widget _profile() => Center(child: Padding(padding: const EdgeInsets.all(25), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Icon(Icons.account_circle_outlined, size: 90, color: blue), const SizedBox(height: 20),
    const Text('Mon profil', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)), const SizedBox(height: 10),
    Text(username, style: TextStyle(color: Colors.grey[400])), const SizedBox(height: 25),
    OutlinedButton.icon(onPressed: _editName, icon: const Icon(Icons.edit_outlined), label: const Text('Modifier mon nom')),
    const SizedBox(height: 15), Text('BatTrap Messenger • Mode hors ligne', style: TextStyle(color: Colors.grey[600], fontSize: 12))
  ])));
}

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});
  @override Widget build(BuildContext context) => Row(children: [
    Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: const Color(0xFF1677E8), borderRadius: BorderRadius.circular(15)),
      child: const Icon(Icons.bolt, color: Colors.white, size: 27)), const SizedBox(width: 12),
    const Text('BATTRAP', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)), const Spacer(),
    const Icon(Icons.wifi_off, color: Colors.greenAccent), const SizedBox(width: 7),
    const Text('OFFLINE', style: TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold))
  ]);
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.chat, required this.save});
  final ChatThread chat; final Future<void> Function() save;
  @override State<ChatPage> createState() => _ChatPageState();
}
class _ChatPageState extends State<ChatPage> {
  final input = TextEditingController();
  final scroll = ScrollController();
  Future<void> _send() async {
    final value = input.text.trim(); if (value.isEmpty) return;
    setState(() { widget.chat.messages.add(ChatMessage(value, DateTime.now())); input.clear(); });
    await widget.save();
    WidgetsBinding.instance.addPostFrameCallback((_) { if (scroll.hasClients) scroll.animateTo(scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut); });
  }
  @override void dispose() { input.dispose(); scroll.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(backgroundColor: const Color(0xFF101725), title: Text(widget.chat.name)),
    body: Column(children: [Expanded(child: widget.chat.messages.isEmpty ? Center(child: Text('Conversation créée. Écris ton premier message.', style: TextStyle(color: Colors.grey[400])))
      : ListView.builder(controller: scroll, padding: const EdgeInsets.all(16), itemCount: widget.chat.messages.length, itemBuilder: (context, i) {
        final m = widget.chat.messages[i]; return Align(alignment: Alignment.centerRight, child: Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .78), margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), decoration: BoxDecoration(color: const Color(0xFF145FA8), borderRadius: BorderRadius.circular(17)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text(m.text), const SizedBox(height: 4),
            Text(m.time.hour.toString().padLeft(2, '0') + ':' + m.time.minute.toString().padLeft(2, '0'), style: TextStyle(color: Colors.white.withOpacity(.65), fontSize: 10))])));
      })),
      SafeArea(top: false, child: Container(color: const Color(0xFF101725), padding: const EdgeInsets.fromLTRB(12, 9, 12, 9), child: Row(children: [
        Expanded(child: TextField(controller: input, minLines: 1, maxLines: 5, textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: 'Écrire un message…', filled: true, fillColor: const Color(0xFF1A2638),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 11)),
          onSubmitted: (_) => _send())), const SizedBox(width: 8), IconButton.filled(onPressed: _send, icon: const Icon(Icons.send_rounded))
      ])))
    ]));
}

class NearbyPage extends StatefulWidget {
  const NearbyPage({super.key});
  @override State<NearbyPage> createState() => _NearbyPageState();
}

class _NearbyPageState extends State<NearbyPage> {
  late final NearbyService nearby;
  StreamSubscription? discoverySub;
  StreamSubscription? requestSub;
  StreamSubscription? payloadSub;
  List<Peer> peers = [];
  final Map<String, Peer> connected = {};
  final List<String> activity = [];
  final TextEditingController message = TextEditingController();
  bool running = false;
  bool busy = false;
  String status = 'Prêt à rechercher des appareils';

  @override
  void initState() {
    super.initState();
    nearby = NearbyService(localDisplayName: 'BatTrap-\${DateTime.now().millisecondsSinceEpoch % 10000}');
    _listen();
    _prepareStorage();
  }

  Future<void> _prepareStorage() async {
    try {
      nearby.storageDirectory = await getApplicationDocumentsDirectory();
    } catch (e) {
      debugPrint('Nearby storage setup: $e');
    }
  }

  void _listen() {
    discoverySub = nearby.discoveredPeersStream.listen((items) {
      if (mounted) setState(() => peers = items);
    });
    requestSub = nearby.connectionRequestsStream.listen(_incomingRequest);
    payloadSub = nearby.payloadReceivedStream.listen(_receivePayload);
  }

  Future<bool> _permissions() async {
    if (Platform.isIOS) {
      final result = await Permission.bluetooth.request();
      return result.isGranted;
    }
    if (Platform.isAndroid) {
      final results = await [
        Permission.bluetoothScan,
        Permission.bluetoothAdvertise,
        Permission.bluetoothConnect,
        Permission.locationWhenInUse,
        Permission.nearbyWifiDevices,
      ].request();
      return results.values.every((p) => p.isGranted || p.isLimited);
    }
    return true;
  }

  Future<void> _start() async {
    if (busy) return;
    setState(() { busy = true; status = 'Vérification des autorisations…'; });
    try {
      final allowed = await _permissions();
      if (!allowed) {
        setState(() => status = 'Autorisation Bluetooth refusée. Active-la dans les paramètres.');
        return;
      }
      await nearby.startAdvertising(
        options: AdvertisingOptions(
          serviceId: 'battrap-messenger',
          strategy: DiscoveryStrategy.hybrid,
          securityMode: SecurityMode.pinVerification,
        ),
      );
      await nearby.startDiscovery(
        options: const DiscoveryOptions(
          serviceId: 'battrap-messenger',
          strategy: DiscoveryStrategy.hybrid,
        ),
      );
      if (mounted) setState(() { running = true; status = 'Recherche active • Bluetooth et réseau local'; });
    } catch (e) {
      if (mounted) setState(() => status = 'Impossible de démarrer : $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _stop() async {
    try {
      await nearby.stopDiscovery();
      await nearby.stopAdvertising();
    } catch (_) {}
    if (mounted) setState(() { running = false; status = 'Recherche arrêtée'; });
  }

  Future<void> _incomingRequest(ConnectionRequest request) async {
    if (!mounted) return;
    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Demande de connexion'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('\${request.peer.displayName} souhaite se connecter.'),
          const SizedBox(height: 12),
          const Text('Compare le code de sécurité affiché sur les deux téléphones avant d’accepter.'),
          const SizedBox(height: 10),
          SelectableText(request.authenticationPin, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 4)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Refuser')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Code vérifié')),
        ],
      ),
    );
    if (accepted == true) {
      await nearby.acceptConnection(request.peer.id);
      if (mounted) setState(() {
        connected[request.peer.id] = request.peer;
        status = 'Connecté à \${request.peer.displayName}';
        activity.insert(0, 'Connexion sécurisée : \${request.peer.displayName}');
      });
    } else {
      await nearby.rejectConnection(request.peer.id);
    }
  }

  Future<void> _connect(Peer peer) async {
    if (busy || connected.containsKey(peer.id)) return;
    setState(() { busy = true; status = 'Connexion à \${peer.displayName}…'; });
    try {
      await nearby.requestConnection(peer);
      if (mounted) setState(() {
        connected[peer.id] = peer;
        status = 'Connexion demandée à \${peer.displayName}';
        activity.insert(0, 'Connexion établie/demandée : \${peer.displayName}');
      });
    } catch (e) {
      if (mounted) setState(() => status = 'Connexion impossible : $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _sendText({bool toAll = false}) async {
    final value = message.text.trim();
    if (value.isEmpty || connected.isEmpty) return;
    final packet = Uint8List.fromList(utf8.encode(jsonEncode({
      'kind': toAll ? 'group-message' : 'message',
      'text': value,
      'sentAt': DateTime.now().toIso8601String(),
      'sender': 'BatTrap',
    })));
    try {
      if (toAll) {
        await nearby.sendBytesToAll(packet);
      } else {
        final peer = connected.values.first;
        await nearby.sendBytes(peer.id, packet);
      }
      if (mounted) setState(() {
        final label = toAll ? 'Groupe' : 'Envoyé';
        activity.insert(0, '$label : $value');
        message.clear();
      });
    } catch (e) {
      if (mounted) setState(() => status = 'Échec de l’envoi : $e');
    }
  }

  Future<void> _sendFile(Peer peer) async {
    try {
      final result = await FilePicker.platform.pickFiles(withData: false);
      if (result == null || result.files.single.path == null) return;
      final file = File(result.files.single.path!);
      await nearby.sendFile(peer.id, file);
      if (mounted) setState(() => activity.insert(0, 'Fichier envoyé à \${peer.displayName} : \${result.files.single.name}'));
    } catch (e) {
      if (mounted) setState(() => status = 'Transfert impossible : $e');
    }
  }

  void _receivePayload(NearbyPayload payload) {
    if (!mounted) return;
    if (payload.type == PayloadType.bytes && payload.bytes != null) {
      try {
        final decoded = jsonDecode(utf8.decode(payload.bytes!)) as Map<String, dynamic>;
        final text = decoded['text'] as String? ?? 'Message reçu';
        setState(() => activity.insert(0, 'Reçu : $text'));
      } catch (_) {
        setState(() => activity.insert(0, 'Données reçues'));
      }
    } else if (payload.type == PayloadType.file && payload.file != null) {
      setState(() => activity.insert(0, 'Fichier reçu : \${payload.file!.path}'));
    }
  }

  Future<void> _createGroup() async {
    if (connected.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Connecte au moins deux appareils pour créer un groupe.')));
      return;
    }
    final name = TextEditingController();
    final value = await showDialog<String>(context: context, builder: (context) => AlertDialog(
      title: const Text('Nouveau groupe'),
      content: TextField(controller: name, autofocus: true, decoration: const InputDecoration(hintText: 'Nom du groupe')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(context, name.text.trim()), child: const Text('Créer')),
      ],
    ));
    name.dispose();
    if (value != null && value.isNotEmpty && mounted) {
      setState(() => activity.insert(0, 'Groupe créé : $value • \${connected.length} appareils connectés'));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Groupe « $value » prêt : les messages seront envoyés à tous les appareils connectés.')));
    }
  }

  @override
  void dispose() {
    discoverySub?.cancel();
    requestSub?.cancel();
    payloadSub?.cancel();
    message.dispose();
    nearby.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(22),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 12),
      const Text('À proximité', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      Text(status, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
      const SizedBox(height: 16),
      SizedBox(width: double.infinity, child: FilledButton.icon(
        onPressed: busy ? null : (running ? _stop : _start),
        icon: Icon(running ? Icons.stop : Icons.radar),
        label: Text(running ? 'Arrêter la recherche' : 'Rechercher des appareils'),
      )),
      const SizedBox(height: 16),
      Row(children: [
        const Expanded(child: Text('APPAREILS DÉTECTÉS', style: TextStyle(color: Colors.grey, letterSpacing: 1.2, fontSize: 11))),
        Text('\${peers.length}', style: const TextStyle(color: blue)),
      ]),
      const SizedBox(height: 8),
      SizedBox(height: 135, child: peers.isEmpty
        ? Center(child: Text('Aucun appareil détecté pour le moment.', style: TextStyle(color: Colors.grey[600])))
        : ListView.builder(itemCount: peers.length, itemBuilder: (context, index) {
            final peer = peers[index];
            final isConnected = connected.containsKey(peer.id);
            return ListTile(
              dense: true,
              leading: const CircleAvatar(backgroundColor: panel, child: Icon(Icons.phone_android, color: blue)),
              title: Text(peer.displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(peer.discoveredVia.name.toUpperCase()),
              trailing: isConnected
                ? const Icon(Icons.verified, color: Colors.greenAccent)
                : TextButton(onPressed: busy ? null : () => _connect(peer), child: const Text('Connecter')),
            );
          })),
      const Divider(color: Color(0xFF20344F)),
      Row(children: [
        const Expanded(child: Text('APPAREILS CONNECTÉS', style: TextStyle(color: Colors.grey, letterSpacing: 1.2, fontSize: 11))),
        Text('\${connected.length}', style: const TextStyle(color: blue)),
      ]),
      Wrap(spacing: 8, children: connected.values.map((peer) => Chip(
        label: Text(peer.displayName),
        avatar: const Icon(Icons.lock, size: 15),
        onDeleted: () async {
          await nearby.disconnectPeer(peer.id);
          if (mounted) setState(() => connected.remove(peer.id));
        },
      )).toList()),
      Row(children: [
        const Expanded(child: Text('MESSAGES ET GROUPES', style: TextStyle(color: Colors.grey, letterSpacing: 1.2, fontSize: 11))),
        TextButton.icon(onPressed: _createGroup, icon: const Icon(Icons.group_add, size: 17), label: const Text('Groupe')),
      ]),
      Row(children: [
        Expanded(child: TextField(controller: message, minLines: 1, maxLines: 3,
          decoration: const InputDecoration(hintText: 'Message aux appareils connectés…'))),
        IconButton(onPressed: () => _sendText(), icon: const Icon(Icons.send, color: blue)),
        IconButton(onPressed: connected.isEmpty ? null : () => _sendText(toAll: true), icon: const Icon(Icons.groups, color: blue)),
      ]),
      if (connected.isNotEmpty)
        Wrap(spacing: 8, children: connected.values.map((peer) => ActionChip(
          avatar: const Icon(Icons.attach_file, size: 16),
          label: Text('Fichier • \${peer.displayName}'),
          onPressed: () => _sendFile(peer),
        )).toList()),
      const SizedBox(height: 8),
      const Text('ACTIVITÉ', style: TextStyle(color: Colors.grey, letterSpacing: 1.2, fontSize: 11)),
      const SizedBox(height: 6),
      Expanded(child: activity.isEmpty
        ? Center(child: Text('Les messages et transferts apparaîtront ici.', style: TextStyle(color: Colors.grey[600], fontSize: 12)))
        : ListView.builder(itemCount: activity.length, itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(activity[i], style: const TextStyle(fontSize: 12)),
          ))),
    ]),
  );
}
