import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

// ═══════════════════ THEME ═══════════════════
class Pal {
  static const gold = Color(0xFFD4AF37);
  static const goldLight = Color(0xFFF4D03F);
  static const purple = Color(0xFF7C3AED);
  static const crimson = Color(0xFFDC2626);
  static const emerald = Color(0xFF10B981);
  static const sky = Color(0xFF3B82F6);
  static const bg = Color(0xFF0A0A0F);
  static const surface = Color(0xFF1A1A24);
  static const card = Color(0xFF242430);
  static const text = Color(0xFFF5F5F5);
  static const textDim = Color(0xFF9CA3AF);
  static const border = Color(0xFF2F2F3D);
}

const _avatarGradients = [
  [Color(0xFFF4D03F), Color(0xFFD4AF37)],
  [Color(0xFFA855F7), Color(0xFF7C3AED)],
  [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
  [Color(0xFF10B981), Color(0xFF059669)],
  [Color(0xFFF43F5E), Color(0xFFE11D48)],
  [Color(0xFFF97316), Color(0xFFEA580C)],
  [Color(0xFF06B6D4), Color(0xFF0891B2)],
  [Color(0xFF6366F1), Color(0xFF4F46E5)],
  [Color(0xFFEC4899), Color(0xFFDB2777)],
  [Color(0xFF14B8A6), Color(0xFF0D9488)],
];

// ═══════════════════ WIDGETS ═══════════════════
class ImperialAvatar extends StatelessWidget {
  final String name;
  final double size;
  final String? status;
  const ImperialAvatar({required this.name, this.size = 40, this.status});

  @override
  Widget build(BuildContext ctx) {
    final g = _avatarGradients[name.hashCode.abs() % _avatarGradients.length];
    final initial = name.isNotEmpty ? name.characters.first : '؟';
    return Stack(clipBehavior: Clip.none, children: [
      Container(
        width: size, height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: g, begin: Alignment.topLeft, end: Alignment.bottomRight),
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: g.first.withOpacity(0.45), blurRadius: size * 0.35, offset: Offset(0, size * 0.1))],
        ),
        child: Center(
          child: Text(initial, style: TextStyle(
            color: Colors.white, fontSize: size * 0.42, fontWeight: FontWeight.w900,
          )),
        ),
      ),
      if (status != null)
        Positioned(
          bottom: -1, right: -1,
          child: Container(
            width: size * 0.30, height: size * 0.30,
            decoration: BoxDecoration(
              color: _statusColor(status!),
              shape: BoxShape.circle,
              border: Border.all(color: Pal.bg, width: 2),
            ),
          ),
        ),
    ]);
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'active': return Pal.emerald;
      case 'silent': return Color(0xFFF59E0B);
      case 'locked': return Pal.crimson;
      case 'busy': return Color(0xFFF59E0B);
      case 'participant': return Pal.sky;
      default: return Color(0xFF6B7280);
    }
  }
}

class RankBadge extends StatelessWidget {
  final String text;
  const RankBadge(this.text);
  @override
  Widget build(BuildContext ctx) => Container(
    padding: EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [Pal.goldLight.withOpacity(0.28), Pal.gold.withOpacity(0.12)]),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Pal.gold.withOpacity(0.5), width: 0.6),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.star_rounded, size: 10, color: Pal.gold),
      SizedBox(width: 2),
      Text(text, style: TextStyle(
        color: Pal.goldLight, fontSize: 10, fontWeight: FontWeight.w700,
      )),
    ]),
  );
}

class MessageBubble extends StatelessWidget {
  final Map<String, dynamic> msg;
  final Map<String, dynamic>? char;
  final Map<String, dynamic>? rank;
  const MessageBubble({required this.msg, this.char, this.rank});

  @override
  Widget build(BuildContext ctx) {
    final isUser = char != null && (char!['is_human'] as int) == 1;
    final name = char?['name'] as String? ?? '؟';
    final rankName = rank?['name'] as String?;
    final t = DateTime.fromMillisecondsSinceEpoch(msg['created_at'] as int);
    final ts = '${t.hour.toString().padLeft(2,'0')}:${t.minute.toString().padLeft(2,'0')}';
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 10),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) Padding(
            padding: EdgeInsets.only(left: 8),
            child: ImperialAvatar(name: name, size: 34),
          ),
          Flexible(child: Column(
            crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (!isUser) Padding(
                padding: EdgeInsets.only(bottom: 3, right: 4),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(name, style: TextStyle(
                    color: Pal.goldLight, fontSize: 11, fontWeight: FontWeight.bold,
                  )),
                  if (rankName != null) Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: RankBadge(rankName),
                  ),
                ]),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: isUser ? LinearGradient(
                    colors: [Pal.goldLight, Pal.gold],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ) : null,
                  color: isUser ? null : Pal.card,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(isUser ? 18 : 6),
                    topRight: Radius.circular(isUser ? 6 : 18),
                    bottomLeft: Radius.circular(isUser ? 4 : 18),
                    bottomRight: Radius.circular(isUser ? 18 : 4),
                  ),
                  border: isUser ? null : Border.all(color: Colors.white.withOpacity(0.08), width: 1),
                  boxShadow: [BoxShadow(
                    color: Colors.black.withOpacity(0.28),
                    blurRadius: 8, offset: Offset(0, 2),
                  )],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(msg['content'] as String, style: TextStyle(
                      color: isUser ? Color(0xFF1A1A24) : Pal.text,
                      fontSize: 14.5, height: 1.35,
                      fontWeight: isUser ? FontWeight.w700 : FontWeight.w500,
                    )),
                    SizedBox(height: 3),
                    Text(ts, style: TextStyle(
                      color: isUser ? Color(0xFF1A1A24).withOpacity(0.65) : Pal.textDim,
                      fontSize: 10, fontWeight: FontWeight.w600,
                    )),
                  ],
                ),
              ),
            ],
          )),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final List<Color> gradient;
  const StatCard({required this.label, required this.value,
    required this.icon, required this.gradient});

  @override
  Widget build(BuildContext ctx) => Container(
    padding: EdgeInsets.all(14),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(18),
      boxShadow: [BoxShadow(
        color: gradient.first.withOpacity(0.35),
        blurRadius: 14, offset: Offset(0, 5),
      )],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.22),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        TweenAnimationBuilder<int>(
          tween: IntTween(begin: 0, end: value),
          duration: Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => Text('$v', style: TextStyle(
            color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, height: 1.1,
          )),
        ),
        Text(label, style: TextStyle(
          color: Colors.white.withOpacity(0.88), fontSize: 12, fontWeight: FontWeight.w600,
        )),
      ],
    ),
  );
}

class PodiumItem extends StatelessWidget {
  final Map<String, dynamic> item;
  final int rank;
  final double height;
  final Color color;
  final String titleKey, scoreKey;
  const PodiumItem({required this.item, required this.rank,
    required this.height, required this.color,
    required this.titleKey, required this.scoreKey});

  @override
  Widget build(BuildContext ctx) {
    final name = item[titleKey] as String? ?? '؟';
    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [color, color.withOpacity(0.4)]),
              boxShadow: [BoxShadow(color: color.withOpacity(0.5), blurRadius: 12)],
            ),
            child: ImperialAvatar(name: name, size: rank == 1 ? 52 : 42),
          ),
          SizedBox(height: 6),
          Text(name, style: TextStyle(
            color: Pal.text, fontSize: rank == 1 ? 13 : 11.5, fontWeight: FontWeight.bold,
          ), overflow: TextOverflow.ellipsis),
          SizedBox(height: 4),
          Container(
            height: height, width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withOpacity(0.55), color.withOpacity(0.15)],
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
              border: Border.all(color: color.withOpacity(0.4), width: 1),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('#$rank', style: TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900,
              )),
              Text('${item[scoreKey]}', style: TextStyle(
                color: Colors.white.withOpacity(0.9), fontSize: 11, fontWeight: FontWeight.w600,
              )),
            ]),
          ),
        ]),
      ),
    );
  }
}

class CommandTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<Color>? colors;
  final VoidCallback onTap;
  const CommandTile({required this.label, required this.icon,
    this.colors, required this.onTap});

  @override
  Widget build(BuildContext ctx) {
    final g = colors ?? [Pal.gold, Pal.goldLight];
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(14),
        splashColor: g.first.withOpacity(0.2),
        child: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [g.first.withOpacity(0.18), g.last.withOpacity(0.06)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: g.first.withOpacity(0.4), width: 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(9),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: g),
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: [BoxShadow(color: g.first.withOpacity(0.4), blurRadius: 8, offset: Offset(0, 3))],
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              SizedBox(height: 8),
              Text(label, textAlign: TextAlign.center,
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Pal.text, fontSize: 11, fontWeight: FontWeight.w700, height: 1.25)),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  const EmptyState({required this.icon, required this.title, this.subtitle});

  @override
  Widget build(BuildContext ctx) => Center(child: Padding(
    padding: EdgeInsets.all(32),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        padding: EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: RadialGradient(colors: [Pal.gold.withOpacity(0.18), Pal.card.withOpacity(0.3)]),
          shape: BoxShape.circle,
          border: Border.all(color: Pal.gold.withOpacity(0.3), width: 1.5),
        ),
        child: Icon(icon, size: 52, color: Pal.gold),
      ),
      SizedBox(height: 18),
      Text(title, style: TextStyle(color: Pal.text, fontSize: 17, fontWeight: FontWeight.w700),
        textAlign: TextAlign.center),
      if (subtitle != null) Padding(
        padding: EdgeInsets.only(top: 6),
        child: Text(subtitle!, style: TextStyle(color: Pal.textDim, fontSize: 13),
          textAlign: TextAlign.center),
      ),
    ]),
  ));
}

class SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color? color;
  const SectionHeader({required this.title, required this.icon, this.color});
  @override
  Widget build(BuildContext ctx) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
    child: Row(children: [
      Container(
        padding: EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: (color ?? Pal.gold).withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: color ?? Pal.gold),
      ),
      SizedBox(width: 10),
      Text(title, style: TextStyle(
        color: Pal.text, fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 0.3,
      )),
      Spacer(),
      Container(height: 1, width: 40,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [(color ?? Pal.gold).withOpacity(0.5), Colors.transparent]),
        )),
    ]),
  );
}

// ═══════════════════ DATABASE ═══════════════════
class AppDatabase {
  static Database? _db;
  static Future<Database> get instance async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), 'empires.db');
    _db = await openDatabase(path, version: 1,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _create);
    return _db!;
  }
  static Future<void> _create(Database db, int v) async {
    final b = db.batch();
    b.execute('''CREATE TABLE empires(id TEXT PRIMARY KEY, name TEXT NOT NULL,
      logo_path TEXT, description TEXT, emperor_id TEXT,
      is_human_empire INTEGER DEFAULT 0, activity_level INTEGER DEFAULT 3,
      recruiting_open INTEGER DEFAULT 1, created_at INTEGER NOT NULL)''');
    b.execute('''CREATE TABLE regions(id TEXT PRIMARY KEY, empire_id TEXT NOT NULL,
      name TEXT NOT NULL, description TEXT, head_id TEXT, vice_id TEXT,
      is_frozen INTEGER DEFAULT 0, recruiting_open INTEGER DEFAULT 1,
      created_at INTEGER NOT NULL)''');
    b.execute('''CREATE TABLE teams(id TEXT PRIMARY KEY, region_id TEXT NOT NULL,
      name TEXT NOT NULL, logo_path TEXT, head_id TEXT, vice_id TEXT,
      is_frozen INTEGER DEFAULT 0, recruiting_open INTEGER DEFAULT 1,
      created_at INTEGER NOT NULL)''');
    b.execute('''CREATE TABLE ranks(id TEXT PRIMARY KEY, name TEXT NOT NULL,
      level INTEGER NOT NULL, min_stars INTEGER DEFAULT 0,
      unique_scope TEXT, unique_slot TEXT, sort_order INTEGER NOT NULL)''');
    b.execute('''CREATE TABLE characters(id TEXT PRIMARY KEY, name TEXT NOT NULL,
      avatar_path TEXT, personality TEXT, style TEXT DEFAULT 'casual',
      is_human INTEGER DEFAULT 0, empire_id TEXT, region_id TEXT,
      team_id TEXT, rank_id TEXT, stars INTEGER DEFAULT 0,
      status TEXT DEFAULT 'active', last_active_at INTEGER,
      created_at INTEGER NOT NULL)''');
    b.execute('''CREATE TABLE rooms(id TEXT PRIMARY KEY, name TEXT NOT NULL,
      type TEXT NOT NULL, empire_id TEXT, region_id TEXT, team_id TEXT,
      is_secret INTEGER DEFAULT 0, created_at INTEGER NOT NULL)''');
    b.execute('''CREATE TABLE room_members(room_id TEXT NOT NULL,
      character_id TEXT NOT NULL, joined_at INTEGER NOT NULL,
      PRIMARY KEY(room_id, character_id))''');
    b.execute('''CREATE TABLE messages(id TEXT PRIMARY KEY, room_id TEXT NOT NULL,
      character_id TEXT NOT NULL, content TEXT NOT NULL,
      reply_to_id TEXT, created_at INTEGER NOT NULL)''');
    b.execute('CREATE INDEX idx_msg ON messages(room_id, created_at DESC)');
    b.execute('''CREATE TABLE reactions(id TEXT PRIMARY KEY,
      message_id TEXT NOT NULL, character_id TEXT NOT NULL,
      emoji TEXT NOT NULL, created_at INTEGER NOT NULL,
      UNIQUE(message_id, character_id, emoji))''');
    b.execute('''CREATE TABLE tasks(id TEXT PRIMARY KEY, title TEXT NOT NULL,
      description TEXT, required_rank_level INTEGER DEFAULT 0,
      team_id TEXT, region_id TEXT, assigned_character_id TEXT,
      status TEXT DEFAULT 'pending', result TEXT,
      created_at INTEGER NOT NULL, started_at INTEGER,
      completed_at INTEGER)''');
    b.execute('''CREATE TABLE quizzes(id TEXT PRIMARY KEY,
      question TEXT NOT NULL, answer TEXT NOT NULL, category TEXT,
      difficulty INTEGER DEFAULT 1, created_at INTEGER NOT NULL)''');
    b.execute('''CREATE TABLE competitions(id TEXT PRIMARY KEY,
      team_a_id TEXT NOT NULL, team_b_id TEXT NOT NULL,
      duration_minutes INTEGER DEFAULT 15, status TEXT DEFAULT 'pending',
      score_a INTEGER DEFAULT 0, score_b INTEGER DEFAULT 0,
      started_at INTEGER, ended_at INTEGER, created_at INTEGER NOT NULL)''');
    b.execute('''CREATE TABLE decrees(id TEXT PRIMARY KEY, title TEXT NOT NULL,
      content TEXT NOT NULL, status TEXT DEFAULT 'new', target_scope TEXT,
      issued_by TEXT NOT NULL, created_at INTEGER NOT NULL,
      completed_at INTEGER)''');
    b.execute('''CREATE TABLE laws(id TEXT PRIMARY KEY, title TEXT NOT NULL,
      content TEXT NOT NULL, status TEXT DEFAULT 'active',
      effective_from INTEGER NOT NULL, effective_to INTEGER,
      applies_to TEXT, version INTEGER DEFAULT 1,
      created_at INTEGER NOT NULL)''');
    b.execute('''CREATE TABLE violations(id TEXT PRIMARY KEY,
      character_id TEXT NOT NULL, law_id TEXT, description TEXT NOT NULL,
      severity TEXT DEFAULT 'minor', reporter_id TEXT, action_taken TEXT,
      created_at INTEGER NOT NULL)''');
    b.execute('''CREATE TABLE notifications(id TEXT PRIMARY KEY,
      type TEXT NOT NULL, title TEXT NOT NULL, body TEXT, related_id TEXT,
      is_read INTEGER DEFAULT 0, created_at INTEGER NOT NULL)''');
    b.execute('''CREATE TABLE audit_log(id TEXT PRIMARY KEY, actor_id TEXT,
      action TEXT NOT NULL, target_type TEXT, target_id TEXT,
      details TEXT, created_at INTEGER NOT NULL)''');
    b.execute('''CREATE TABLE world_state(id INTEGER PRIMARY KEY CHECK(id=1),
      is_running INTEGER DEFAULT 0, speed_level INTEGER DEFAULT 3,
      last_saved_at INTEGER)''');
    b.execute('INSERT INTO world_state(id) VALUES(1)');
    await b.commit(noResult: true);
  }
  static Future<void> reset() async {
    final path = p.join(await getDatabasesPath(), 'empires.db');
    await _db?.close(); _db = null;
    await deleteDatabase(path);
  }
}

