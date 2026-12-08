import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/constants.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/localization/app_locales.dart';
import '../../../core/services/ai_service/i_ai_service.dart';
import '../../../core/utils/p_device_type.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/p_max_width.dart';
import '../../../core/widgets/p_text.dart';
import '../../../core/widgets/p_textfield.dart';
import '../viewmodel/plant_chat_cubit.dart';

/// A suggested prompt shown as a chip. Photo chips ask for a photo first.
typedef _Suggestion = ({IconData icon, String label, PlantPhotoTask? task});

/// The AI tab: a chat with Gemini that only talks about plants. Suggested
/// prompts sit above the input as chips; two of them send a photo to
/// diagnose a disease or identify the plant.
class AiScreen extends StatefulWidget {
  const AiScreen({super.key, this.aiService});

  /// Defaults to the registered one; tests pass a fake.
  final IAiService? aiService;

  @override
  State<AiScreen> createState() => AiScreenState();
}

class AiScreenState extends State<AiScreen> {
  late final PlantChatCubit _cubit =
      PlantChatCubit(widget.aiService ?? sl<IAiService>());
  final TextEditingController _input = TextEditingController();

  static const List<_Suggestion> _suggestions = [
    (
      icon: Icons.healing,
      label: 'ai.chip_diagnose',
      task: PlantPhotoTask.diagnose
    ),
    (
      icon: Icons.local_florist,
      label: 'ai.chip_identify',
      task: PlantPhotoTask.identify
    ),
    (icon: Icons.water_drop_outlined, label: 'ai.chip_water', task: null),
    (icon: Icons.eco_outlined, label: 'ai.chip_yellow', task: null),
    (icon: Icons.wb_sunny_outlined, label: 'ai.chip_low_light', task: null),
    (icon: Icons.pets, label: 'ai.chip_pets', task: null),
    (icon: Icons.yard_outlined, label: 'ai.chip_repot', task: null),
  ];

  @override
  void dispose() {
    _cubit.close();
    _input.dispose();
    super.dispose();
  }

  /// The app language; MaterialApp's locale follows EasyLocalization's.
  String get _languageCode => Localizations.localeOf(context).languageCode;

  /// Asks for a photo and sends it with [task]'s prompt. Also used by the
  /// "Diagnose a plant" app shortcut.
  Future<void> startPhotoTask(PlantPhotoTask task) async {
    final path = await _pickPhoto();
    if (path == null || !mounted) return;
    final label = switch (task) {
      PlantPhotoTask.diagnose => 'ai.chip_diagnose',
      PlantPhotoTask.identify => 'ai.chip_identify',
    };
    await _cubit.askAboutPhoto(path,
        text: label.tr(), task: task, languageCode: _languageCode);
  }

  /// The attach button: a photo with the typed question, or a general one.
  Future<void> _sendPhotoWithQuestion() async {
    final path = await _pickPhoto();
    if (path == null || !mounted) return;
    final typed = _input.text.trim();
    _input.clear();
    await _cubit.askAboutPhoto(path,
        text: typed.isEmpty ? 'ai.photo_question'.tr() : typed,
        languageCode: _languageCode);
  }

  void _sendTyped() {
    final text = _input.text.trim();
    if (text.isEmpty || _cubit.state.sending) return;
    _input.clear();
    _cubit.ask(text, languageCode: _languageCode);
  }

  void _onSuggestion(_Suggestion suggestion) {
    final task = suggestion.task;
    if (task != null) {
      startPhotoTask(task);
    } else {
      _cubit.ask(suggestion.label.tr(), languageCode: _languageCode);
    }
  }

