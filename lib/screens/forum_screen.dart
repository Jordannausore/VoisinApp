import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../models/models.dart';

const _uuid = Uuid();
const _categories = ['Tous', 'Général', 'Entraide', 'Services', 'Culture', 'Annonces'];

// ════════════════════════════════════════════════════════════════════════════
// FORUM SCREEN
// ════════════════════════════════════════════════════════════════════════════
class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});
  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _cat = 'Tous';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: const Text('Forum & Chat'),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textMuted,
          indicatorColor: AppTheme.primary,
          tabs: const [Tab(text: 'Forum'), Tab(text: 'Chat Quartier')],
        ),
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _tabCtrl,
        builder: (_, __) => _tabCtrl.index == 0
            ? FloatingActionButton.extended(
                onPressed: () => _showNewPostDialog(context),
                backgroundColor: AppTheme.primary,
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
                label: Text('Nouveau post', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w500)),
              )
            : const SizedBox.shrink(),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          // Forum tab
          Column(children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(children: _categories.map((cat) {
                final sel = _cat == cat;
                return GestureDetector(
                  onTap: () => setState(() => _cat = cat),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? AppTheme.primary : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: sel ? AppTheme.primary : AppTheme.border),
                    ),
                    child: Text(cat, style: GoogleFonts.poppins(
                      fontSize: 13, fontWeight: FontWeight.w500,
                      color: sel ? Colors.white : AppTheme.textMuted)),
                  ),
                );
              }).toList()),
            ),
            Expanded(child: Consumer<AppProvider>(builder: (_, p, __) {
              final posts = p.getPostsByCategorie(_cat);
              if (posts.isEmpty) return const EmptyState(emoji: '💬', title: 'Aucun post', subtitle: 'Soyez le premier à publier !');
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                itemCount: posts.length,
                itemBuilder: (_, i) => _PostCard(post: posts[i]),
              );
            })),
          ]),
          // Chat tab
          const _ChatView(),
        ],
      ),
    );
  }

  void _showNewPostDialog(BuildContext ctx) {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    String cat = 'Général';
    showModalBottomSheet(
      context: ctx, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(sheetCtx).viewInsets.bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Nouveau post', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            StatefulBuilder(builder: (_, setSt) => DropdownButtonFormField<String>(
              value: cat,
              decoration: const InputDecoration(labelText: 'Catégorie'),
              items: ['Général','Entraide','Services','Culture','Annonces']
                  .map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setSt(() => cat = v!),
            )),
            const SizedBox(height: 14),
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Titre du post')),
            const SizedBox(height: 14),
            TextField(controller: contentCtrl, maxLines: 4, decoration: const InputDecoration(labelText: 'Votre message...')),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (titleCtrl.text.isNotEmpty && contentCtrl.text.isNotEmpty) {
                    final p = ctx.read<AppProvider>();
                    p.addForumPost(ForumPost(
                      id: _uuid.v4(),
                      userId: p.currentUser?.id ?? 'me',
                      userName: p.currentUser?.name ?? 'Vous',
                      title: titleCtrl.text.trim(),
                      content: contentCtrl.text.trim(),
                      categorie: cat,
                      createdAt: DateTime.now(),
                    ));
                    Navigator.pop(sheetCtx);
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: const Text('Post publié ! +5 pts'), backgroundColor: AppTheme.primary));
                  }
                },
                child: const Text('Publier'),
              )),
          ]),
        ),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final ForumPost post;
  const _PostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    final p = context.read<AppProvider>();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PostDetailScreen(post: post))),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              CircleAvatar(radius: 18, backgroundColor: AppTheme.primary.withOpacity(0.1),
                child: Text(post.userName.substring(0, 1), style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.primary, fontWeight: FontWeight.w600))),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(post.userName, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
                Text(timeAgo(post.createdAt), style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
              ])),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                child: Text(post.categorie, style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.primary, fontWeight: FontWeight.w500))),
            ]),
            const SizedBox(height: 10),
            Text(post.title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(post.content, style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 12),
            Row(children: [
              GestureDetector(
                onTap: () => p.toggleLike(post.id),
                child: Row(children: [
                  Icon(post.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    size: 18, color: post.isLiked ? Colors.red : AppTheme.textMuted),
                  const SizedBox(width: 4),
                  Text('${post.likes}', style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted)),
                ]),
              ),
              const SizedBox(width: 16),
              Icon(Icons.comment_outlined, size: 18, color: AppTheme.textMuted),
              const SizedBox(width: 4),
              Text('${post.replies.length} réponses', style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted)),
            ]),
          ]),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// POST DETAIL
