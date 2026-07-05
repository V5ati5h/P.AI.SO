import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:get/get.dart';
import 'package:pai_so/core/services/database_service.dart';
import 'package:pai_so/core/services/groq_service.dart';
import 'package:pai_so/core/utils/formatters.dart';
import '../controllers/ai_controller.dart';

class AiChatPage extends GetView<AIController> {
  const AiChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final inputCtrl = TextEditingController();
    final scrollCtrl = ScrollController();

    void send() {
      final msg = inputCtrl.text;
      if (msg.trim().isEmpty) return;
      controller.sendMessage(msg);
      inputCtrl.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scrollCtrl.hasClients) {
          scrollCtrl.animateTo(scrollCtrl.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
        }
      });
    }

    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Obx(() {
          final sid = controller.currentSessionId.value;
          final session = controller.sessions.firstWhereOrNull((s) => s['id'] == sid);
          return GestureDetector(
            onTap: () => _showSessions(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [cs.primary, cs.tertiary]),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.auto_awesome, size: 10, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      session != null ? (session['title'] as String) : 'AI Assistant',
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: cs.onSurfaceVariant),
                ],
              ),
            ),
          );
        }),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_comment_outlined),
            tooltip: 'New Chat',
            onPressed: () => controller.newSession(),
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Clear history',
            onPressed: () => Get.defaultDialog(
              title: 'Clear History',
              middleText: 'Delete all messages in this chat?',
              textConfirm: 'Clear',
              confirmTextColor: cs.onError,
              onConfirm: () {
                controller.clearHistory();
                Get.back();
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (controller.messages.length <= 1) {
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [cs.primary.withValues(alpha: 0.15), cs.tertiary.withValues(alpha: 0.15)],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.auto_awesome_rounded, size: 56, color: cs.primary),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Financial AI Assistant',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ask me anything about your budgets, income, investments, or general spending habits!',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                        ),
                        const SizedBox(height: 32),
                        Column(
                          children: [
                            _suggestionCard(cs, 'How much did I spend this month?', inputCtrl, send),
                            _suggestionCard(cs, 'Give me a monthly savings tip', inputCtrl, send),
                            _suggestionCard(cs, 'Analyze my spending categories', inputCtrl, send),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }
              return ListView.builder(
                controller: scrollCtrl,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                itemCount: controller.messages.length + (controller.isLoading.value ? 1 : 0),
                itemBuilder: (_, i) {
                  if (i == controller.messages.length) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(16).copyWith(bottomLeft: Radius.circular(4)),
                              border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.2)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: cs.primary)),
                                const SizedBox(width: 10),
                                Text('AI is thinking...', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13, fontWeight: FontWeight.w500)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  final msg = controller.messages[i];
                  final isUser = msg['role'] == 'user';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: isUser
                        ? _userBubble(cs, msg['content'] ?? '', context)
                        : _aiBubble(cs, msg['content'] ?? '', context, i == 0),
                  );
                },
              );
            }),
          ),
          _buildInputBar(context, cs, inputCtrl, send),
        ],
      ),
    );
  }

  void _showSessions(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40, height: 4,
              decoration: BoxDecoration(color: cs.onSurfaceVariant.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Chat History', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    onPressed: () {
                      controller.newSession();
                      Get.back();
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('New Chat'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: Obx(() {
                if (controller.sessions.isEmpty) {
                  return Center(
                    child: Text('No chat sessions yet', style: TextStyle(color: cs.onSurfaceVariant)),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: controller.sessions.length,
                  separatorBuilder: (_, _) => Divider(height: 1, indent: 20, endIndent: 20, color: cs.outlineVariant.withValues(alpha: 0.3)),
                  itemBuilder: (_, i) {
                    final s = controller.sessions[i];
                    final id = s['id'] as int;
                    final title = s['title'] as String;
                    final updated = DateTime.parse(s['updatedAt'] as String);
                    final isCurrent = id == controller.currentSessionId.value;
                    return ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isCurrent ? cs.primaryContainer : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.chat_rounded, size: 20, color: isCurrent ? cs.onPrimaryContainer : cs.onSurfaceVariant),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isCurrent) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(6)),
                              child: Text('Active', style: TextStyle(fontSize: 9, color: cs.onPrimary, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ],
                      ),
                      subtitle: Text(Formatters.date(updated), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                      trailing: IconButton(
                        icon: Icon(Icons.delete_outline_rounded, size: 18, color: cs.error),
                        onPressed: () => showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Delete Chat Session'),
                            content: const Text('Are you sure you want to delete this chat session and all its messages?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () {
                                  controller.deleteSession(id);
                                  Navigator.pop(ctx);
                                },
                                style: TextButton.styleFrom(foregroundColor: cs.error),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      onTap: () {
                        if (!isCurrent) {
                          controller.switchSession(id);
                        }
                        Get.back();
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _userBubble(ColorScheme cs, String content, BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          borderRadius: BorderRadius.circular(16).copyWith(bottomRight: const Radius.circular(4)),
        ),
        child: Text(
          content,
          style: TextStyle(color: cs.onPrimaryContainer, fontSize: 14, height: 1.35),
        ),
      ),
    );
  }

  Widget _aiBubble(ColorScheme cs, String content, BuildContext context, bool isFirst) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHigh.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16).copyWith(bottomLeft: const Radius.circular(4)),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isFirst)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome_rounded, size: 12, color: cs.primary),
                    const SizedBox(width: 4),
                    Text('AI ASSISTANT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: cs.primary, letterSpacing: 0.5)),
                  ],
                ),
              ),
            MarkdownBody(
              data: content,
              styleSheet: MarkdownStyleSheet(
                p: TextStyle(color: cs.onSurface, fontSize: 14, height: 1.45),
                h1: TextStyle(color: cs.onSurface, fontSize: 18, fontWeight: FontWeight.bold),
                h2: TextStyle(color: cs.onSurface, fontSize: 16, fontWeight: FontWeight.bold),
                h3: TextStyle(color: cs.onSurface, fontSize: 14, fontWeight: FontWeight.bold),
                strong: const TextStyle(fontWeight: FontWeight.bold),
                code: TextStyle(backgroundColor: cs.surfaceContainerHighest, fontSize: 13, color: cs.primary),
                codeblockDecoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(8)),
                tableBody: TextStyle(color: cs.onSurface, fontSize: 13),
                tableHead: TextStyle(color: cs.onSurface, fontWeight: FontWeight.bold, fontSize: 13),
                tableBorder: TableBorder.all(color: cs.outlineVariant, width: 0.5),
                tableColumnWidth: const FlexColumnWidth(),
                blockquoteDecoration: BoxDecoration(color: cs.primaryContainer.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(4)),
                listBullet: TextStyle(color: cs.primary, fontSize: 15),
                horizontalRuleDecoration: BoxDecoration(border: Border(top: BorderSide(color: cs.outlineVariant, width: 0.5))),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar(BuildContext context, ColorScheme cs, TextEditingController inputCtrl, VoidCallback send) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.2))),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _ModelSelector(),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: inputCtrl,
                    decoration: InputDecoration(
                      hintText: 'Type your message...',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      fillColor: cs.surfaceContainerHigh,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => send(),
                    maxLines: 4,
                    minLines: 1,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  icon: const Icon(Icons.send_rounded, size: 18),
                  onPressed: send,
                  style: IconButton.styleFrom(
                    padding: const EdgeInsets.all(12),
                    minimumSize: const Size(44, 44),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _suggestionCard(ColorScheme cs, String text, TextEditingController ctrl, VoidCallback send) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          alignment: Alignment.centerLeft,
          side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.25)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: cs.surfaceContainerLow,
        ),
        onPressed: () {
          ctrl.text = text;
          send();
        },
        child: Row(
          children: [
            Icon(Icons.chat_bubble_outline_rounded, size: 16, color: cs.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: TextStyle(color: cs.onSurface, fontSize: 13, fontWeight: FontWeight.w500))),
            Icon(Icons.arrow_forward_ios_rounded, size: 10, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _ModelSelector extends StatelessWidget {
  static const models = [
    'llama-3.3-70b-versatile',
    'llama-3.1-8b-instant',
    'meta-llama/llama-4-scout-17b-16e-instruct',
  ];

  @override
  Widget build(BuildContext context) {
    final groq = Get.find<GroqService>();
    final cs = Theme.of(context).colorScheme;
    return PopupMenuButton<String>(
      tooltip: 'Switch model',
      initialValue: groq.model,
      onSelected: (m) async {
        groq.model = m;
        final db = Get.find<DatabaseService>();
        final s = await db.getSettings();
        if (s != null) {
          s.groqModel = m;
          await db.saveSettings(s);
        }
      },
      itemBuilder: (_) => models.map((m) => PopupMenuItem(
        value: m,
        child: Row(
          children: [
            Icon(groq.model == m ? Icons.check_circle_rounded : Icons.circle_outlined, size: 16,
                color: groq.model == m ? cs.primary : cs.onSurfaceVariant),
            const SizedBox(width: 10),
            Expanded(child: Text(m, style: TextStyle(fontSize: 13,
                fontWeight: groq.model == m ? FontWeight.w600 : FontWeight.normal))),
          ],
        ),
      )).toList(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.smart_toy_outlined, size: 16, color: cs.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(groq.model.split('/').last.split('-').take(3).join(' '),
                style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
            Icon(Icons.arrow_drop_down, size: 16, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
