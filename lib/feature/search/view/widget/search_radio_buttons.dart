import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/widgets/p_text.dart';
import '../../model/search_topic.dart';
import '../../viewmodel/search_cubit.dart';

class SearchRadioButtons extends StatefulWidget {
  const SearchRadioButtons({super.key});

  @override
  State<SearchRadioButtons> createState() => SearchRadioButtonsState();
}

/// Picks the [SearchTopic]. The cubit owns the topic; this only mirrors it
/// for the selection highlight.
class SearchRadioButtonsState extends State<SearchRadioButtons> {
  late SearchTopic _selected = context.read<SearchCubit>().topic;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: SearchTopic.values.map((topic) {
          final isSelected = _selected == topic;
          return Expanded(
            child: InkWell(
              onTap: () => _onTopicChanged(topic),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Constants.brand600.withValues(alpha: 0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? Constants.brand600 : Constants.gray300,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? Constants.brand600
                            : Colors.transparent,
                        border: Border.all(
                          color: isSelected
                              ? Constants.brand600
                              : Constants.gray400,
                          width: 2,
                        ),
                      ),
                      child: isSelected
                          ? Center(
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: PText(
                        title: topic.label.tr(),
                        size: PSize.textSM,
                        fontColor:
                            isSelected ? Constants.brand600 : Constants.gray800,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _onTopicChanged(SearchTopic topic) {
    if (topic == _selected) return;
    setState(() => _selected = topic);
    context.read<SearchCubit>().selectTopic(topic);
  }
}