  /// Camera or gallery; returns the photo's path, or null if cancelled.
  Future<String?> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            _sourceTile(sheetContext, Icons.camera, 'ai.take_photo',
                ImageSource.camera),
            _sourceTile(sheetContext, Icons.photo_library, 'ai.choose_gallery',
                ImageSource.gallery),
          ],
        ),
      ),
    );
    if (source == null) return null;
    final photo = await ImagePicker().pickImage(source: source);
    return photo?.path;
  }

  Widget _sourceTile(BuildContext sheetContext, IconData icon, String title,
      ImageSource source) {
    return ListTile(
      leading: Icon(icon, color: Constants.gray700),
      title: PText(
        title: title.tr(),
        size: PSize.textMD,
        fontWeight: FontWeight.w500,
        fontColor: Constants.gray800,
      ),
      onTap: () => Navigator.pop(sheetContext, source),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<PlantChatCubit, PlantChatState>(
        builder: (context, state) => Scaffold(
          backgroundColor: Constants.whiteBackground,
          appBar: CustomAppBar(
            title: 'ai.title'.tr(),
            actions: [
              if (state.messages.isNotEmpty)
                IconButton(
                  tooltip: 'ai.new_chat'.tr(),
                  icon: const Icon(Icons.add_comment_outlined,
                      color: Constants.gray700),
                  onPressed: () {
                    _input.clear();
                    _cubit.clear();
                  },
                ),
            ],
          ),
          body: PMaxWidthBox(
            maxWidth: PMaxWidth.content,
            child: Column(
              children: [
                Expanded(
                  child: state.messages.isEmpty
                      ? const _Welcome()
                      : _MessageList(state: state, onRetry: _cubit.retry),
                ),
                _buildSuggestions(state.sending),
                _buildInput(state.sending),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestions(bool sending) {
    return SizedBox(
      height: 48.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        itemCount: _suggestions.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final suggestion = _suggestions[index];
          return ActionChip(
            avatar: Icon(suggestion.icon, size: 18, color: Constants.brand600),
            label: Text(suggestion.label.tr()),
            labelStyle: getPTextStyle(PSize.textSM,
                color: Constants.gray800, fontWeight: FontWeight.w500),
            backgroundColor: Constants.brand50,
            side: const BorderSide(color: Constants.brand100),
            shape: const StadiumBorder(),
            onPressed: sending ? null : () => _onSuggestion(suggestion),
          );
        },
      ),
    );
  }

  Widget _buildInput(bool sending) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(8.w, 4.h, 8.w, 8.h),
        child: Row(
          children: [
            IconButton(
              tooltip: 'ai.attach_photo'.tr(),
              icon: const Icon(Icons.add_a_photo_outlined,
                  color: Constants.brand600),
              onPressed: sending ? null : _sendPhotoWithQuestion,
            ),
            Expanded(
              child: PTextField(
                hintText: 'ai.input_hint'.tr(),
                controller: _input,
                hideColor: true,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendTyped(),
              ),
            ),
            IconButton(
              tooltip: 'ai.send'.tr(),
              icon: const Icon(Icons.send_rounded, color: Constants.brand600),
              onPressed: sending ? null : _sendTyped,
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown before the first message.
class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: const BoxDecoration(
                  color: Constants.brand50, shape: BoxShape.circle),
              child: Icon(Icons.auto_awesome,
                  size: 36.r, color: Constants.brand600),
            ),
            SizedBox(height: 16.h),
            PText(
              title: 'ai.welcome_title'.tr(),
              size: PSize.textXL,
              fontWeight: FontWeight.w700,
              fontColor: Constants.gray800,
              alignText: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            PText(
              title: 'ai.welcome_body'.tr(),
              size: PSize.textMD,
              fontWeight: FontWeight.w400,
              fontColor: Constants.gray500,
              alignText: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            PText(
              title: 'ai.photo_note'.tr(),
              size: PSize.textSM,
              fontWeight: FontWeight.w400,
              fontColor: Constants.gray500,
              alignText: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// The conversation, newest at the bottom; it stays scrolled to the end as
/// messages arrive.
class _MessageList extends StatelessWidget {
  const _MessageList({required this.state, required this.onRetry});

  final PlantChatState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final messages = state.messages.reversed.toList();
    final extra = state.sending ? 1 : 0;
    return ListView.builder(
      reverse: true,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      itemCount: messages.length + extra,
      itemBuilder: (context, index) {
        if (state.sending && index == 0) return const _ThinkingBubble();
        final message = messages[index - extra];
        return _MessageBubble(
          message: message,
          // Only the newest message can be retried.
          onRetry: index - extra == 0 ? onRetry : null,
        );
      },
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, this.onRetry});

  final ChatMessage message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.8;
    final radius = Radius.circular(16.r);
    final (background, border) = switch (message.kind) {
      ChatMessageKind.user => (Constants.brand600, Constants.brand600),
      ChatMessageKind.assistant => (Constants.white, Constants.gray200),
      ChatMessageKind.offTopic => (Constants.brand50, Constants.brand100),
      ChatMessageKind.error => (Constants.error50, Constants.error200),
    };

    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxWidth),
        margin: EdgeInsets.symmetric(vertical: 4.h),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border),
          borderRadius: BorderRadiusDirectional.only(
            topStart: radius,
            topEnd: radius,
            bottomStart: isUser ? radius : Radius.zero,
            bottomEnd: isUser ? Radius.zero : radius,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.imagePath case final path?) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: Image.file(File(path),
                    height: 160.h, width: maxWidth, fit: BoxFit.cover),
              ),
              SizedBox(height: 8.h),
            ],
            ..._content(),
          ],
        ),
      ),
    );
  }

  List<Widget> _content() {
    switch (message.kind) {
      case ChatMessageKind.user:
        return [
          PText(
            title: message.text,
            size: PSize.textMD,
            fontWeight: FontWeight.w400,
            fontColor: Constants.white,
          ),
        ];
      case ChatMessageKind.assistant:
        return [MarkdownBody(data: message.text, selectable: true)];
      case ChatMessageKind.offTopic:
        return [
          PText(
            title: 'ai.off_topic'.tr(),
            size: PSize.textMD,
            fontWeight: FontWeight.w400,
            fontColor: Constants.gray800,
          ),
        ];
      case ChatMessageKind.error:
        return [
          PText(
            title: trMessage(message.text),
            size: PSize.textMD,
            fontWeight: FontWeight.w400,
            fontColor: Constants.error700,
          ),
          if (onRetry != null)
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, color: Constants.error700),
              label: PText(
                title: 'common.retry'.tr(),
                size: PSize.textSM,
                fontWeight: FontWeight.w600,
                fontColor: Constants.error700,
              ),
            ),
        ];
    }
  }
}

class _ThinkingBubble extends StatelessWidget {
  const _ThinkingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 4.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: Constants.white,
          border: Border.all(color: Constants.gray200),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Constants.brand600),
            ),
            SizedBox(width: 8.w),
            PText(
              title: 'ai.thinking'.tr(),
              size: PSize.textSM,
              fontWeight: FontWeight.w500,
              fontColor: Constants.gray500,
            ),
          ],
        ),
      ),
    );
  }
}
