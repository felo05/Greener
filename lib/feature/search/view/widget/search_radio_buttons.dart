import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/kapi.dart';
import '../../../../core/constants/kcolors.dart';
import '../../../../core/widgets/custom_text.dart';
import '../../viewmodel/search_cubit.dart';


class SearchRadioButtons extends StatefulWidget {
  const SearchRadioButtons({super.key});

  @override
  State<SearchRadioButtons> createState() => SearchRadioButtonsState();
}

class SearchRadioButtonsState extends State<SearchRadioButtons> {
  static String selectedValue = KApi.speciesList;
  static  final List<Map<String, String>> _radioOptions = [
    {"title": "Plant", "value": KApi.speciesList},
    {"title": "Disease", "value": KApi.disease},
    {"title": "FAQ", "value": KApi.faq},
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: _radioOptions.map((button) {
          final isSelected = selectedValue == button["value"];
          return Expanded(
            child: InkWell(
              onTap: () => _onTopicChanged(button["value"]!),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                decoration: BoxDecoration(
                  color: isSelected ? baseColor.withValues(alpha: 0.1) : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? baseColor : Colors.grey.shade300,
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
                        color: isSelected ? baseColor : Colors.transparent,
                        border: Border.all(
                          color: isSelected ? baseColor : Colors.grey,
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
                      child: CustomText(
                        text: button["title"]!,
                        textSize: 14,
                        textColor: isSelected ? baseColor : Colors.black87,
                        textWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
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

  void _onTopicChanged(String value) {
    if (value == selectedValue) return;

    setState(() {
      selectedValue = value;
    });
    final cubit = context.read<SearchCubit>();
    if (cubit.currentQuery?.isNotEmpty == true) {
      cubit.changeSearchTopic(selectedValue);
    }
  }
}