// ═══════════════════ AI ENGINE ═══════════════════
class AiRequest {
  final Map<String, dynamic> character, room;
  final List<Map<String, dynamic>> messages;
  AiRequest({required this.character, required this.room, required this.messages});
}
class AiResponse {
  final String text;
  final List<String> reactions;
  AiResponse({required this.text, this.reactions = const []});
}
abstract class AiEngine {
  Future<AiResponse> generate(AiRequest r);
}
class TemplateAiEngine implements AiEngine {
  final _rng = Random();
  Future<AiResponse> generate(AiRequest req) async {
    await Future.delayed(Duration(milliseconds: 300 + _rng.nextInt(600)));
    final style = req.character['style'] as String? ?? 'casual';
    final name = req.character['name'] as String? ?? 'عضو';
    if (req.messages.isEmpty) return AiResponse(text: _greet(style, name));
    final last = req.messages.last;
    if (last['character_id'] == req.character['id']) return AiResponse(text: '');
    final text = last['content'] as String? ?? '';
    if (text.contains('؟') || text.contains('?'))
      return AiResponse(text: _ans(style), reactions: _pick(1));
    return AiResponse(text: _rep(style), reactions: _pick(2));
  }
  String _greet(String s, String n) {
    final m = {
      'formal': ['السلام عليكم، $n في الخدمة.', 'تحية طيبة، جاهز للتوجيهات.'],
      'casual': ['أهلاً! $n هنا 👋', 'هلا والله'],
      'aggressive': ['وصلت. خلونا نبدأ.', '$n موجود.'],
      'helpful': ['السلام عليكم، $n جاهز للمساعدة.', 'تحت أمركم.'],
    };
    return m[s]![_rng.nextInt(m[s]!.length)];
  }
  String _ans(String s) {
    final m = {
      'formal': ['سؤال مهم.', 'الإجابة تستند للقوانين.'],
      'casual': ['همم 🤔', 'بصراحة؟ يحتاج نقاش.'],
      'aggressive': ['الجواب واضح.', 'القرار محسوم.'],
      'helpful': ['سؤال ممتاز.', 'دعني أوضح.'],
    };
    return m[s]![_rng.nextInt(m[s]!.length)];
  }
  String _rep(String s) {
    final m = {
      'formal': ['كلامك في محله.', 'أقترح رفعه للإدارة.'],
      'casual': ['اتفق معك 💯', 'كلامك صح.', 'خلينا نشوف.'],
      'aggressive': ['هذا مو كافي.', 'خلونا نحسم.'],
      'helpful': ['أقدر أساعد.', 'فكرة جيدة.'],
    };
    return m[s]![_rng.nextInt(m[s]!.length)];
  }
  List<String> _pick(int n) {
    const p = ['👍','❤️','🔥','😮','😂','👏','💯','🙏'];
    final o = <String>{};
    while (o.length < n) o.add(p[_rng.nextInt(p.length)]);
    return o.toList();
  }
}

class AiQueue {
  final AiEngine _engine;
  final _q = <_Task>[];
  bool _busy = false;
  AiQueue(this._engine);
  bool get isBusy => _busy;
  Future<AiResponse> enqueue({required String characterId,
      required String roomId, int priority = 5}) {
    final t = _Task(characterId, roomId, priority, Completer<AiResponse>());
    _q.add(t); _q.sort((a,b) => b.priority.compareTo(a.priority));
    _drain(); return t.completer.future;
  }
  void _drain() async {
    if (_busy) return; _busy = true;
    while (_q.isNotEmpty) {
      final t = _q.removeAt(0);
      try {
        final db = await AppDatabase.instance;
        final ch = await db.query('characters', where: 'id = ?',
          whereArgs: [t.characterId], limit: 1);
        final rm = await db.query('rooms', where: 'id = ?',
          whereArgs: [t.roomId], limit: 1);
        if (ch.isEmpty || rm.isEmpty) { t.completer.complete(AiResponse(text: '')); continue; }
        final msgs = await db.query('messages', where: 'room_id = ?',
          whereArgs: [t.roomId], orderBy: 'created_at DESC', limit: 15);
        t.completer.complete(await _engine.generate(AiRequest(
          character: ch.first, room: rm.first,
          messages: msgs.reversed.toList())));
      } catch (_) { t.completer.complete(AiResponse(text: '')); }
    }
    _busy = false;
  }
}
class _Task {
  final String characterId, roomId;
  final int priority;
  final Completer<AiResponse> completer;
  _Task(this.characterId, this.roomId, this.priority, this.completer);
}

