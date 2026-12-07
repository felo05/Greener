import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/widgets/p_image.dart';
import 'package:greener/core/widgets/universal_dropdown.dart';
import 'package:material_ui/material_ui.dart';
import 'package:collection/collection.dart';

class PDropdown extends StatefulWidget {
  final List<String> menuNames;
  final List<Widget>? menuIcons;
  final void Function(String? value) onChanged;
  const PDropdown(
      {super.key,
      required this.menuNames,
      this.menuIcons,
      required this.onChanged});

  @override
  State<PDropdown> createState() => _PDropdownState();
}

class _PDropdownState extends State<PDropdown> {
  String? selectedValue;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 150,
        child: UniversalDropdown<String>(
          label: '',
          placeholder: 'Select Option',
          optionGroups: [
            DropdownOptionGroup(
              options: widget.menuNames
                  .mapIndexed((i, item) => DropdownOption<String>(
                        value: item,
                        label: item,
                        icon: widget.menuIcons != null
                            ? widget.menuIcons![i]
                            : null,
                      ))
                  .toList(),
            ),
          ],
          selectedValues: selectedValue != null ? [selectedValue!] : [],
          onChanged: (List<String> values) {
            if (values.isNotEmpty) {
              setState(() {
                selectedValue = values.first;
              });
              widget.onChanged(selectedValue);
            }
          },
          isMultiSelect: false,
          iconOnly: true,
          prefixIcon: const PImage(
            "Dots_setting",
            color: Constants.yellow1,
            height: 25,
            width: 25,
          ),
        ),
      ),
    );
  }
}