// ════════════════════════════════════════════════════════════════════════════
class PostDetailScreen extends StatefulWidget {
  final ForumPost post;
  const PostDetailScreen({super.key, required this.post});
  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _replyCtrl = TextEditingController();

  @override
  void dispose() { _replyCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final post = p.forumPosts.firstWhere((x) => x.id == widget.post.id, orElse: () => widget.post);

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(title: const Text('Discussion')),
      body: Column(children: [
        Expanded(child: ListView(padding: const EdgeInsets.all(16), children: [
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              CircleAvatar(radius: 20, backgroundColor: AppTheme.primary.withOpacity(0.1),
                child: Text(post.userName.substring(0,1), style: GoogleFonts.poppins(color: AppTheme.primary, fontWeight: FontWeight.w600))),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(post.userName, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                Text(timeAgo(post.createdAt), style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
              ])),
              TextButton.icon(
                onPressed: () => p.toggleLike(post.id),
                icon: Icon(post.isLiked ? Icons.favorite_rounded : Icons.favorite_border, color: post.isLiked ? Colors.red : AppTheme.textMuted, size: 18),
                label: Text('${post.likes}', style: GoogleFonts.poppins(color: AppTheme.textMuted)),
              ),
            ]),
            const SizedBox(height: 12),
            Text(post.title, style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(post.content, style: GoogleFonts.poppins(fontSize: 14, height: 1.6, color: AppTheme.textMuted)),
          ]))),
          const SizedBox(height: 12),
          Text('${post.replies.length} réponse(s)', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...post.replies.map((r) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(padding: const EdgeInsets.all(14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CircleAvatar(radius: 16, backgroundColor: AppTheme.info.withOpacity(0.1),
                child: Text(r.userName.substring(0,1), style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.info, fontWeight: FontWeight.w600))),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(r.userName, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
                  const Spacer(),
                  Text(timeAgo(r.createdAt), style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
                ]),
                const SizedBox(height: 4),
                Text(r.content, style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted)),
              ])),
            ])),
          )),
        ])),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppTheme.border))),
          child: Row(children: [
            Expanded(child: TextField(
              controller: _replyCtrl,
              decoration: InputDecoration(hintText: 'Votre réponse...', hintStyle: GoogleFonts.poppins(color: AppTheme.textMuted)),
            )),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: AppTheme.primary,
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                onPressed: () {
                  if (_replyCtrl.text.trim().isNotEmpty) {
                    p.addReply(post.id, ForumReply(
                      id: _uuid.v4(), userId: 'me',
                      userName: p.currentUser?.name ?? 'Vous',
                      content: _replyCtrl.text.trim(),
                      createdAt: DateTime.now(),
                    ));
                    _replyCtrl.clear();
                  }
                },
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// CHAT VIEW
// ════════════════════════════════════════════════════════════════════════════
class _ChatView extends StatefulWidget {
  const _ChatView();
  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() { _ctrl.dispose(); _scroll.dispose(); super.dispose(); }

  void _send() {
    if (_ctrl.text.trim().isEmpty) return;
    context.read<AppProvider>().sendChatMessage(_ctrl.text);
    _ctrl.clear();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.watch<AppProvider>().chatMessages;
    return Column(children: [
      Expanded(
        child: ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.all(16),
          itemCount: messages.length,
          itemBuilder: (_, i) {
            final m = messages[i];
            return Align(
              alignment: m.isMe ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                child: Column(crossAxisAlignment: m.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
                  if (!m.isMe) Padding(
                    padding: const EdgeInsets.only(bottom: 3, left: 4),
                    child: Text(m.userName, style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted, fontWeight: FontWeight.w500)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: m.isMe ? AppTheme.primary : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16), topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(m.isMe ? 16 : 4),
                        bottomRight: Radius.circular(m.isMe ? 4 : 16),
                      ),
                      border: m.isMe ? null : Border.all(color: AppTheme.border),
                    ),
                    child: Text(m.content, style: GoogleFonts.poppins(
                      fontSize: 14, color: m.isMe ? Colors.white : AppTheme.textDark, height: 1.4)),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 3, left: 4, right: 4),
                    child: Text(timeAgo(m.createdAt), style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textMuted)),
                  ),
                ]),
              ),
            );
          },
        ),
      ),
      Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppTheme.border))),
        child: Row(children: [
          Expanded(child: TextField(
            controller: _ctrl,
            onSubmitted: (_) => _send(),
            decoration: InputDecoration(hintText: 'Message au quartier...', hintStyle: GoogleFonts.poppins(color: AppTheme.textMuted)),
          )),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: AppTheme.primary,
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
              onPressed: _send,
            ),
          ),
        ]),
      ),
    ]);
  }
}