// ═══════════════════ SERVICES ═══════════════════
class NotifSvc {
  static Future<void> push({required String type, required String title,
      String? body, String? relatedId}) async {
    final db = await AppDatabase.instance;
    await db.insert('notifications', {
      'id': const Uuid().v4(), 'type': type, 'title': title,
      'body': body, 'related_id': relatedId,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }
}

class PromotionSvc {
  static Future<void> evalAll() async {
    final db = await AppDatabase.instance;
    final cs = await db.query('characters', where: 'is_human = 0');
    for (final c in cs) await _try(c);
  }
  static Future<void> _try(Map<String, dynamic> c) async {
    final db = await AppDatabase.instance;
    final stars = c['stars'] as int;
    final curId = c['rank_id'] as String?;
    if (curId == null) return;
    final cur = await db.query('ranks', where: 'id = ?',
      whereArgs: [curId], limit: 1);
    if (cur.isEmpty) return;
    final lvl = cur.first['level'] as int;
    final next = await db.query('ranks', where: 'level > ?',
      whereArgs: [lvl], orderBy: 'level ASC', limit: 1);
    if (next.isEmpty) return;
    final n = next.first;
    if (stars < (n['min_stars'] as int)) return;
    final scope = n['unique_scope'] as String?;
    if (scope == 'team' && n['unique_slot'] != null) {
      final tid = c['team_id']; if (tid == null) return;
      if ((await db.query('characters', where: 'team_id = ? AND rank_id = ?',
        whereArgs: [tid, n['id']])).isNotEmpty) return;
    }
    if (scope == 'empire' && n['unique_slot'] != null) {
      final eid = c['empire_id']; if (eid == null) return;
      if ((await db.query('characters', where: 'empire_id = ? AND rank_id = ?',
        whereArgs: [eid, n['id']])).isNotEmpty) return;
    }
    await db.update('characters', {'rank_id': n['id']},
      where: 'id = ?', whereArgs: [c['id']]);
    await NotifSvc.push(type: 'promotion', title: 'ترقية',
      body: '${c['name']} → ${n['name']}', relatedId: c['id'] as String);
    await db.insert('audit_log', {'id': const Uuid().v4(),
      'actor_id': 'system', 'action': 'promote', 'target_type': 'character',
      'target_id': c['id'], 'details': '${c['name']} → ${n['name']}',
      'created_at': DateTime.now().millisecondsSinceEpoch});
  }
  static Future<void> award(String id, int d) async {
    final db = await AppDatabase.instance;
    await db.rawUpdate(
      'UPDATE characters SET stars = MAX(0, stars + ?) WHERE id = ?', [d, id]);
  }
}

class TaskSvc {
  static final _rng = Random();
  static const _t = ['مراجعة التقارير', 'إعداد خطة أسبوعية', 'تدريب عضو',
    'تحليل الأداء', 'تنظيم فعالية', 'توثيق الإنجازات'];
  static Future<void> assign() async {
    final db = await AppDatabase.instance;
    if ((await db.query('tasks', where: "status='pending'", limit: 20)).length < 10)
      await _gen();
    final ps = await db.query('tasks',
      where: "status='pending' AND assigned_character_id IS NULL", limit: 5);
    for (final t in ps) {
      final tid = t['team_id']; if (tid == null) continue;
      final el = await db.query('characters',
        where: 'team_id = ? AND is_human = 0 AND status IN ("active","participant")',
        whereArgs: [tid], limit: 20);
      if (el.isEmpty) continue;
      final c = el[_rng.nextInt(el.length)];
      await db.update('tasks', {
        'assigned_character_id': c['id'], 'status': 'in_progress',
        'started_at': DateTime.now().millisecondsSinceEpoch,
      }, where: 'id = ?', whereArgs: [t['id']]);
    }
    final ip = await db.query('tasks', where: "status='in_progress'", limit: 10);
    for (final t in ip) {
      final st = t['started_at'] as int?;
      if (st == null || DateTime.now().millisecondsSinceEpoch - st < 60000) continue;
      final ok = _rng.nextDouble() < 0.85;
      final cid = t['assigned_character_id'] as String?;
      if (ok) {
        await db.update('tasks', {'status': 'completed',
          'completed_at': DateTime.now().millisecondsSinceEpoch,
          'result': 'أُنجزت'}, where: 'id = ?', whereArgs: [t['id']]);
        if (cid != null) await PromotionSvc.award(cid, 3);
      } else {
        await db.update('tasks', {'status': 'failed',
          'completed_at': DateTime.now().millisecondsSinceEpoch,
          'result': 'فشل', 'assigned_character_id': null},
          where: 'id = ?', whereArgs: [t['id']]);
      }
    }
  }
  static Future<void> _gen() async {
    final db = await AppDatabase.instance;
    final ts = await db.query('teams', limit: 20);
    if (ts.isEmpty) return;
    final t = ts[_rng.nextInt(ts.length)];
    await db.insert('tasks', {'id': const Uuid().v4(),
      'title': _t[_rng.nextInt(_t.length)], 'description': 'مهمة تلقائية',
      'required_rank_level': 1, 'team_id': t['id'], 'region_id': t['region_id'],
      'status': 'pending', 'created_at': DateTime.now().millisecondsSinceEpoch});
  }
}

class ActivitySvc {
  static final _rng = Random();
  static Future<void> quizRound() async {
    final db = await AppDatabase.instance;
    final qs = await db.query('quizzes', limit: 100);
    if (qs.isEmpty) return;
    final q = qs[_rng.nextInt(qs.length)];
    final rms = await db.query('rooms',
      where: 'is_secret = 0 AND type = "chat"', limit: 10);
    if (rms.isEmpty) return;
    final rm = rms[_rng.nextInt(rms.length)];
    final ms = await db.rawQuery('''SELECT c.* FROM characters c
      JOIN room_members rm ON rm.character_id = c.id
      WHERE rm.room_id = ? AND c.is_human = 0 LIMIT 15''', [rm['id']]);
    if (ms.length < 2) return;
    final a = ms[_rng.nextInt(ms.length)];
    final b = ms[_rng.nextInt(ms.length)];
    if (a['id'] == b['id']) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('messages', {'id': const Uuid().v4(), 'room_id': rm['id'],
      'character_id': a['id'], 'content': '❓ ${q['question']}', 'created_at': now});
    await Future.delayed(const Duration(seconds: 2));
    final ok = _rng.nextDouble() < 0.7;
    await db.insert('messages', {'id': const Uuid().v4(), 'room_id': rm['id'],
      'character_id': b['id'],
      'content': ok ? '✅ ${q['answer']}' : '❌ ما أدري',
      'created_at': DateTime.now().millisecondsSinceEpoch});
    if (ok) await PromotionSvc.award(b['id'] as String, 2);
  }
}

class DecreeSvc {
  static Future<void> issue({required String title, required String content,
      required String by}) async {
    final db = await AppDatabase.instance;
    final id = const Uuid().v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('decrees', {'id': id, 'title': title, 'content': content,
      'status': 'new', 'issued_by': by, 'created_at': now});
    final rms = await db.query('rooms', where: 'type="decrees"', limit: 1);
    if (rms.isNotEmpty) await db.insert('messages', {'id': const Uuid().v4(),
      'room_id': rms.first['id'], 'character_id': by,
      'content': '📜 $title\n\n$content', 'created_at': now});
  }
  static Future<void> updateStatus(String id, String s) async {
    final db = await AppDatabase.instance;
    await db.update('decrees', {'status': s,
      'completed_at': s == 'completed' ? DateTime.now().millisecondsSinceEpoch : null},
      where: 'id = ?', whereArgs: [id]);
  }
}

class LawSvc {
  static Future<void> create({required String title, required String content}) async {
    final db = await AppDatabase.instance;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('laws', {'id': const Uuid().v4(), 'title': title,
      'content': content, 'status': 'active', 'effective_from': now,
      'version': 1, 'created_at': now});
  }
  static Future<void> toggle(String id) async {
    final db = await AppDatabase.instance;
    final r = await db.query('laws', where: 'id = ?', whereArgs: [id], limit: 1);
    if (r.isEmpty) return;
    final s = r.first['status'] == 'active' ? 'suspended' : 'active';
    await db.update('laws', {'status': s}, where: 'id = ?', whereArgs: [id]);
  }
}

class MemorySvc {
  static Future<void> refresh() async {
    final db = await AppDatabase.instance;
    final bs = await db.query('characters',
      where: 'is_human=0 AND status="active"', limit: 100);
    for (final b in bs) await _sum(b['id'] as String);
  }
  static Future<void> _sum(String id) async {
    final db = await AppDatabase.instance;
    final ms = await db.rawQuery('''SELECT m.content FROM messages m
      JOIN room_members rm ON rm.room_id = m.room_id
      WHERE rm.character_id = ? ORDER BY m.created_at DESC LIMIT 15''', [id]);
    if (ms.isEmpty) return;
    final t = ms.map((m) => (m['content'] as String).split(' ').take(3).join(' '))
      .take(5).join(' • ');
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('audit_log', {'id': 'mem_${id}_$now', 'actor_id': id,
      'action': 'memory_update', 'details': t, 'created_at': now});
  }
}

class CompetitionSvc {
  static final _rng = Random();
  static final _timers = <String, Timer>{};
  static Future<String> start({required String a, required String b, required int min}) async {
    final db = await AppDatabase.instance;
    final id = const Uuid().v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('competitions', {'id': id, 'team_a_id': a, 'team_b_id': b,
      'duration_minutes': min, 'status': 'running', 'started_at': now,
      'created_at': now});
    _run(id, a, b, min * 60);
    return id;
  }
  static void _run(String id, String a, String b, int total) {
    int el = 0;
    _timers[id] = Timer.periodic(const Duration(seconds: 5), (t) async {
      el += 5;
      if (el >= total) { t.cancel(); _timers.remove(id); await _finish(id, a, b); return; }
      await _ask(id, a, b);
    });
  }
  static Future<void> _ask(String id, String a, String b) async {
    final db = await AppDatabase.instance;
    final qs = await db.query('quizzes', limit: 50);
    if (qs.isEmpty) return;
    final tid = _rng.nextBool() ? a : b;
    final ms = await db.query('characters',
      where: 'team_id = ? AND is_human = 0 AND status="active"',
      whereArgs: [tid], limit: 10);
    if (ms.isEmpty) return;
    final r = ms[_rng.nextInt(ms.length)];
    final ok = _rng.nextDouble() < 0.6;
    final comp = await db.query('competitions', where: 'id = ?',
      whereArgs: [id], limit: 1);
    if (comp.isEmpty) return;
    final col = tid == a ? 'score_a' : 'score_b';
    await db.update('competitions',
      {col: (comp.first[col] as int) + (ok ? 2 : 0)},
      where: 'id = ?', whereArgs: [id]);
    if (ok) await PromotionSvc.award(r['id'] as String, 1);
  }
  static Future<void> _finish(String id, String a, String b) async {
    final db = await AppDatabase.instance;
    final c = await db.query('competitions', where: 'id = ?',
      whereArgs: [id], limit: 1);
    if (c.isEmpty) return;
    final sa = c.first['score_a'] as int, sb = c.first['score_b'] as int;
    final w = sa > sb ? a : sb > sa ? b : null;
    final tA = await db.query('teams', where: 'id = ?', whereArgs: [a], limit: 1);
    final tB = await db.query('teams', where: 'id = ?', whereArgs: [b], limit: 1);
    await db.update('competitions', {'status': 'completed',
      'ended_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?', whereArgs: [id]);
    final wn = w == a ? tA.first['name'] : w == b ? tB.first['name'] : 'تعادل';
    await NotifSvc.push(type: 'competition', title: 'انتهت مسابقة',
      body: 'الفائز: $wn ($sa-$sb)');
  }
  static Future<void> stop(String id) async {
    _timers[id]?.cancel(); _timers.remove(id);
    final db = await AppDatabase.instance;
    await db.update('competitions', {'status': 'cancelled'},
      where: 'id = ?', whereArgs: [id]);
  }
}

class ViolationSvc {
  static Future<void> record({required String charId,
      required String desc, String sev = 'minor'}) async {
    final db = await AppDatabase.instance;
    final now = DateTime.now().millisecondsSinceEpoch;
    final ls = await db.query('laws',
      where: 'status="active" AND effective_from <= ?',
      whereArgs: [now], orderBy: 'effective_from DESC', limit: 1);
    final lid = ls.isNotEmpty ? ls.first['id'] as String : null;
    final pen = {'minor': 2, 'moderate': 5, 'severe': 15}[sev] ?? 2;
    await db.insert('violations', {'id': const Uuid().v4(),
      'character_id': charId, 'law_id': lid, 'description': desc,
      'severity': sev, 'action_taken': 'خصم $pen نجمة', 'created_at': now});
    await PromotionSvc.award(charId, -pen);
    await NotifSvc.push(type: 'violation', title: 'مخالفة',
      body: '$desc (خصم $pen)');
  }
}

class MarketingSvc {
  static final _rng = Random();
  static const _n = ['سعد','منصور','عادل','عصام','غسان','جواد','نبيل','حسام',
    'رافت','صلاح','وصفي','هاني','فادي','جهاد','زكي','مروان'];
  static const _s = ['formal','casual','aggressive','helpful'];
  static Future<int> distribute() async {
    final db = await AppDatabase.instance;
    final count = 1 + _rng.nextInt(3);
    int added = 0;
    for (int i = 0; i < count; i++) {
      final ts = await db.rawQuery('''SELECT t.* FROM teams t
        JOIN regions r ON r.id = t.region_id
        JOIN empires e ON e.id = r.empire_id
        WHERE t.is_frozen=0 AND t.recruiting_open=1
          AND r.is_frozen=0 AND r.recruiting_open=1
          AND e.recruiting_open=1''');
      if (ts.isEmpty) continue;
      final t = ts[_rng.nextInt(ts.length)];
      final reg = await db.query('regions',
        where: 'id = ?', whereArgs: [t['region_id']], limit: 1);
      if (reg.isEmpty) continue;
      final eid = reg.first['empire_id'] as String;
      final mr = await db.query('ranks', where: 'level=1', limit: 1);
      if (mr.isEmpty) continue;
      final bid = const Uuid().v4();
      final name = _n[_rng.nextInt(_n.length)];
      await db.insert('characters', {'id': bid,
        'name': '$name-${DateTime.now().millisecond}',
        'personality': 'عضو تسويق', 'style': _s[_rng.nextInt(_s.length)],
        'is_human': 0, 'empire_id': eid, 'region_id': t['region_id'],
        'team_id': t['id'], 'rank_id': mr.first['id'], 'stars': 0,
        'status': 'active', 'created_at': DateTime.now().millisecondsSinceEpoch});
      added++;
      final gr = await db.query('rooms',
        where: 'type="chat" AND empire_id = ?', whereArgs: [eid], limit: 1);
      if (gr.isNotEmpty) await db.insert('room_members',
        {'room_id': gr.first['id'], 'character_id': bid,
          'joined_at': DateTime.now().millisecondsSinceEpoch},
        conflictAlgorithm: ConflictAlgorithm.ignore);
      await NotifSvc.push(type: 'recruitment', title: 'عضو جديد',
        body: '$name انضم إلى ${t['name']}');
    }
    return added;
  }
}

class LeaderboardSvc {
  static Future<List<Map<String, dynamic>>> teams() async {
    final db = await AppDatabase.instance;
    return db.rawQuery('''SELECT t.id, t.name, r.name region_name,
      COUNT(c.id) members, COALESCE(SUM(c.stars),0) total_stars
      FROM teams t JOIN regions r ON r.id = t.region_id
      LEFT JOIN characters c ON c.team_id = t.id AND c.is_human = 0
      GROUP BY t.id ORDER BY total_stars DESC LIMIT 50''');
  }
  static Future<List<Map<String, dynamic>>> empires() async {
    final db = await AppDatabase.instance;
    return db.rawQuery('''SELECT e.id, e.name,
      (SELECT COUNT(*) FROM characters c WHERE c.empire_id = e.id AND c.is_human=0) members,
      COALESCE((SELECT SUM(c.stars) FROM characters c WHERE c.empire_id = e.id AND c.is_human=0),0) total_stars
      FROM empires e ORDER BY total_stars DESC LIMIT 50''');
  }
  static Future<List<Map<String, dynamic>>> members() async {
    final db = await AppDatabase.instance;
    return db.rawQuery('''SELECT c.id, c.name, c.stars, r.name rank_name,
      t.name team_name FROM characters c
      LEFT JOIN ranks r ON r.id = c.rank_id
      LEFT JOIN teams t ON t.id = c.team_id
      WHERE c.is_human=0 ORDER BY c.stars DESC LIMIT 100''');
  }
}

// ═══════════════════ SEED ═══════════════════
class SeedData {
  static Future<void> ensure() async {
    final db = await AppDatabase.instance;
    if ((await db.query('empires', limit: 1)).isNotEmpty) return;
    const u = Uuid();
    final now = DateTime.now().millisecondsSinceEpoch;
    const ranks = [
      ('عضو',1,0,null,null),('عضو نشيط',2,10,null,null),
      ('عضو متميز',3,25,null,null),('مساعد',4,45,null,null),
      ('مشرف',5,75,null,null),('مشرف أول',6,110,null,null),
      ('نائب مشرف',7,150,null,null),
      ('رئيس فريق',8,200,'team','team_head'),
      ('نائب رئيس فريق',9,230,'team','team_vice'),
      ('مستشار 1',10,240,'empire','advisor_1'),
      ('مستشار 2',11,300,'empire','advisor_2'),
      ('نائب إمبراطور',12,1000,null,null),
    ];
    final rankIds = <String, String>{};
    for (final r in ranks) {
      final id = u.v4();
      await db.insert('ranks', {'id': id, 'name': r.$1, 'level': r.$2,
        'min_stars': r.$3, 'unique_scope': r.$4, 'unique_slot': r.$5,
        'sort_order': r.$2});
      rankIds[r.$1] = id;
    }
    final eid = u.v4(), empId = u.v4();
    await db.insert('characters', {'id': empId, 'name': 'الإمبراطور',
      'is_human': 1, 'style': 'formal', 'status': 'active', 'stars': 9999,
      'created_at': now});
    await db.insert('empires', {'id': eid, 'name': 'الإمبراطورية الأولى',
      'description': 'إمبراطوريتك', 'emperor_id': empId,
      'is_human_empire': 1, 'created_at': now});
    await db.update('characters', {'empire_id': eid}, where: 'id = ?', whereArgs: [empId]);
    for (final name in ['إمبراطورية الشمال','إمبراطورية الجنوب','إمبراطورية الشرق']) {
      final oe = u.v4(), oeEmp = u.v4();
      await db.insert('characters', {'id': oeEmp, 'name': 'إمبراطور $name',
        'is_human': 0, 'style': 'formal', 'status': 'active', 'stars': 5000,
        'empire_id': oe, 'created_at': now});
      await db.insert('empires', {'id': oe, 'name': name,
        'emperor_id': oeEmp, 'is_human_empire': 0, 'created_at': now});
      for (int i = 0; i < 2; i++) {
        final rid = u.v4();
        await db.insert('regions', {'id': rid, 'empire_id': oe,
          'name': 'إقليم $name ${i+1}', 'created_at': now});
        for (int j = 0; j < 2; j++) {
          final tid = u.v4();
          await db.insert('teams', {'id': tid, 'region_id': rid,
            'name': 'فريق $name ${i+1}-${j+1}', 'created_at': now});
          for (int k = 0; k < 3; k++) {
            await db.insert('characters', {'id': u.v4(),
              'name': 'عضو-${i+1}-${j+1}-${k+1}',
              'style': ['formal','casual','aggressive','helpful'][(i+j+k)%4],
              'is_human': 0, 'empire_id': oe, 'region_id': rid,
              'team_id': tid, 'rank_id': rankIds['عضو'],
              'stars': 5+k*3, 'status': 'active', 'created_at': now});
          }
        }
      }
    }
    final myRegs = [('المماليك','فرسان الانضباط'),('الأساطير','أرض الأساطير')];
    final myRids = <String>[];
    for (final r in myRegs) {
      final rid = u.v4(); myRids.add(rid);
      await db.insert('regions', {'id': rid, 'empire_id': eid,
        'name': r.$1, 'description': r.$2, 'created_at': now});
    }
    final teamsSpec = [
      (myRids[0], ['الفرسان','الصقور','الحرس','النخبة']),
      (myRids[1], ['التنين','العمالقة','الظلال','الأبطال']),
    ];
    final allTids = <String>[];
    for (final g in teamsSpec) {
      for (final tn in g.$2) {
        final tid = u.v4(); allTids.add(tid);
        await db.insert('teams', {'id': tid, 'region_id': g.$1,
          'name': tn, 'created_at': now});
      }
    }
    final names = ['زياد','خالد','طارق','سالم','فهد','ياسر','عمر','بلال',
      'حمزة','أنس','نادر','رامي','كريم','أمير','وليد','سيف',
      'ماجد','راشد','حسن','علي','مصطفى','يوسف','إبراهيم','عبدالله'];
    final styles = ['formal','casual','aggressive','helpful'];
    int idx = 0;
    for (final tid in allTids) {
      final tr = await db.query('teams', where: 'id = ?', whereArgs: [tid], limit: 1);
      final rid = tr.first['region_id'] as String;
      for (int i = 0; i < 3; i++) {
        await db.insert('characters', {'id': u.v4(),
          'name': names[idx % names.length], 'style': styles[idx % 4],
          'personality': 'شخصية مستقلة', 'is_human': 0, 'empire_id': eid,
          'region_id': rid, 'team_id': tid, 'rank_id': rankIds['عضو'],
          'stars': idx % 15, 'status': 'active', 'created_at': now});
        idx++;
      }
    }
    final rooms = [
      (u.v4(),'غرفة الإمبراطورية','chat',0),
      (u.v4(),'مجلس نواب الإمبراطور','parliament',0),
      (u.v4(),'مجلس الشيوخ السري','senate',1),
      (u.v4(),'الديوان الإمبراطوري للقرارات','decrees',0),
      (u.v4(),'مجموعة تسويق الإمبراطوريات','marketing',0),
      (u.v4(),'مجموعة تسويق الفرق','team_marketing',0),
    ];
    for (final r in rooms) {
      await db.insert('rooms', {'id': r.$1, 'name': r.$2, 'type': r.$3,
        'empire_id': eid, 'is_secret': r.$4, 'created_at': now});
      await db.insert('room_members', {'room_id': r.$1,
        'character_id': empId, 'joined_at': now});
    }
    final bots = await db.query('characters',
      where: 'is_human=0 AND empire_id = ?', whereArgs: [eid]);
    for (final b in bots) await db.insert('room_members',
      {'room_id': rooms[0].$1, 'character_id': b['id'], 'joined_at': now});
    final heads = await db.rawQuery('''SELECT id FROM characters
      WHERE empire_id = ? AND is_human = 0 ORDER BY stars DESC LIMIT 5''', [eid]);
    for (final h in heads) await db.insert('room_members',
      {'room_id': rooms[1].$1, 'character_id': h['id'], 'joined_at': now});
    final sen = await db.rawQuery('''SELECT id FROM characters
      WHERE empire_id = ? AND is_human = 0 ORDER BY stars DESC LIMIT 3 OFFSET 5''', [eid]);
    for (final s in sen) await db.insert('room_members',
      {'room_id': rooms[2].$1, 'character_id': s['id'], 'joined_at': now});
    const quizzes = [
      ('عاصمة الإمبراطورية الرومانية؟','روما'),('أول إمبراطور روماني؟','أغسطس'),
      ('أيام السنة الميلادية؟','365'),('أكبر كوكب؟','المشتري'),
      ('أطول سلسلة جبال؟','الأنديز'),('مؤلف رواية البؤساء؟','فيكتور هوجو'),
      ('الغاز الأكثر وفرة في الغلاف الجوي؟','النيتروجين'),
      ('عام سقوط الأندلس؟','1492'),('عاصمة اليابان؟','طوكيو'),
      ('مؤسس علم الجبر؟','الخوارزمي'),('أسرع حيوان بري؟','الفهد'),
      ('عدد لاعبي كرة القدم؟','11'),('أعمق نقطة في المحيطات؟','ماريانا'),
      ('قائد معركة حطين؟','صلاح الدين'),('أطول نهر؟','النيل'),
      ('وحدة قياس القوة؟','النيوتن'),('مؤلف القانون في الطب؟','ابن سينا'),
      ('أكبر قارة؟','آسيا'),('عام تأسيس الأمم المتحدة؟','1945'),
      ('الشاعر الملقب بأمير الشعراء؟','أحمد شوقي'),
      ('اللغة الأكثر تحدثاً؟','الصينية'),('أسنان الإنسان البالغ؟','32'),
      ('أعلى جبل؟','إيفرست'),('مكتشف قانون الجذب؟','إسحاق نيوتن'),
      ('أصغر دولة؟','الفاتيكان'),('عام معركة بدر؟','624م'),
      ('أقدم مسجد؟','قباء'),('أول خليفة أموي؟','معاوية'),
      ('وحدة قياس الحرارة؟','كلفن'),('عاصمة فرنسا؟','باريس'),
    ];
    for (int i = 0; i < quizzes.length; i++) {
      await db.insert('quizzes', {'id': u.v4(), 'question': quizzes[i].$1,
        'answer': quizzes[i].$2, 'category': 'عام',
        'difficulty': (i%3)+1, 'created_at': now});
    }
    await db.insert('laws', {'id': u.v4(), 'title': 'قانون الانضباط العام',
      'content': 'يلتزم كل عضو باحترام رؤسائه.', 'status': 'active',
      'effective_from': now, 'version': 1, 'created_at': now});
    await db.insert('notifications', {'id': u.v4(), 'type': 'system',
      'title': 'مرحباً بك', 'body': 'عالمك جاهز. اضغط تشغيل لبدء النشاط.',
      'created_at': now});
  }
}

// ═══════════════════ WORLD CONTROLLER ═══════════════════
class WorldController extends ChangeNotifier {
  final AiQueue _queue;
  final _uuid = const Uuid();
  final _rng = Random();
  bool _running = false;
  Timer? _chat, _quiz, _task;
  String? _activeRoom;
  int _speed = 3;
  WorldController(this._queue);
  bool get isRunning => _running;
  int get speed => _speed;
  void setActiveRoom(String? id) => _activeRoom = id;
  void setSpeed(int l) { _speed = l.clamp(1,6); notifyListeners();
    if (_running) _restart(); }
  Future<void> start() async {
    if (_running) return;
    _running = true;
    final db = await AppDatabase.instance;
    await db.update('world_state', {'is_running': 1}, where: 'id=1');
    _restart(); notifyListeners();
  }
  Future<void> stop() async {
    _running = false;
    _chat?.cancel(); _quiz?.cancel(); _task?.cancel();
    final db = await AppDatabase.instance;
    await db.update('world_state', {'is_running': 0}, where: 'id=1');
    notifyListeners();
  }
  void pauseForBackground() { _chat?.cancel(); _quiz?.cancel(); _task?.cancel(); }
  void resumeFromBackground() { if (_running) _restart(); }
  void _restart() {
    _chat?.cancel(); _quiz?.cancel(); _task?.cancel();
    final s = const {1:60,2:30,3:15,4:10,5:5,6:3}[_speed] ?? 15;
    _chat = Timer.periodic(Duration(seconds: s), (_) => _chatTick());
    _quiz = Timer.periodic(Duration(seconds: s*4), (_) => _quizTick());
    _task = Timer.periodic(Duration(seconds: s*6), (_) => _taskTick());
  }
  Future<void> _chatTick() async {
    if (!_running || _queue.isBusy) return;
    final db = await AppDatabase.instance;
    String? rid = _activeRoom;
    if (rid == null) {
      final rs = await db.query('rooms', where: 'is_secret=0',
        orderBy: 'created_at ASC', limit: 20);
      if (rs.isEmpty) return;
      rid = rs[_rng.nextInt(rs.length)]['id'] as String;
    }
    final ms = await db.rawQuery('''SELECT c.* FROM characters c
      JOIN room_members rm ON rm.character_id = c.id
      WHERE rm.room_id = ? AND c.is_human=0
        AND c.status IN ('active','participant') LIMIT 20''', [rid]);
    if (ms.isEmpty) return;
    final c = ms[_rng.nextInt(ms.length)];
    try {
      final r = await _queue.enqueue(characterId: c['id'] as String,
        roomId: rid, priority: rid == _activeRoom ? 10 : 5);
      if (r.text.trim().isEmpty) return;
      final now = DateTime.now().millisecondsSinceEpoch;
      await db.insert('messages', {'id': _uuid.v4(), 'room_id': rid,
        'character_id': c['id'], 'content': r.text, 'created_at': now});
      notifyListeners();
    } catch (_) {}
  }
  Future<void> _quizTick() async {
    if (!_running) return;
    await ActivitySvc.quizRound(); notifyListeners();
  }
  Future<void> _taskTick() async {
    if (!_running) return;
    await TaskSvc.assign();
    await PromotionSvc.evalAll();
    await MemorySvc.refresh();
    if (_rng.nextInt(5) == 0) await MarketingSvc.distribute();
    notifyListeners();
  }
}

// ═══════════════════ PROVIDERS ═══════════════════
final aiEngineProvider = Provider<AiEngine>((_) => TemplateAiEngine());
final aiQueueProvider = Provider<AiQueue>((r) => AiQueue(r.read(aiEngineProvider)));
final worldProvider = ChangeNotifierProvider<WorldController>(
  (r) => WorldController(r.read(aiQueueProvider)));

// ═══════════════════ MAIN APP ═══════════════════
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.instance;
  await SeedData.ensure();
  runApp(const ProviderScope(child: EmpiresApp()));
}

class EmpiresApp extends ConsumerStatefulWidget {
  const EmpiresApp({super.key});
  @override
  ConsumerState<EmpiresApp> createState() => _AppS();
}
class _AppS extends ConsumerState<EmpiresApp> with WidgetsBindingObserver {
  @override
  void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); }
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    final w = ref.read(worldProvider);
    if (s == AppLifecycleState.paused || s == AppLifecycleState.detached)
      w.pauseForBackground();
    else if (s == AppLifecycleState.resumed) w.resumeFromBackground();
  }
  @override
  void dispose() { WidgetsBinding.instance.removeObserver(this); super.dispose(); }
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'الإمبراطوريات', debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true, brightness: Brightness.dark,
      scaffoldBackgroundColor: Pal.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Pal.gold, brightness: Brightness.dark,
        primary: Pal.gold, secondary: Pal.purple, surface: Pal.surface,
        error: Pal.crimson,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Pal.bg, elevation: 0, scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Pal.text, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: Pal.gold),
      ),
      cardTheme: CardThemeData(
        color: Pal.card, elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Pal.border, width: 1),
        ),
      ),
      textTheme: TextTheme(
        bodyMedium: TextStyle(color: Pal.text),
        bodySmall: TextStyle(color: Pal.textDim),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: Pal.card,
        hintStyle: TextStyle(color: Pal.textDim),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: Pal.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: Pal.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: Pal.gold, width: 1.5),
        ),
      ),
    ),
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    builder: (c, ch) => Directionality(textDirection: TextDirection.rtl, child: ch!),
    home: const ChatListPage(),
  );
}

// ═══════════════════ CHAT LIST ═══════════════════
class ChatListPage extends ConsumerStatefulWidget {
  const ChatListPage({super.key});
  @override
  ConsumerState<ChatListPage> createState() => _ChatListState();
}
class _ChatListState extends ConsumerState<ChatListPage> {
  List<Map<String, dynamic>> _rooms = [];
  String? _humanId;
  bool _loading = true;
  String _empireName = 'الإمبراطورية';
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final db = await AppDatabase.instance;
    final h = await db.query('characters', where: 'is_human=1', limit: 1);
    if (h.isEmpty) return;
    _humanId = h.first['id'] as String;
    final e = await db.query('empires', where: 'is_human_empire=1', limit: 1);
    if (e.isNotEmpty) _empireName = e.first['name'] as String;
    final all = await db.query('rooms', orderBy: 'created_at ASC');
    final vis = <Map<String, dynamic>>[];
    for (final r in all) {
      final m = await db.query('room_members',
        where: 'room_id = ?', whereArgs: [r['id']]);
      if (m.any((e) => e['character_id'] == _humanId)) vis.add(r);
    }
    if (mounted) setState(() { _rooms = vis; _loading = false; });
  }
  Future<int> _cnt(String id) async {
    final db = await AppDatabase.instance;
    return ((await db.rawQuery(
      'SELECT COUNT(*) c FROM room_members WHERE room_id = ?', [id])).first['c']) as int;
  }
  Future<String> _last(String id) async {
    final db = await AppDatabase.instance;
    final r = await db.query('messages', where: 'room_id = ?',
      whereArgs: [id], orderBy: 'created_at DESC', limit: 1);
    if (r.isEmpty) return 'لا رسائل بعد';
    final c = r.first['content'] as String;
    return c.length > 55 ? '${c.substring(0, 55)}…' : c;
  }
  Future<int> _unread() async {
    final db = await AppDatabase.instance;
    return (await db.query('notifications', where: 'is_read=0')).length;
  }
  @override
  Widget build(BuildContext context) {
    final w = ref.watch(worldProvider);
    return Scaffold(
      body: SafeArea(child: Column(children: [
        _buildHeader(w),
        Expanded(child: _loading
          ? Center(child: CircularProgressIndicator(color: Pal.gold))
          : RefreshIndicator(
              onRefresh: _load, color: Pal.gold,
              backgroundColor: Pal.card,
              child: ListView.builder(
                padding: EdgeInsets.symmetric(vertical: 8),
                itemCount: _rooms.length,
                itemBuilder: (c, i) => _roomTile(_rooms[i]),
              ))),
      ])),
    );
  }

  Widget _buildHeader(WorldController w) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Pal.goldLight, Pal.gold]),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Pal.gold.withOpacity(0.5), blurRadius: 14, offset: Offset(0, 4))],
            ),
            child: Icon(Icons.castle, color: Color(0xFF1A1A24), size: 22),
          ),
          SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_empireName, style: TextStyle(
              color: Pal.text, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 0.3,
            )),
            Text('الإمبراطوريات', style: TextStyle(
              color: Pal.gold, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2,
            )),
          ])),
          FutureBuilder<int>(future: _unread(), builder: (_, s) {
            final count = s.data ?? 0;
            return _headerIcon(
              Icons.notifications_none_rounded,
              count > 0 ? count.toString() : null,
              () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => const NotificationsPage(),
              )).then((_) => setState(() {})),
            );
          }),
          SizedBox(width: 8),
          _headerIcon(Icons.dashboard_customize_outlined, null,
            () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => const CommandCenterPage(),
            )).then((_) => _load())),
        ]),
        SizedBox(height: 14),
        _worldToggle(w),
      ]),
    );
  }

  Widget _headerIcon(IconData icon, String? badge, VoidCallback onTap) {
    return Stack(clipBehavior: Clip.none, children: [
      Material(color: Colors.transparent, child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Pal.card, borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Pal.border, width: 1),
          ),
          child: Icon(icon, color: Pal.text, size: 20),
        ),
      )),
      if (badge != null) Positioned(
        top: -4, right: -4,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          constraints: BoxConstraints(minWidth: 18),
          decoration: BoxDecoration(
            color: Pal.crimson, shape: BoxShape.circle,
            border: Border.all(color: Pal.bg, width: 2),
          ),
          child: Text(badge, textAlign: TextAlign.center, style: TextStyle(
            color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900,
          )),
        ),
      ),
    ]);
  }

  Widget _worldToggle(WorldController w) {
    return GestureDetector(
      onTap: () async {
        w.isRunning ? await w.stop() : await w.start();
        if (mounted) setState(() {});
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: w.isRunning
              ? [Pal.emerald.withOpacity(0.22), Pal.emerald.withOpacity(0.06)]
              : [Pal.crimson.withOpacity(0.22), Pal.crimson.withOpacity(0.06)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: w.isRunning ? Pal.emerald.withOpacity(0.5) : Pal.crimson.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        child: Row(children: [
          AnimatedContainer(
            duration: Duration(milliseconds: 300),
            width: 10, height: 10,
            decoration: BoxDecoration(
              color: w.isRunning ? Pal.emerald : Pal.crimson,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(
                color: (w.isRunning ? Pal.emerald : Pal.crimson).withOpacity(0.7),
                blurRadius: 10,
              )],
            ),
          ),
          SizedBox(width: 10),
          Expanded(child: Text(
            w.isRunning ? 'العالم يعمل الآن' : 'العالم متوقف',
            style: TextStyle(
              color: w.isRunning ? Pal.emerald : Pal.crimson,
              fontSize: 13, fontWeight: FontWeight.w700,
            ),
          )),
          Icon(
            w.isRunning ? Icons.pause_circle_filled : Icons.play_circle_filled,
            color: w.isRunning ? Pal.emerald : Pal.crimson, size: 26,
          ),
        ]),
      ),
    );
  }

  Widget _roomTile(Map<String, dynamic> r) {
    final sec = (r['is_secret'] as int) == 1;
    final type = r['type'] as String;
    final icon = type == 'senate' ? Icons.shield_moon
      : type == 'parliament' ? Icons.account_balance
      : type == 'decrees' ? Icons.gavel
      : type == 'marketing' ? Icons.trending_up
      : type == 'team_marketing' ? Icons.campaign
      : Icons.forum_rounded;
    final gradient = type == 'senate' ? [Pal.purple, Color(0xFF5B21B6)]
      : type == 'parliament' ? [Pal.goldLight, Pal.gold]
      : type == 'decrees' ? [Pal.crimson, Color(0xFF991B1B)]
      : type == 'marketing' ? [Pal.sky, Color(0xFF1D4ED8)]
      : type == 'team_marketing' ? [Pal.emerald, Color(0xFF047857)]
      : [Pal.purple, Pal.sky];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(color: Colors.transparent, child: InkWell(
        onTap: () async {
          ref.read(worldProvider).setActiveRoom(r['id'] as String);
          await Navigator.push(context, MaterialPageRoute(
            builder: (_) => ChatRoomPage(
              roomId: r['id'] as String, roomName: r['name'] as String,
              humanId: _humanId!)));
          ref.read(worldProvider).setActiveRoom(null);
          _load();
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Pal.card, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Pal.border, width: 1),
          ),
          child: Row(children: [
            Container(
              width: 50, height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: gradient),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(
                  color: gradient.first.withOpacity(0.4),
                  blurRadius: 10, offset: Offset(0, 4),
                )],
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(r['name'] as String, style: TextStyle(
                  color: Pal.text, fontSize: 15, fontWeight: FontWeight.w800,
                ))),
                if (sec) Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Pal.gold.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(Icons.lock, size: 11, color: Pal.gold),
                ),
              ]),
              SizedBox(height: 4),
              FutureBuilder<String>(future: _last(r['id'] as String), builder: (_, s) =>
                Text(s.data ?? '…', maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Pal.textDim, fontSize: 12.5, fontWeight: FontWeight.w500))),
            ])),
            SizedBox(width: 8),
            FutureBuilder<int>(future: _cnt(r['id'] as String), builder: (_, s) =>
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Pal.surface, borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Pal.border, width: 1),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.people_alt_outlined, size: 12, color: Pal.textDim),
                  SizedBox(width: 4),
                  Text('${s.data ?? 0}', style: TextStyle(
                    color: Pal.text, fontSize: 11, fontWeight: FontWeight.w700,
                  )),
                ]),
              )),
          ]),
        ),
      )),
    );
  }
}

// ═══════════════════ CHAT ROOM ═══════════════════
class ChatRoomPage extends ConsumerStatefulWidget {
  final String roomId, roomName, humanId;
  const ChatRoomPage({super.key, required this.roomId,
    required this.roomName, required this.humanId});
  @override
  ConsumerState<ChatRoomPage> createState() => _ChatRoomState();
}
class _ChatRoomState extends ConsumerState<ChatRoomPage> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final _uuid = const Uuid();
  List<Map<String, dynamic>> _msgs = [];
  final Map<String, Map<String, dynamic>> _chars = {};
  final Map<String, Map<String, dynamic>> _ranks = {};
  bool _loading = true;
  bool _sending = false;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final db = await AppDatabase.instance;
    final ms = await db.query('messages', where: 'room_id = ?',
      whereArgs: [widget.roomId], orderBy: 'created_at DESC', limit: 100);
    final ids = ms.map((m) => m['character_id']).toSet().toList();
    if (ids.isNotEmpty) {
      final ph = List.filled(ids.length, '?').join(',');
      final cs = await db.query('characters', where: 'id IN ($ph)', whereArgs: ids);
      for (final c in cs) _chars[c['id'] as String] = c;
      final rids = cs.map((c) => c['rank_id']).whereType<String>().toSet().toList();
      if (rids.isNotEmpty) {
        final ph2 = List.filled(rids.length, '?').join(',');
        final rs = await db.query('ranks', where: 'id IN ($ph2)', whereArgs: rids);
        for (final r in rs) _ranks[r['id'] as String] = r;
      }
    }
    if (!mounted) return;
    setState(() { _msgs = ms.reversed.toList(); _loading = false; });
    _bottom();
  }

  void _bottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) _scroll.animateTo(
      _scroll.position.maxScrollExtent,
      duration: Duration(milliseconds: 280), curve: Curves.easeOut);
  });

  Future<void> _send() async {
    final t = _ctrl.text.trim();
    if (t.isEmpty || _sending) return;
    _ctrl.clear();
    setState(() => _sending = true);
    final db = await AppDatabase.instance;
    final m = {'id': _uuid.v4(), 'room_id': widget.roomId,
      'character_id': widget.humanId, 'content': t,
      'created_at': DateTime.now().millisecondsSinceEpoch};
    await db.insert('messages', m);
    setState(() { _msgs.add(m); _sending = false; });
    _bottom();
    await Future.delayed(Duration(milliseconds: 500));
    final ms = await db.rawQuery('''SELECT c.* FROM characters c
      JOIN room_members rm ON rm.character_id = c.id
      WHERE rm.room_id = ? AND c.is_human=0 AND c.status='active'
      ORDER BY RANDOM() LIMIT 1''', [widget.roomId]);
    if (ms.isEmpty) return;
    final bot = ms.first;
    final q = ref.read(aiQueueProvider);
    final r = await q.enqueue(characterId: bot['id'] as String,
      roomId: widget.roomId, priority: 10);
    if (r.text.isEmpty) return;
    final rep = {'id': _uuid.v4(), 'room_id': widget.roomId,
      'character_id': bot['id'], 'content': r.text,
      'created_at': DateTime.now().millisecondsSinceEpoch};
    await db.insert('messages', rep);
    _chars[bot['id'] as String] = bot;
    await PromotionSvc.award(bot['id'] as String, 1);
    if (!mounted) return;
    setState(() => _msgs.add(rep));
    _bottom();
  }

  @override
  Widget build(BuildContext context) {
    final w = ref.watch(worldProvider);
    ref.listen(worldProvider, (_, __) => _load());
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Expanded(child: Text(widget.roomName, overflow: TextOverflow.ellipsis)),
        ]),
        actions: [
          GestureDetector(
            onTap: () async {
              w.isRunning ? await w.stop() : await w.start();
            },
            child: Container(
              margin: EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              padding: EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: (w.isRunning ? Pal.emerald : Pal.crimson).withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: (w.isRunning ? Pal.emerald : Pal.crimson).withOpacity(0.5), width: 1),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 8, height: 8,
                  decoration: BoxDecoration(
                    color: w.isRunning ? Pal.emerald : Pal.crimson,
                    shape: BoxShape.circle)),
                SizedBox(width: 6),
                Icon(w.isRunning ? Icons.pause : Icons.play_arrow,
                  color: w.isRunning ? Pal.emerald : Pal.crimson, size: 16),
              ]),
            ),
          ),
          SizedBox(width: 6),
        ],
      ),
      body: Column(children: [
        Expanded(child: _loading
          ? Center(child: CircularProgressIndicator(color: Pal.gold))
          : _msgs.isEmpty
            ? EmptyState(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'لا رسائل بعد',
                subtitle: 'ابدأ المحادثة مع الإمبراطورية')
            : ListView.builder(
                controller: _scroll,
                padding: EdgeInsets.symmetric(vertical: 8),
                itemCount: _msgs.length,
                itemBuilder: (c, i) {
                  final m = _msgs[i];
                  return MessageBubble(
                    msg: m,
                    char: _chars[m['character_id']],
                    rank: _ranks[_chars[m['character_id']]?['rank_id']],
                  );
                })),
        _buildComposer(),
      ]),
    );
  }

  Widget _buildComposer() {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.fromLTRB(12, 8, 12, 12),
        decoration: BoxDecoration(
          color: Pal.bg,
          border: Border(top: BorderSide(color: Pal.border, width: 1)),
        ),
        child: Row(children: [
          Expanded(child: TextField(
            controller: _ctrl,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _send(),
            style: TextStyle(color: Pal.text, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'اكتب رسالة…',
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          )),
          SizedBox(width: 10),
          GestureDetector(
            onTap: _sending ? null : _send,
            child: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              width: 48, height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Pal.goldLight, Pal.gold]),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(
                  color: Pal.gold.withOpacity(0.5),
                  blurRadius: 14, offset: Offset(0, 4),
                )],
              ),
              child: _sending
                ? Padding(padding: EdgeInsets.all(14),
                    child: CircularProgressIndicator(color: Color(0xFF1A1A24), strokeWidth: 2))
                : Icon(Icons.send_rounded, color: Color(0xFF1A1A24), size: 22),
            ),
          ),
        ]),
      ),
    );
  }
}

// ═══════════════════ COMMAND CENTER ═══════════════════
class CommandCenterPage extends ConsumerWidget {
  const CommandCenterPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = ref.watch(worldProvider);
    return Scaffold(
      appBar: AppBar(title: Text('مركز القيادة')),
      body: ListView(padding: EdgeInsets.all(16), children: [
        _sectionTitle('التحكم بالعالم', Icons.power_settings_new, Pal.emerald),
        _grid([
          CommandTile(
            label: w.isRunning ? 'إيقاف العالم' : 'تشغيل العالم',
            icon: w.isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
            colors: w.isRunning ? [Pal.crimson, Color(0xFF991B1B)] : [Pal.emerald, Color(0xFF047857)],
            onTap: () async {
              w.isRunning ? await w.stop() : await w.start();
            }),
          CommandTile(
            label: 'إعادة تسمية',
            icon: Icons.edit_rounded,
            colors: [Pal.sky, Color(0xFF1D4ED8)],
            onTap: () => _rename(context)),
          CommandTile(
            label: 'إعادة ضبط',
            icon: Icons.delete_forever_rounded,
            colors: [Pal.crimson, Color(0xFF991B1B)],
            onTap: () => _reset(context)),
        ]),
        SizedBox(height: 8),
        _sectionTitle('سرعة النشاط', Icons.speed_rounded, Pal.gold),
        _speedPicker(w),
        SizedBox(height: 16),
        _sectionTitle('الإدارة', Icons.admin_panel_settings_rounded, Pal.purple),
        _grid([
          CommandTile(label: 'الأقاليم', icon: Icons.map_rounded,
            colors: [Pal.goldLight, Pal.gold],
            onTap: () => _go(context, const RegionsPage())),
          CommandTile(label: 'الفرق', icon: Icons.groups_rounded,
            colors: [Pal.purple, Color(0xFF5B21B6)],
            onTap: () => _go(context, const TeamsPage())),
          CommandTile(label: 'الأعضاء', icon: Icons.people_alt_rounded,
            colors: [Pal.sky, Color(0xFF1D4ED8)],
            onTap: () => _go(context, const MembersPage())),
          CommandTile(label: 'المجالس', icon: Icons.account_balance_rounded,
            colors: [Pal.emerald, Color(0xFF047857)],
            onTap: () => _go(context, const CouncilsPage())),
          CommandTile(label: 'البوتات', icon: Icons.smart_toy_rounded,
            colors: [Pal.goldLight, Pal.gold],
            onTap: () => _go(context, const BotControlPage())),
          CommandTile(label: 'التجنيد', icon: Icons.group_add_rounded,
            colors: [Pal.emerald, Color(0xFF047857)],
            onTap: () => _go(context, const RecruitmentPage())),
        ]),
        SizedBox(height: 16),
        _sectionTitle('القرارات والقوانين', Icons.gavel_rounded, Pal.crimson),
        _grid([
          CommandTile(label: 'قرار جديد', icon: Icons.add_task_rounded,
            colors: [Pal.goldLight, Pal.gold],
            onTap: () => _newDecree(context)),
          CommandTile(label: 'القرارات', icon: Icons.list_alt_rounded,
            colors: [Pal.crimson, Color(0xFF991B1B)],
            onTap: () => _go(context, const DecreesPage())),
          CommandTile(label: 'قانون جديد', icon: Icons.library_add_rounded,
            colors: [Pal.emerald, Color(0xFF047857)],
            onTap: () => _newLaw(context)),
          CommandTile(label: 'القوانين', icon: Icons.menu_book_rounded,
            colors: [Pal.sky, Color(0xFF1D4ED8)],
            onTap: () => _go(context, const LawsPage())),
        ]),
        SizedBox(height: 16),
        _sectionTitle('البطولات والإحصائيات', Icons.emoji_events_rounded, Pal.gold),
        _grid([
          CommandTile(label: 'المسابقات', icon: Icons.sports_kabaddi_rounded,
            colors: [Pal.goldLight, Pal.gold],
            onTap: () => _go(context, const CompetitionsPage())),
          CommandTile(label: 'الإحصائيات', icon: Icons.insights_rounded,
            colors: [Pal.purple, Color(0xFF5B21B6)],
            onTap: () => _go(context, const StatsPage())),
          CommandTile(label: 'التصنيفات', icon: Icons.leaderboard_rounded,
            colors: [Pal.emerald, Color(0xFF047857)],
            onTap: () => _go(context, const LeaderboardPage())),
        ]),
        SizedBox(height: 16),
        _sectionTitle('الأمن والرقابة', Icons.security_rounded, Pal.crimson),
        _grid([
          CommandTile(label: 'سجل التدقيق', icon: Icons.history_rounded,
            colors: [Pal.sky, Color(0xFF1D4ED8)],
            onTap: () => _go(context, const SecurityPage())),
          CommandTile(label: 'المخالفات', icon: Icons.warning_rounded,
            colors: [Pal.crimson, Color(0xFF991B1B)],
            onTap: () => _go(context, const ViolationsPage())),
        ]),
        SizedBox(height: 24),
      ]),
    );
  }

  Widget _sectionTitle(String t, IconData ic, Color c) => Padding(
    padding: EdgeInsets.symmetric(vertical: 8),
    child: Row(children: [
      Container(padding: EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
        child: Icon(ic, color: c, size: 16)),
      SizedBox(width: 10),
      Text(t, style: TextStyle(color: Pal.text, fontSize: 14, fontWeight: FontWeight.w800)),
      Spacer(),
      Container(height: 1, width: 40,
        decoration: BoxDecoration(gradient: LinearGradient(
          colors: [c.withOpacity(0.5), Colors.transparent]))),
    ]),
  );

  Widget _grid(List<Widget> items) => GridView.count(
    crossAxisCount: 3, shrinkWrap: true, physics: NeverScrollableScrollPhysics(),
    crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.95,
    children: items,
  );

  Widget _speedPicker(WorldController w) {
    final labels = ['بطيء جداً','بطيء','متوسط','عادي','سريع','سريع جداً'];
    return Wrap(spacing: 6, runSpacing: 6, children: List.generate(6, (i) =>
      GestureDetector(
        onTap: () => w.setSpeed(i + 1),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            gradient: w.speed == i + 1
              ? LinearGradient(colors: [Pal.goldLight, Pal.gold]) : null,
            color: w.speed == i + 1 ? null : Pal.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: w.speed == i + 1 ? Pal.goldLight : Pal.border, width: 1),
          ),
          child: Text(labels[i], style: TextStyle(
            color: w.speed == i + 1 ? Color(0xFF1A1A24) : Pal.text,
            fontSize: 11, fontWeight: FontWeight.w700,
          )),
        ),
      )));
  }

  void _go(BuildContext c, Widget w) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => w));

  Future<void> _reset(BuildContext c) async {
    final ok = await showDialog<bool>(context: c, builder: (_) => AlertDialog(
      backgroundColor: Pal.card,
      title: Text('إعادة ضبط كاملة', style: TextStyle(color: Pal.text)),
      content: Text('سيتم حذف كل البيانات. متأكد؟', style: TextStyle(color: Pal.textDim)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false),
          child: Text('إلغاء', style: TextStyle(color: Pal.textDim))),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: Pal.crimson),
          onPressed: () => Navigator.pop(c, true), child: Text('تأكيد')),
      ]));
    if (ok == true) {
      await AppDatabase.reset();
      if (c.mounted) ScaffoldMessenger.of(c).showSnackBar(
        SnackBar(content: Text('تمت إعادة الضبط — أعد تشغيل التطبيق'),
          backgroundColor: Pal.card));
    }
  }

  Future<void> _rename(BuildContext c) async {
    final n = TextEditingController();
    final ok = await showDialog<bool>(context: c, builder: (_) => AlertDialog(
      backgroundColor: Pal.card,
      title: Text('تغيير الاسم', style: TextStyle(color: Pal.text)),
      content: TextField(controller: n, style: TextStyle(color: Pal.text),
        decoration: InputDecoration(labelText: 'الاسم الجديد', labelStyle: TextStyle(color: Pal.textDim))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false),
          child: Text('إلغاء', style: TextStyle(color: Pal.textDim))),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: Pal.gold),
          onPressed: () => Navigator.pop(c, true),
          child: Text('حفظ', style: TextStyle(color: Color(0xFF1A1A24)))),
      ]));
    if (ok == true && n.text.isNotEmpty) {
      final db = await AppDatabase.instance;
      await db.update('empires', {'name': n.text}, where: 'is_human_empire=1');
    }
  }

  Future<void> _newDecree(BuildContext c) async {
    final t = TextEditingController(), x = TextEditingController();
    final ok = await showDialog<bool>(context: c, builder: (_) => AlertDialog(
      backgroundColor: Pal.card,
      title: Text('قرار جديد', style: TextStyle(color: Pal.text)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: t, style: TextStyle(color: Pal.text),
          decoration: InputDecoration(labelText: 'العنوان', labelStyle: TextStyle(color: Pal.textDim))),
        SizedBox(height: 8),
        TextField(controller: x, maxLines: 4, style: TextStyle(color: Pal.text),
          decoration: InputDecoration(labelText: 'المحتوى', labelStyle: TextStyle(color: Pal.textDim))),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false),
          child: Text('إلغاء', style: TextStyle(color: Pal.textDim))),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: Pal.gold),
          onPressed: () => Navigator.pop(c, true),
          child: Text('إصدار', style: TextStyle(color: Color(0xFF1A1A24)))),
      ]));
    if (ok == true && t.text.isNotEmpty) {
      final db = await AppDatabase.instance;
      final h = await db.query('characters', where: 'is_human=1', limit: 1);
      if (h.isNotEmpty) await DecreeSvc.issue(
        title: t.text, content: x.text, by: h.first['id'] as String);
    }
  }

  Future<void> _newLaw(BuildContext c) async {
    final t = TextEditingController(), x = TextEditingController();
    final ok = await showDialog<bool>(context: c, builder: (_) => AlertDialog(
      backgroundColor: Pal.card,
      title: Text('قانون جديد', style: TextStyle(color: Pal.text)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: t, style: TextStyle(color: Pal.text),
          decoration: InputDecoration(labelText: 'العنوان', labelStyle: TextStyle(color: Pal.textDim))),
        SizedBox(height: 8),
        TextField(controller: x, maxLines: 4, style: TextStyle(color: Pal.text),
          decoration: InputDecoration(labelText: 'المحتوى', labelStyle: TextStyle(color: Pal.textDim))),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false),
          child: Text('إلغاء', style: TextStyle(color: Pal.textDim))),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: Pal.gold),
          onPressed: () => Navigator.pop(c, true),
          child: Text('إضافة', style: TextStyle(color: Color(0xFF1A1A24)))),
      ]));
    if (ok == true && t.text.isNotEmpty)
      await LawSvc.create(title: t.text, content: x.text);
  }
}

// ═══════════════════ REGIONS ═══════════════════
class RegionsPage extends StatefulWidget {
  const RegionsPage({super.key});
  @override
  State<RegionsPage> createState() => _RegionsState();
}
class _RegionsState extends State<RegionsPage> {
  List<Map<String, dynamic>> _l = [];
  bool _loading = true;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final db = await AppDatabase.instance;
    _l = await db.query('regions', orderBy: 'created_at DESC');
    if (mounted) setState(() => _loading = false);
  }
  Future<void> _add() async {
    final n = TextEditingController(), d = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      backgroundColor: Pal.card,
      title: Text('إقليم جديد', style: TextStyle(color: Pal.text)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: n, style: TextStyle(color: Pal.text),
          decoration: InputDecoration(labelText: 'الاسم', labelStyle: TextStyle(color: Pal.textDim))),
        TextField(controller: d, style: TextStyle(color: Pal.text),
          decoration: InputDecoration(labelText: 'الوصف', labelStyle: TextStyle(color: Pal.textDim))),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false),
          child: Text('إلغاء', style: TextStyle(color: Pal.textDim))),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: Pal.gold),
          onPressed: () => Navigator.pop(context, true),
          child: Text('إنشاء', style: TextStyle(color: Color(0xFF1A1A24)))),
      ]));
    if (ok == true && n.text.isNotEmpty) {
      final db = await AppDatabase.instance;
      final e = await db.query('empires', where: 'is_human_empire=1', limit: 1);
      if (e.isEmpty) return;
      await db.insert('regions', {'id': const Uuid().v4(),
        'empire_id': e.first['id'], 'name': n.text, 'description': d.text,
        'created_at': DateTime.now().millisecondsSinceEpoch});
      _load();
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('إدارة الأقاليم'), actions: [
      IconButton(icon: Icon(Icons.add_circle_outline),
        color: Pal.gold, onPressed: _add),
    ]),
    body: _loading ? Center(child: CircularProgressIndicator(color: Pal.gold))
      : _l.isEmpty ? EmptyState(icon: Icons.map_outlined, title: 'لا أقاليم',
          subtitle: 'اضغط + لإنشاء أول إقليم')
      : ListView.builder(padding: EdgeInsets.all(12),
        itemCount: _l.length, itemBuilder: (c, i) {
        final r = _l[i];
        final fz = r['is_frozen'] == 1;
        return Card(margin: EdgeInsets.only(bottom: 8), child: ListTile(
          contentPadding: EdgeInsets.all(12),
          leading: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: fz
                ? [Pal.crimson, Color(0xFF991B1B)]
                : [Pal.goldLight, Pal.gold]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.map_rounded, color: Colors.white, size: 22),
          ),
          title: Text('${r['name']}', style: TextStyle(
            color: Pal.text, fontWeight: FontWeight.w800, fontSize: 15)),
          subtitle: Text('${r['description'] ?? ''}', style: TextStyle(color: Pal.textDim)),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(icon: Icon(fz ? Icons.lock_open_rounded : Icons.lock_rounded,
              color: fz ? Pal.emerald : Pal.gold, size: 20),
              onPressed: () async {
                final db = await AppDatabase.instance;
                await db.update('regions', {'is_frozen': fz ? 0 : 1},
                  where: 'id = ?', whereArgs: [r['id']]);
                _load();
              }),
            IconButton(icon: Icon(Icons.delete_outline_rounded,
              color: Pal.crimson, size: 20),
              onPressed: () async {
                final ok = await showDialog<bool>(context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: Pal.card,
                    title: Text('حذف إقليم', style: TextStyle(color: Pal.text)),
                    content: Text('حذف كل الفرق التابعة؟', style: TextStyle(color: Pal.textDim)),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false),
                        child: Text('إلغاء', style: TextStyle(color: Pal.textDim))),
                      FilledButton(style: FilledButton.styleFrom(backgroundColor: Pal.crimson),
                        onPressed: () => Navigator.pop(context, true),
                        child: Text('حذف')),
                    ]));
                if (ok == true) {
                  final db = await AppDatabase.instance;
                  await db.delete('regions', where: 'id = ?', whereArgs: [r['id']]);
                  _load();
                }
              }),
          ]),
        ));
      }));
}

// ═══════════════════ TEAMS ═══════════════════
class TeamsPage extends StatefulWidget {
  const TeamsPage({super.key});
  @override
  State<TeamsPage> createState() => _TeamsState();
}
class _TeamsState extends State<TeamsPage> {
  List<Map<String, dynamic>> _l = [];
  bool _loading = true;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final db = await AppDatabase.instance;
    _l = await db.rawQuery('''SELECT t.*, r.name region_name FROM teams t
      JOIN regions r ON r.id = t.region_id ORDER BY t.created_at DESC''');
    if (mounted) setState(() => _loading = false);
  }
  Future<void> _add() async {
    final db = await AppDatabase.instance;
    final rs = await db.query('regions');
    if (rs.isEmpty) return;
    final n = TextEditingController();
    String rid = rs.first['id'] as String;
    final ok = await showDialog<bool>(context: context,
      builder: (_) => StatefulBuilder(builder: (c, setS) => AlertDialog(
        backgroundColor: Pal.card,
        title: Text('فريق جديد', style: TextStyle(color: Pal.text)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: n, style: TextStyle(color: Pal.text),
            decoration: InputDecoration(labelText: 'الاسم', labelStyle: TextStyle(color: Pal.textDim))),
          SizedBox(height: 8),
          DropdownButtonFormField<String>(value: rid,
            dropdownColor: Pal.card,
            style: TextStyle(color: Pal.text),
            items: rs.map((r) => DropdownMenuItem(
              value: r['id'] as String, child: Text(r['name'] as String))).toList(),
            onChanged: (v) => setS(() => rid = v!),
            decoration: InputDecoration(labelText: 'الإقليم', labelStyle: TextStyle(color: Pal.textDim))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
            child: Text('إلغاء', style: TextStyle(color: Pal.textDim))),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: Pal.gold),
            onPressed: () => Navigator.pop(context, true),
            child: Text('إنشاء', style: TextStyle(color: Color(0xFF1A1A24)))),
        ])));
    if (ok == true && n.text.isNotEmpty) {
      await db.insert('teams', {'id': const Uuid().v4(), 'region_id': rid,
        'name': n.text, 'created_at': DateTime.now().millisecondsSinceEpoch});
      _load();
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('إدارة الفرق'), actions: [
      IconButton(icon: Icon(Icons.add_circle_outline),
        color: Pal.gold, onPressed: _add),
    ]),
    body: _loading ? Center(child: CircularProgressIndicator(color: Pal.gold))
      : _l.isEmpty ? EmptyState(icon: Icons.groups_outlined, title: 'لا فرق',
          subtitle: 'اضغط + لإنشاء أول فريق')
      : ListView.builder(padding: EdgeInsets.all(12),
        itemCount: _l.length, itemBuilder: (c, i) {
        final t = _l[i];
        final fz = t['is_frozen'] == 1;
        return Card(margin: EdgeInsets.only(bottom: 8), child: ListTile(
          contentPadding: EdgeInsets.all(12),
          leading: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: fz
                ? [Pal.crimson, Color(0xFF991B1B)]
                : [Pal.purple, Color(0xFF5B21B6)]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.groups_rounded, color: Colors.white, size: 22),
          ),
          title: Text('${t['name']}', style: TextStyle(
            color: Pal.text, fontWeight: FontWeight.w800, fontSize: 15)),
          subtitle: Text('الإقليم: ${t['region_name']}',
            style: TextStyle(color: Pal.textDim, fontSize: 12)),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(icon: Icon(fz ? Icons.lock_open_rounded : Icons.lock_rounded,
              color: fz ? Pal.emerald : Pal.gold, size: 20),
              onPressed: () async {
                final db = await AppDatabase.instance;
                await db.update('teams', {'is_frozen': fz ? 0 : 1},
                  where: 'id = ?', whereArgs: [t['id']]);
                _load();
              }),
            IconButton(icon: Icon(Icons.delete_outline_rounded,
              color: Pal.crimson, size: 20),
              onPressed: () async {
                final db = await AppDatabase.instance;
                await db.delete('teams', where: 'id = ?', whereArgs: [t['id']]);
                _load();
              }),
          ]),
        ));
      }));
}

// ═══════════════════ MEMBERS ═══════════════════
class MembersPage extends StatefulWidget {
  const MembersPage({super.key});
  @override
  State<MembersPage> createState() => _MembersState();
}
class _MembersState extends State<MembersPage> {
  List<Map<String, dynamic>> _l = [];
  bool _loading = true;
  String _q = '';
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final db = await AppDatabase.instance;
    _l = await db.rawQuery('''SELECT c.*, r.name rank_name, r.level rank_level,
      t.name team_name FROM characters c
      LEFT JOIN ranks r ON r.id = c.rank_id
      LEFT JOIN teams t ON t.id = c.team_id
      WHERE c.is_human=0 ORDER BY c.stars DESC LIMIT 300''');
    if (mounted) setState(() => _loading = false);
  }
  Future<void> _manage(Map<String, dynamic> m) async {
    final db = await AppDatabase.instance;
    await showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: Pal.card,
      title: Row(children: [
        ImperialAvatar(name: '${m['name']}', size: 36, status: '${m['status']}'),
        SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${m['name']}', style: TextStyle(color: Pal.text, fontWeight: FontWeight.w800)),
          Text('${m['rank_name'] ?? '—'} • ${m['team_name'] ?? '—'}',
            style: TextStyle(color: Pal.textDim, fontSize: 11)),
        ])),
      ]),
      content: SizedBox(width: 300, child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Pal.gold.withOpacity(0.15), Colors.transparent]),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Pal.gold.withOpacity(0.3)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.star_rounded, color: Pal.gold, size: 22),
            SizedBox(width: 6),
            Text('${m['stars']} نجمة', style: TextStyle(
              color: Pal.goldLight, fontSize: 16, fontWeight: FontWeight.w800)),
          ])),
        SizedBox(height: 12),
        Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children: [
          _actBtn('+10', Icons.add, Pal.emerald, () async {
            await db.rawUpdate('UPDATE characters SET stars = stars + 10 WHERE id = ?', [m['id']]);
            Navigator.pop(context); _load();
          }),
          _actBtn('-10', Icons.remove, Pal.crimson, () async {
            await db.rawUpdate('UPDATE characters SET stars = MAX(0, stars - 10) WHERE id = ?', [m['id']]);
            Navigator.pop(context); _load();
          }),
          _actBtn('ترقية', Icons.arrow_upward_rounded, Pal.gold, () async {
            final n = await db.query('ranks', where: 'level > ?',
              whereArgs: [m['rank_level'] ?? 1], orderBy: 'level ASC', limit: 1);
            if (n.isNotEmpty) await db.update('characters',
              {'rank_id': n.first['id']}, where: 'id = ?', whereArgs: [m['id']]);
            Navigator.pop(context); _load();
          }),
          _actBtn('تخفيض', Icons.arrow_downward_rounded, Color(0xFFF59E0B), () async {
            final p = await db.query('ranks', where: 'level < ?',
              whereArgs: [m['rank_level'] ?? 1], orderBy: 'level DESC', limit: 1);
            if (p.isNotEmpty) await db.update('characters',
              {'rank_id': p.first['id']}, where: 'id = ?', whereArgs: [m['id']]);
            Navigator.pop(context); _load();
          }),
          _actBtn('إيقاف', Icons.pause_rounded, Color(0xFFF59E0B), () async {
            await db.update('characters', {'status': 'locked'},
              where: 'id = ?', whereArgs: [m['id']]);
            Navigator.pop(context); _load();
          }),
          _actBtn('تنشيط', Icons.play_arrow_rounded, Pal.emerald, () async {
            await db.update('characters', {'status': 'active'},
              where: 'id = ?', whereArgs: [m['id']]);
            Navigator.pop(context); _load();
          }),
          _actBtn('حظر', Icons.block_rounded, Pal.crimson, () async {
            await db.delete('characters', where: 'id = ?', whereArgs: [m['id']]);
            await NotifSvc.push(type: 'ban', title: 'عضو محظور', body: '${m['name']}');
            Navigator.pop(context); _load();
          }),
        ]),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context),
        child: Text('إغلاق', style: TextStyle(color: Pal.textDim)))],
    ));
  }
  Widget _actBtn(String label, IconData icon, Color color, VoidCallback onTap) =>
    GestureDetector(onTap: onTap, child: Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.4), width: 1),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color, size: 14),
        SizedBox(width: 4),
        Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
      ]),
    ));
  @override
  Widget build(BuildContext context) {
    final f = _q.isEmpty ? _l : _l.where((m) =>
      '${m['name']}'.contains(_q)).toList();
    return Scaffold(
      appBar: AppBar(title: Text('الأعضاء')),
      body: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: TextField(
          style: TextStyle(color: Pal.text),
          decoration: InputDecoration(
            hintText: 'ابحث عن عضو…',
            prefixIcon: Icon(Icons.search_rounded, color: Pal.gold),
          ),
          onChanged: (v) => setState(() => _q = v),
        )),
        Expanded(child: _loading
          ? Center(child: CircularProgressIndicator(color: Pal.gold))
          : f.isEmpty ? EmptyState(icon: Icons.people_outline_rounded, title: 'لا نتائج')
          : ListView.builder(padding: EdgeInsets.symmetric(horizontal: 12),
            itemCount: f.length, itemBuilder: (c, i) {
            final m = f[i];
            return Card(margin: EdgeInsets.only(bottom: 8), child: ListTile(
              contentPadding: EdgeInsets.all(10),
              leading: ImperialAvatar(
                name: '${m['name']}', size: 44,
                status: '${m['status']}'),
              title: Text('${m['name']}', style: TextStyle(
                color: Pal.text, fontWeight: FontWeight.w800, fontSize: 14)),
              subtitle: Padding(padding: EdgeInsets.only(top: 3),
                child: Wrap(spacing: 6, runSpacing: 4, children: [
                  if (m['rank_name'] != null) RankBadge('${m['rank_name']}'),
                  if (m['team_name'] != null) Text('• ${m['team_name']}',
                    style: TextStyle(color: Pal.textDim, fontSize: 11)),
                ])),
              trailing: Column(mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end, children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.star_rounded, color: Pal.gold, size: 16),
                  SizedBox(width: 3),
                  Text('${m['stars']}', style: TextStyle(
                    color: Pal.goldLight, fontSize: 13, fontWeight: FontWeight.w800)),
                ]),
                Text('${m['status']}', style: TextStyle(
                  fontSize: 10, color: Pal.textDim)),
              ]),
              onTap: () => _manage(m),
            ));
          })),
      ]),
    );
  }
}

// ═══════════════════ COUNCILS ═══════════════════
class CouncilsPage extends StatefulWidget {
  const CouncilsPage({super.key});
  @override
  State<CouncilsPage> createState() => _CouncilsState();
}
class _CouncilsState extends State<CouncilsPage> {
  List<Map<String, dynamic>> _rooms = [];
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final db = await AppDatabase.instance;
    _rooms = await db.query('rooms', where: 'type IN ("parliament","senate")');
    if (mounted) setState(() {});
  }
  Future<void> _manage(Map<String, dynamic> rm) async {
    final db = await AppDatabase.instance;
    final ms = await db.rawQuery('''SELECT c.*, r.name rank_name
      FROM characters c JOIN room_members rmm ON rmm.character_id = c.id
      LEFT JOIN ranks r ON r.id = c.rank_id WHERE rmm.room_id = ?''', [rm['id']]);
    final all = await db.query('characters', where: 'is_human=0', limit: 200);
    await showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: Pal.card,
      title: Text('${rm['name']}', style: TextStyle(color: Pal.text)),
      content: SizedBox(width: 350, height: 420, child: Column(children: [
        Text('الأعضاء الحاليون', style: TextStyle(
          color: Pal.gold, fontWeight: FontWeight.w800, fontSize: 13)),
        SizedBox(height: 8),
        Expanded(child: ListView(children: ms.map((m) => ListTile(
          dense: true,
          leading: ImperialAvatar(name: '${m['name']}', size: 32),
          title: Text('${m['name']}', style: TextStyle(color: Pal.text, fontWeight: FontWeight.w700, fontSize: 13)),
          subtitle: Text('${m['rank_name'] ?? '—'}', style: TextStyle(color: Pal.textDim, fontSize: 11)),
          trailing: IconButton(
            icon: Icon(Icons.remove_circle_rounded, color: Pal.crimson, size: 20),
            onPressed: () async {
              await db.delete('room_members',
                where: 'room_id = ? AND character_id = ?',
                whereArgs: [rm['id'], m['id']]);
              Navigator.pop(context); _manage(rm);
            }))).toList())),
        Divider(color: Pal.border),
        Text('إضافة عضو', style: TextStyle(
          color: Pal.emerald, fontWeight: FontWeight.w800, fontSize: 13)),
        SizedBox(height: 8),
        Expanded(child: ListView(children: all
          .where((c) => !ms.any((m) => m['id'] == c['id']))
          .take(30).map((c) => ListTile(
            dense: true,
            leading: ImperialAvatar(name: '${c['name']}', size: 32),
            title: Text('${c['name']}', style: TextStyle(color: Pal.text, fontWeight: FontWeight.w700, fontSize: 13)),
            trailing: IconButton(
              icon: Icon(Icons.add_circle_rounded, color: Pal.emerald, size: 20),
              onPressed: () async {
                await db.insert('room_members', {'room_id': rm['id'],
                  'character_id': c['id'],
                  'joined_at': DateTime.now().millisecondsSinceEpoch},
                  conflictAlgorithm: ConflictAlgorithm.ignore);
                Navigator.pop(context); _manage(rm);
              }))).toList())),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context),
        child: Text('إغلاق', style: TextStyle(color: Pal.textDim)))],
    ));
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('المجالس')),
    body: ListView(padding: EdgeInsets.all(12),
      children: _rooms.map((r) {
        final isS = r['type'] == 'senate';
        return Card(margin: EdgeInsets.only(bottom: 8), child: ListTile(
          contentPadding: EdgeInsets.all(12),
          leading: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: isS
                ? [Pal.purple, Color(0xFF5B21B6)]
                : [Pal.goldLight, Pal.gold]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(isS ? Icons.shield_moon_rounded : Icons.account_balance_rounded,
              color: Colors.white, size: 22),
          ),
          title: Text('${r['name']}', style: TextStyle(
            color: Pal.text, fontWeight: FontWeight.w800, fontSize: 15)),
          subtitle: Text(isS ? '🔒 مجلس سري' : 'مجلس النواب',
            style: TextStyle(color: isS ? Pal.purple : Pal.gold, fontSize: 12, fontWeight: FontWeight.w600)),
          trailing: Icon(Icons.chevron_left_rounded, color: Pal.textDim),
          onTap: () => _manage(r),
        ));
      }).toList()),
  );
}

// ═══════════════════ DECREES & LAWS ═══════════════════
class DecreesPage extends StatefulWidget {
  const DecreesPage({super.key});
  @override
  State<DecreesPage> createState() => _DecreesState();
}
class _DecreesState extends State<DecreesPage> {
  List<Map<String, dynamic>> _l = [];
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final db = await AppDatabase.instance;
    _l = await db.query('decrees', orderBy: 'created_at DESC');
    if (mounted) setState(() {});
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('القرارات')),
    body: _l.isEmpty ? EmptyState(icon: Icons.gavel_rounded, title: 'لا قرارات',
        subtitle: 'أصدر أول قرار من مركز القيادة')
      : ListView.builder(padding: EdgeInsets.all(12),
        itemCount: _l.length, itemBuilder: (c, i) {
        final d = _l[i];
        final s = d['status'] as String;
        final col = {'new': Pal.sky, 'in_progress': Color(0xFFF59E0B),
          'completed': Pal.emerald, 'failed': Pal.crimson,
          'cancelled': Pal.textDim}[s] ?? Pal.textDim;
        final statusLabel = {'new': 'جديد', 'in_progress': 'قيد التنفيذ',
          'completed': 'مكتمل', 'failed': 'فشل', 'cancelled': 'ملغى'}[s] ?? s;
        return Card(margin: EdgeInsets.only(bottom: 8), child: Padding(
          padding: EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [col, col.withOpacity(0.6)]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.gavel_rounded, color: Colors.white, size: 18),
            ),
            SizedBox(width: 10),
            Expanded(child: Text('${d['title']}', style: TextStyle(
              color: Pal.text, fontSize: 15, fontWeight: FontWeight.w800))),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, color: Pal.textDim),
              color: Pal.card,
              onSelected: (v) async {
                await DecreeSvc.updateStatus('${d['id']}', v);
                _load();
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'new', child: Text('جديد', style: TextStyle(color: Pal.text))),
                PopupMenuItem(value: 'in_progress', child: Text('قيد التنفيذ', style: TextStyle(color: Pal.text))),
                PopupMenuItem(value: 'completed', child: Text('مكتمل', style: TextStyle(color: Pal.text))),
                PopupMenuItem(value: 'failed', child: Text('فشل', style: TextStyle(color: Pal.text))),
              ]),
          ]),
          SizedBox(height: 8),
          Text('${d['content']}', style: TextStyle(color: Pal.textDim, fontSize: 13, height: 1.4)),
          SizedBox(height: 10),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: col.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: col.withOpacity(0.4), width: 1),
            ),
            child: Text(statusLabel, style: TextStyle(
              color: col, fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        ])));
      }));
}

class LawsPage extends StatefulWidget {
  const LawsPage({super.key});
  @override
  State<LawsPage> createState() => _LawsState();
}
class _LawsState extends State<LawsPage> {
  List<Map<String, dynamic>> _l = [];
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final db = await AppDatabase.instance;
    _l = await db.query('laws', orderBy: 'created_at DESC');
    if (mounted) setState(() {});
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('القوانين')),
    body: _l.isEmpty ? EmptyState(icon: Icons.menu_book_rounded, title: 'لا قوانين')
      : ListView.builder(padding: EdgeInsets.all(12),
        itemCount: _l.length, itemBuilder: (c, i) {
        final l = _l[i];
        final s = l['status'] as String;
        final col = s == 'active' ? Pal.emerald
          : s == 'suspended' ? Color(0xFFF59E0B) : Pal.textDim;
        final sLabel = s == 'active' ? 'ساري' : s == 'suspended' ? 'معلق' : 'مؤرشف';
        return Card(margin: EdgeInsets.only(bottom: 8), child: Padding(
          padding: EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [col, col.withOpacity(0.6)]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.menu_book_rounded, color: Colors.white, size: 18),
            ),
            SizedBox(width: 10),
            Expanded(child: Text('${l['title']} (v${l['version']})',
              style: TextStyle(color: Pal.text, fontSize: 15, fontWeight: FontWeight.w800))),
            IconButton(
              icon: Icon(Icons.swap_horiz_rounded, color: col, size: 22),
              onPressed: () async {
                await LawSvc.toggle('${l['id']}');
                _load();
              }),
          ]),
          SizedBox(height: 8),
          Text('${l['content']}', style: TextStyle(color: Pal.textDim, fontSize: 13, height: 1.4)),
          SizedBox(height: 10),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: col.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: col.withOpacity(0.4), width: 1),
            ),
            child: Text(sLabel, style: TextStyle(
              color: col, fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        ])));
      }));
}

// ═══════════════════ COMPETITIONS ═══════════════════
class CompetitionsPage extends StatefulWidget {
  const CompetitionsPage({super.key});
  @override
  State<CompetitionsPage> createState() => _CompetitionsState();
}
class _CompetitionsState extends State<CompetitionsPage> {
  List<Map<String, dynamic>> _teams = [], _comps = [];
  String? _a, _b;
  int _min = 15;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final db = await AppDatabase.instance;
    _teams = await db.query('teams');
    _comps = await db.rawQuery('''SELECT c.*, tA.name a_name, tB.name b_name
      FROM competitions c
      LEFT JOIN teams tA ON tA.id = c.team_a_id
      LEFT JOIN teams tB ON tB.id = c.team_b_id
      ORDER BY c.created_at DESC LIMIT 30''');
    if (mounted) setState(() {});
  }
  Future<void> _start() async {
    if (_a == null || _b == null || _a == _b) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('اختر فريقين مختلفين'),
          backgroundColor: Pal.crimson));
      return;
    }
    await CompetitionSvc.start(a: _a!, b: _b!, min: _min);
    _load();
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('المسابقات')),
    body: Column(children: [
      Card(margin: EdgeInsets.all(12), child: Padding(
        padding: EdgeInsets.all(14), child: Column(children: [
        Row(children: [
          Expanded(child: DropdownButtonFormField<String>(value: _a,
            dropdownColor: Pal.card, style: TextStyle(color: Pal.text),
            decoration: InputDecoration(labelText: 'الفريق الأول',
              labelStyle: TextStyle(color: Pal.textDim, fontSize: 12)),
            items: _teams.map((t) => DropdownMenuItem(
              value: t['id'] as String,
              child: Text('${t['name']}', style: TextStyle(fontSize: 13)))).toList(),
            onChanged: (v) => setState(() => _a = v))),
          Padding(padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.sports_kabaddi, color: Pal.gold)),
          Expanded(child: DropdownButtonFormField<String>(value: _b,
            dropdownColor: Pal.card, style: TextStyle(color: Pal.text),
            decoration: InputDecoration(labelText: 'الفريق الثاني',
              labelStyle: TextStyle(color: Pal.textDim, fontSize: 12)),
            items: _teams.map((t) => DropdownMenuItem(
              value: t['id'] as String,
              child: Text('${t['name']}', style: TextStyle(fontSize: 13)))).toList(),
            onChanged: (v) => setState(() => _b = v))),
        ]),
        SizedBox(height: 12),
        Text('المدة', style: TextStyle(color: Pal.textDim, fontSize: 11)),
        SizedBox(height: 6),
        Wrap(spacing: 6, children: [5,15,30,60].map((m) => GestureDetector(
          onTap: () => setState(() => _min = m),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              gradient: _min == m
                ? LinearGradient(colors: [Pal.goldLight, Pal.gold]) : null,
              color: _min == m ? null : Pal.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _min == m ? Pal.goldLight : Pal.border),
            ),
            child: Text('$m د', style: TextStyle(
              color: _min == m ? Color(0xFF1A1A24) : Pal.text,
              fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        )).toList()),
        SizedBox(height: 12),
        SizedBox(width: double.infinity, height: 44, child: FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: Pal.gold,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          icon: Icon(Icons.play_arrow_rounded, color: Color(0xFF1A1A24)),
          label: Text('بدء المسابقة', style: TextStyle(
            color: Color(0xFF1A1A24), fontWeight: FontWeight.w800)),
          onPressed: _start,
        )),
      ]))),
      Expanded(child: _comps.isEmpty
        ? EmptyState(icon: Icons.emoji_events_outlined, title: 'لا مسابقات بعد')
        : ListView.builder(padding: EdgeInsets.symmetric(horizontal: 12),
          itemCount: _comps.length, itemBuilder: (c, i) {
        final comp = _comps[i];
        final s = comp['status'] as String;
        final col = s == 'running' ? Color(0xFFF59E0B)
          : s == 'completed' ? Pal.emerald : Pal.textDim;
        final sLabel = s == 'running' ? 'جارية' : s == 'completed' ? 'منتهية' : 'ملغاة';
        return Card(margin: EdgeInsets.only(bottom: 8), child: Padding(
          padding: EdgeInsets.all(12), child: Column(children: [
          Row(children: [
            Expanded(child: Column(children: [
              ImperialAvatar(name: '${comp['a_name']}', size: 42),
              SizedBox(height: 6),
              Text('${comp['a_name']}', style: TextStyle(
                color: Pal.text, fontSize: 12, fontWeight: FontWeight.w700),
                overflow: TextOverflow.ellipsis),
              Text('${comp['score_a']}', style: TextStyle(
                color: Pal.goldLight, fontSize: 22, fontWeight: FontWeight.w900)),
            ])),
            Column(children: [
              Text('VS', style: TextStyle(
                color: Pal.gold, fontSize: 14, fontWeight: FontWeight.w900)),
              SizedBox(height: 4),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: col.withOpacity(0.15), borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: col.withOpacity(0.4)),
                ),
                child: Text(sLabel, style: TextStyle(
                  color: col, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
            ]),
            Expanded(child: Column(children: [
              ImperialAvatar(name: '${comp['b_name']}', size: 42),
              SizedBox(height: 6),
              Text('${comp['b_name']}', style: TextStyle(
                color: Pal.text, fontSize: 12, fontWeight: FontWeight.w700),
                overflow: TextOverflow.ellipsis),
              Text('${comp['score_b']}', style: TextStyle(
                color: Pal.goldLight, fontSize: 22, fontWeight: FontWeight.w900)),
            ])),
          ]),
          if (s == 'running') Padding(padding: EdgeInsets.only(top: 8),
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Pal.crimson),
              icon: Icon(Icons.stop_rounded),
              label: Text('إيقاف'),
              onPressed: () { CompetitionSvc.stop('${comp['id']}'); _load(); })),
        ])));
      })),
    ]),
  );
}

// ═══════════════════ STATS ═══════════════════
class StatsPage extends StatelessWidget {
  const StatsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('الإحصائيات')),
    body: FutureBuilder<Map<String, int>>(future: () async {
      final db = await AppDatabase.instance;
      Future<int> c(String q) async => (await db.rawQuery(q)).first['c'] as int;
      return {
        'إمبراطوريات': await c('SELECT COUNT(*) c FROM empires'),
        'أقاليم': await c('SELECT COUNT(*) c FROM regions'),
        'فرق': await c('SELECT COUNT(*) c FROM teams'),
        'بوتات': await c('SELECT COUNT(*) c FROM characters WHERE is_human=0'),
        'رسائل': await c('SELECT COUNT(*) c FROM messages'),
        'قرارات': await c('SELECT COUNT(*) c FROM decrees'),
        'قوانين': await c('SELECT COUNT(*) c FROM laws'),
        'مهام': await c('SELECT COUNT(*) c FROM tasks'),
        'مهام منجزة': await c("SELECT COUNT(*) c FROM tasks WHERE status='completed'"),
        'أسئلة': await c('SELECT COUNT(*) c FROM quizzes'),
        'مخالفات': await c('SELECT COUNT(*) c FROM violations'),
        'مسابقات': await c('SELECT COUNT(*) c FROM competitions'),
      };
    }(), builder: (c, s) {
      if (!s.hasData) return Center(child: CircularProgressIndicator(color: Pal.gold));
      final entries = s.data!.entries.toList();
      final gradients = [
        [Pal.gold, Color(0xFFB8941F)],
        [Pal.purple, Color(0xFF5B21B6)],
        [Pal.sky, Color(0xFF1D4ED8)],
        [Pal.emerald, Color(0xFF047857)],
        [Pal.crimson, Color(0xFF991B1B)],
        [Color(0xFFF43F5E), Color(0xFFE11D48)],
        [Color(0xFFF97316), Color(0xFFEA580C)],
        [Color(0xFF06B6D4), Color(0xFF0891B2)],
        [Color(0xFF6366F1), Color(0xFF4F46E5)],
        [Color(0xFFEC4899), Color(0xFFDB2777)],
        [Color(0xFF14B8A6), Color(0xFF0D9488)],
        [Pal.goldLight, Pal.gold],
      ];
      final icons = [Icons.castle, Icons.map, Icons.groups, Icons.people_alt,
        Icons.chat, Icons.gavel, Icons.menu_book, Icons.assignment,
        Icons.check_circle, Icons.quiz, Icons.warning, Icons.emoji_events];
      return GridView.builder(
        padding: EdgeInsets.all(12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10,
          childAspectRatio: 0.95,
        ),
        itemCount: entries.length,
        itemBuilder: (c, i) => StatCard(
          label: entries[i].key, value: entries[i].value,
          icon: icons[i % icons.length],
          gradient: gradients[i % gradients.length],
        ),
      );
    }),
  );
}

// ═══════════════════ LEADERBOARD ═══════════════════
class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});
  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    child: Scaffold(
      appBar: AppBar(
        title: Text('التصنيفات'),
        bottom: TabBar(
          indicatorColor: Pal.gold, labelColor: Pal.gold, unselectedLabelColor: Pal.textDim,
          indicatorWeight: 3,
          tabs: [Tab(text: 'فرق'), Tab(text: 'إمبراطوريات'), Tab(text: 'أعضاء')],
        ),
      ),
      body: TabBarView(children: [
        _LB(f: LeaderboardSvc.teams, sK: 'total_stars', tK: 'name', subK: 'region_name'),
        _LB(f: LeaderboardSvc.empires, sK: 'total_stars', tK: 'name', subK: 'members'),
        _LB(f: LeaderboardSvc.members, sK: 'stars', tK: 'name', subK: 'team_name'),
      ]),
    ),
  );
}
class _LB extends StatelessWidget {
  final Future<List<Map<String, dynamic>>> Function() f;
  final String sK, tK, subK;
  const _LB({required this.f, required this.sK, required this.tK, required this.subK});
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: f(), builder: (c, s) {
      if (!s.hasData) return Center(child: CircularProgressIndicator(color: Pal.gold));
      if (s.data!.isEmpty) return EmptyState(icon: Icons.leaderboard_outlined, title: 'لا بيانات');
      final items = s.data!;
      final top3 = items.take(3).toList();
      final rest = items.skip(3).toList();
      return ListView(padding: EdgeInsets.all(12), children: [
        if (top3.isNotEmpty) Container(
          padding: EdgeInsets.fromLTRB(12, 16, 12, 0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Pal.gold.withOpacity(0.12), Colors.transparent],
              begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Pal.gold.withOpacity(0.25)),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            if (top3.length > 1) PodiumItem(item: top3[1], rank: 2,
              height: 70, color: Pal.sky, titleKey: tK, scoreKey: sK),
            if (top3.isNotEmpty) PodiumItem(item: top3[0], rank: 1,
              height: 100, color: Pal.gold, titleKey: tK, scoreKey: sK),
            if (top3.length > 2) PodiumItem(item: top3[2], rank: 3,
              height: 55, color: Color(0xFFCD7F32), titleKey: tK, scoreKey: sK),
          ]),
        ),
        SizedBox(height: 12),
        ...rest.asMap().entries.map((e) => Card(
          margin: EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: Pal.surface, borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Pal.border),
              ),
              child: Center(child: Text('${e.key + 4}', style: TextStyle(
                color: Pal.textDim, fontSize: 13, fontWeight: FontWeight.w800))),
            ),
            title: Text('${e.value[tK]}', style: TextStyle(
              color: Pal.text, fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: Text('${e.value[subK] ?? ''}', style: TextStyle(
              color: Pal.textDim, fontSize: 11)),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.star_rounded, color: Pal.gold, size: 18),
              SizedBox(width: 4),
              Text('${e.value[sK]}', style: TextStyle(
                color: Pal.goldLight, fontWeight: FontWeight.w800, fontSize: 14)),
            ]),
          ),
        )),
      ]);
    });
}

// ═══════════════════ NOTIFICATIONS ═══════════════════
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('الإشعارات')),
    body: FutureBuilder<List<Map<String, dynamic>>>(future: () async {
      final db = await AppDatabase.instance;
      final r = await db.query('notifications', orderBy: 'created_at DESC', limit: 100);
      await db.update('notifications', {'is_read': 1}, where: 'is_read=0');
      return r;
    }(), builder: (c, s) {
      if (!s.hasData) return Center(child: CircularProgressIndicator(color: Pal.gold));
      if (s.data!.isEmpty) return EmptyState(icon: Icons.notifications_none_rounded,
        title: 'لا إشعارات', subtitle: 'ستظهر هنا الأحداث المهمة');
      return ListView.builder(padding: EdgeInsets.all(12),
        itemCount: s.data!.length, itemBuilder: (c, i) {
        final n = s.data![i];
        final t = n['type'] as String;
        IconData ic = Icons.info_outline_rounded;
        Color col = Pal.sky;
        if (t == 'promotion') { ic = Icons.star_rounded; col = Pal.gold; }
        else if (t == 'decree') { ic = Icons.gavel_rounded; col = Pal.crimson; }
        else if (t == 'violation') { ic = Icons.warning_rounded; col = Color(0xFFF59E0B); }
        else if (t == 'competition') { ic = Icons.emoji_events_rounded; col = Pal.gold; }
        else if (t == 'recruitment') { ic = Icons.person_add_rounded; col = Pal.emerald; }
        else if (t == 'ban') { ic = Icons.block_rounded; col = Pal.crimson; }
        return Card(margin: EdgeInsets.only(bottom: 8), child: ListTile(
          contentPadding: EdgeInsets.all(12),
          leading: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: col.withOpacity(0.15), borderRadius: BorderRadius.circular(12),
              border: Border.all(color: col.withOpacity(0.4)),
            ),
            child: Icon(ic, color: col, size: 20),
          ),
          title: Text('${n['title']}', style: TextStyle(
            color: Pal.text, fontWeight: FontWeight.w800, fontSize: 14)),
          subtitle: Text('${n['body'] ?? ''}', style: TextStyle(
            color: Pal.textDim, fontSize: 12)),
          trailing: (n['is_read'] as int) == 0 ? Container(
            width: 8, height: 8,
            decoration: BoxDecoration(
              color: Pal.gold, shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Pal.gold.withOpacity(0.6), blurRadius: 8)]),
          ) : null,
        ));
      });
    }),
  );
}

// ═══════════════════ VIOLATIONS ═══════════════════
class ViolationsPage extends StatefulWidget {
  const ViolationsPage({super.key});
  @override
  State<ViolationsPage> createState() => _ViolationsState();
}
class _ViolationsState extends State<ViolationsPage> {
  List<Map<String, dynamic>> _l = [];
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final db = await AppDatabase.instance;
    _l = await db.rawQuery('''SELECT v.*, c.name char_name, l.title law_title
      FROM violations v LEFT JOIN characters c ON c.id = v.character_id
      LEFT JOIN laws l ON l.id = v.law_id ORDER BY v.created_at DESC LIMIT 100''');
    if (mounted) setState(() {});
  }
  Future<void> _add() async {
    final db = await AppDatabase.instance;
    final cs = await db.query('characters', where: 'is_human=0', limit: 100);
    if (cs.isEmpty) return;
    String cid = cs.first['id'] as String;
    final d = TextEditingController();
    String sv = 'minor';
    final ok = await showDialog<bool>(context: context,
      builder: (_) => StatefulBuilder(builder: (c, setS) => AlertDialog(
        backgroundColor: Pal.card,
        title: Text('مخالفة جديدة', style: TextStyle(color: Pal.text)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<String>(value: cid, isExpanded: true,
            dropdownColor: Pal.card, style: TextStyle(color: Pal.text),
            items: cs.map((ch) => DropdownMenuItem(
              value: ch['id'] as String,
              child: Text('${ch['name']}', style: TextStyle(fontSize: 13)))).toList(),
            onChanged: (v) => setS(() => cid = v!),
            decoration: InputDecoration(labelText: 'العضو', labelStyle: TextStyle(color: Pal.textDim))),
          SizedBox(height: 8),
          TextField(controller: d, style: TextStyle(color: Pal.text),
            decoration: InputDecoration(labelText: 'الوصف', labelStyle: TextStyle(color: Pal.textDim))),
          SizedBox(height: 8),
          DropdownButtonFormField<String>(value: sv,
            dropdownColor: Pal.card, style: TextStyle(color: Pal.text),
            items: [
              DropdownMenuItem(value: 'minor', child: Text('بسيطة', style: TextStyle(fontSize: 13))),
              DropdownMenuItem(value: 'moderate', child: Text('متوسطة', style: TextStyle(fontSize: 13))),
              DropdownMenuItem(value: 'severe', child: Text('خطيرة', style: TextStyle(fontSize: 13))),
            ],
            onChanged: (v) => setS(() => sv = v!),
            decoration: InputDecoration(labelText: 'الخطورة', labelStyle: TextStyle(color: Pal.textDim))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
            child: Text('إلغاء', style: TextStyle(color: Pal.textDim))),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: Pal.crimson),
            onPressed: () => Navigator.pop(context, true), child: Text('تسجيل')),
        ])));
    if (ok == true && d.text.isNotEmpty) {
      await ViolationSvc.record(charId: cid, desc: d.text, sev: sv);
      _load();
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('المخالفات'), actions: [
      IconButton(icon: Icon(Icons.add_circle_outline),
        color: Pal.gold, onPressed: _add),
    ]),
    body: _l.isEmpty ? EmptyState(icon: Icons.warning_amber_rounded, title: 'لا مخالفات')
      : ListView.builder(padding: EdgeInsets.all(12),
        itemCount: _l.length, itemBuilder: (c, i) {
        final v = _l[i];
        final sv = v['severity'] as String;
        final col = sv == 'severe' ? Pal.crimson
          : sv == 'moderate' ? Color(0xFFF59E0B) : Pal.gold;
        final sLabel = sv == 'severe' ? 'خطيرة' : sv == 'moderate' ? 'متوسطة' : 'بسيطة';
        return Card(margin: EdgeInsets.only(bottom: 8), child: ListTile(
          contentPadding: EdgeInsets.all(12),
          leading: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: col.withOpacity(0.15), borderRadius: BorderRadius.circular(12),
              border: Border.all(color: col.withOpacity(0.4)),
            ),
            child: Icon(Icons.warning_rounded, color: col, size: 20),
          ),
          title: Row(children: [
            Expanded(child: Text('${v['char_name'] ?? '—'}', style: TextStyle(
              color: Pal.text, fontWeight: FontWeight.w800, fontSize: 14))),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: col.withOpacity(0.15), borderRadius: BorderRadius.circular(6),
                border: Border.all(color: col.withOpacity(0.4)),
              ),
              child: Text(sLabel, style: TextStyle(color: col, fontSize: 10, fontWeight: FontWeight.w700)),
            ),
          ]),
          subtitle: Padding(padding: EdgeInsets.only(top: 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${v['description']}', style: TextStyle(
              color: Pal.textDim, fontSize: 12, height: 1.35)),
            Text('⚖️ ${v['law_title'] ?? '—'} • ${v['action_taken'] ?? '—'}',
              style: TextStyle(color: Pal.textDim, fontSize: 11)),
          ])),
        ));
      }));
}

// ═══════════════════ SECURITY ═══════════════════
class SecurityPage extends StatefulWidget {
  const SecurityPage({super.key});
  @override
  State<SecurityPage> createState() => _SecurityState();
}
class _SecurityState extends State<SecurityPage> {
  List<Map<String, dynamic>> _l = [];
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final db = await AppDatabase.instance;
    _l = await db.query('audit_log', where: 'action != "memory_update"',
      orderBy: 'created_at DESC', limit: 100);
    if (mounted) setState(() {});
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('سجل التدقيق')),
    body: _l.isEmpty ? EmptyState(icon: Icons.security_rounded, title: 'السجل فارغ')
      : ListView.builder(padding: EdgeInsets.all(12),
        itemCount: _l.length, itemBuilder: (c, i) {
        final l = _l[i];
        final dt = DateTime.fromMillisecondsSinceEpoch(l['created_at'] as int);
        final time = '${dt.day}/${dt.month} ${dt.hour}:${dt.minute.toString().padLeft(2,'0')}';
        return Card(margin: EdgeInsets.only(bottom: 8), child: ListTile(
          contentPadding: EdgeInsets.all(12),
          leading: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Pal.sky.withOpacity(0.15), borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Pal.sky.withOpacity(0.4)),
            ),
            child: Icon(Icons.history_rounded, color: Pal.sky, size: 20),
          ),
          title: Text('${l['action']}', style: TextStyle(
            color: Pal.text, fontWeight: FontWeight.w800, fontSize: 13)),
          subtitle: Padding(padding: EdgeInsets.only(top: 3),
            child: Text('${l['details'] ?? ''}\n$time', style: TextStyle(
              color: Pal.textDim, fontSize: 11, height: 1.4))),
          isThreeLine: true,
        ));
      }));
}

// ═══════════════════ BOT CONTROL ═══════════════════
class BotControlPage extends StatefulWidget {
  const BotControlPage({super.key});
  @override
  State<BotControlPage> createState() => _BotControlState();
}
class _BotControlState extends State<BotControlPage> {
  List<Map<String, dynamic>> _l = [];
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final db = await AppDatabase.instance;
    _l = await db.rawQuery('''SELECT c.*, t.name team_name FROM characters c
      LEFT JOIN teams t ON t.id = c.team_id WHERE c.is_human=0
      ORDER BY c.status, c.name LIMIT 200''');
    if (mounted) setState(() {});
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('التحكم بالبوتات')),
    body: ListView.builder(padding: EdgeInsets.all(12),
      itemCount: _l.length, itemBuilder: (c, i) {
      final b = _l[i];
      final s = b['status'] as String;
      final sLabel = {'active': 'نشط', 'silent': 'صامت', 'locked': 'مقفل',
        'busy': 'مشغول', 'participant': 'مشارك'}[s] ?? s;
      return Card(margin: EdgeInsets.only(bottom: 8), child: ListTile(
        contentPadding: EdgeInsets.all(10),
        leading: ImperialAvatar(name: '${b['name']}', size: 42, status: s),
        title: Text('${b['name']}', style: TextStyle(
          color: Pal.text, fontWeight: FontWeight.w800, fontSize: 14)),
        subtitle: Text('${b['team_name'] ?? '—'} • $sLabel',
          style: TextStyle(color: Pal.textDim, fontSize: 11)),
        trailing: PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, color: Pal.textDim),
          color: Pal.card,
          onSelected: (v) async {
            final db = await AppDatabase.instance;
            await db.update('characters', {'status': v},
              where: 'id = ?', whereArgs: [b['id']]);
            _load();
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'active', child: Text('نشط', style: TextStyle(color: Pal.text))),
            PopupMenuItem(value: 'participant', child: Text('مشارك', style: TextStyle(color: Pal.text))),
            PopupMenuItem(value: 'silent', child: Text('صامت', style: TextStyle(color: Pal.text))),
            PopupMenuItem(value: 'busy', child: Text('مشغول', style: TextStyle(color: Pal.text))),
            PopupMenuItem(value: 'locked', child: Text('مقفل', style: TextStyle(color: Pal.text))),
          ],
        ),
      ));
    }),
  );
}

// ═══════════════════ RECRUITMENT ═══════════════════
class RecruitmentPage extends StatefulWidget {
  const RecruitmentPage({super.key});
  @override
  State<RecruitmentPage> createState() => _RecruitmentState();
}
class _RecruitmentState extends State<RecruitmentPage> {
  List<Map<String, dynamic>> _teams = [];
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final db = await AppDatabase.instance;
    _teams = await db.rawQuery('''SELECT t.*, r.name region_name FROM teams t
      JOIN regions r ON r.id = t.region_id''');
    if (mounted) setState(() {});
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('إدارة التجنيد'), actions: [
      IconButton(icon: Icon(Icons.group_add_rounded),
        color: Pal.gold, tooltip: 'توزيع بوتات جديدة',
        onPressed: () async {
          final n = await MarketingSvc.distribute();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('تم توزيع $n بوت جديد'),
              backgroundColor: Pal.emerald));
            _load();
          }
        }),
    ]),
    body: _teams.isEmpty ? EmptyState(icon: Icons.group_add_outlined, title: 'لا فرق')
      : ListView.builder(padding: EdgeInsets.all(12),
        itemCount: _teams.length, itemBuilder: (c, i) {
        final t = _teams[i];
        final open = t['recruiting_open'] == 1;
        return Card(margin: EdgeInsets.only(bottom: 8), child: Padding(
          padding: EdgeInsets.all(12), child: Row(children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: open
                ? [Pal.emerald, Color(0xFF047857)]
                : [Pal.crimson, Color(0xFF991B1B)]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.groups_rounded, color: Colors.white, size: 22),
          ),
          SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${t['name']}', style: TextStyle(
              color: Pal.text, fontWeight: FontWeight.w800, fontSize: 14)),
            Text('الإقليم: ${t['region_name']}', style: TextStyle(
              color: Pal.textDim, fontSize: 11)),
          ])),
          Switch(
            value: open,
            activeColor: Pal.emerald,
            activeTrackColor: Pal.emerald.withOpacity(0.4),
            inactiveThumbColor: Pal.textDim,
            inactiveTrackColor: Pal.surface,
            onChanged: (v) async {
              final db = await AppDatabase.instance;
              await db.update('teams', {'recruiting_open': v ? 1 : 0},
                where: 'id = ?', whereArgs: [t['id']]);
              _load();
            },
          ),
        ])));
      }));
}