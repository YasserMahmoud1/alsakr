import 'package:flutter/material.dart';
import 'package:alsaqr/core/themes/colors/app_colors.dart';

class PlateChar {
  final String label;
  final String value;
  const PlateChar(this.label, this.value);
}

class PlateEditorPanel extends StatefulWidget {
  final String initialValue;
  final ValueChanged<String> onSave;
  final VoidCallback onSubmit;
  final String? actionLabel;
  final bool showActionButton;

  const PlateEditorPanel({
    super.key,
    required this.initialValue,
    required this.onSave,
    required this.onSubmit,
    this.actionLabel,
    this.showActionButton = true,
  });

  @override
  State<PlateEditorPanel> createState() => _PlateEditorPanelState();
}

class _PlateEditorPanelState extends State<PlateEditorPanel> {
  late List<String> _chars;
  int _selectedIndex = 0;

  final List<PlateChar> _arabicLetters = [
    const PlateChar('ح', 'ح'),
    const PlateChar('هـ', 'ه'),
    const PlateChar('ع', 'ع'),
    const PlateChar('ق', 'ق'),
    const PlateChar('ص', 'ص'),
    const PlateChar('ط', 'ط'),
    const PlateChar('ك', 'ك'),
    const PlateChar('م', 'م'),
    const PlateChar('ن', 'ن'),
    const PlateChar('ا', 'ا'),
    const PlateChar('ب', 'ب'),
    const PlateChar('ل', 'ل'),
    const PlateChar('س', 'س'),
    const PlateChar('د', 'د'),
    const PlateChar('و', 'و'),
    const PlateChar('ي', 'ي'),
    const PlateChar('ر', 'ر'),
  ];

  @override
  void initState() {
    super.initState();
    _chars = List.filled(7, '');
    final chars = widget.initialValue.split('');
    for (int i = 0; i < chars.length && i < 7; i++) {
      _chars[i] = chars[i];
    }
    _selectedIndex = _chars.indexWhere((c) => c.isEmpty);
    if (_selectedIndex == -1) _selectedIndex = 0;
  }

  bool get _isLetterSlot => _selectedIndex < 3;

  void _handleKeyPress(String value) {
    if (value == 'ACTION') {
      if (_chars.where((c) => c.isNotEmpty).length == 7) {
        widget.onSubmit();
      }
      return;
    }
    if (value == '⌫') {
      _handleBackspace();
      return;
    }
    if (value.isEmpty) return;

    setState(() {
      _chars[_selectedIndex] = value;
      widget.onSave(_chars.join()); // Join without spaces for storage

      // Auto-submit ONLY if button is hidden (Add Mode) and full
      if (!widget.showActionButton && _chars.every((c) => c.isNotEmpty)) {
        widget.onSubmit();
      }

      if (_selectedIndex < 6) {
        _selectedIndex++;
      }
    });
  }

  void _handleBackspace() {
    setState(() {
      if (_chars[_selectedIndex].isEmpty && _selectedIndex > 0) {
        _selectedIndex--;
      }
      _chars[_selectedIndex] = '';
      widget.onSave(_chars.join());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Letters Group (Right Side)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (i) => _buildSlot(i)),
                  ),
                  const SizedBox(width: 16),
                  // Numbers Group (Left Side) - Force LTR
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(4, (i) => _buildSlot(i + 3)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Expanded(
                      child: _isLetterSlot
                          ? _buildLetterGrid()
                          : _buildNumberGrid(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlot(int index) {
    final isSelected = _selectedIndex == index;
    // Map back 'ه' to 'هـ' for display if needed?
    // User requested "I Can use هـ instead of ه" which usually implies 'هـ' on KEYBOARD, but 'ه' in VALUE.
    // So the slot should probably show the value 'ه' (or whatever is stored).
    // If they want the slot to show 'هـ' when the value is 'ه', I would need a reverse lookup map.
    // For now, I will display the value stored in _chars (which is 'ه').

    return GestureDetector(
      onTap: () {
        setState(() {
          if (_chars[index].isEmpty) {
            int firstEmpty = _chars.indexWhere((c) => c.isEmpty);
            if (firstEmpty != -1 && index > firstEmpty) {
              _selectedIndex = firstEmpty;
            } else {
              _selectedIndex = index;
            }
          } else {
            _selectedIndex = index;
          }
        });
      },
      child: Container(
        width: 40,
        height: 50,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryColor(context).withOpacity(0.1)
              : Colors.grey.withOpacity(0.1),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryColor(context)
                : Colors.grey.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          _chars[index],
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildLetterGrid() {
    return Column(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildKeyboardRow(_arabicLetters.sublist(0, 6)),
              _buildKeyboardRow(_arabicLetters.sublist(6, 12)),
              _buildKeyboardRow(_arabicLetters.sublist(12, 17)),
            ],
          ),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            height: 48,
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(1.0),
                    child: widget.showActionButton
                        ? _buildKey(
                            'ACTION',
                            isLetter: true,
                            height: double.infinity,
                          )
                        : const SizedBox(),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(1.0),
                    child: _buildKey(
                      '⌫',
                      isLetter: true,
                      height: double.infinity,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildKeyboardRow(List<PlateChar> chars) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: chars.map((char) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(1.0),
              child: _buildKey(
                char.value,
                label: char.label,
                isLetter: true,
                height: double.infinity,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNumberGrid() {
    // Manual construction for maximum space and alignment control
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          _buildNumberRow(['1', '2', '3']),
          _buildNumberRow(['4', '5', '6']),
          _buildNumberRow(['7', '8', '9']),
          // Bottom Row
          SizedBox(
            height: 48,
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(1.0),
                    child: widget.showActionButton
                        ? _buildKey(
                            'ACTION',
                            isLetter: false,
                            height: double.infinity,
                          )
                        : const SizedBox(),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(1.0),
                    child: _buildKey(
                      '0',
                      isLetter: false,
                      height: double.infinity,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(1.0),
                    child: _buildKey(
                      '⌫',
                      isLetter: false,
                      height: double.infinity,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildNumberRow(List<String> chars) {
    return Expanded(
      child: Row(
        children: chars
            .map(
              (c) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(1.0),
                  child: _buildKey(c, isLetter: false, height: double.infinity),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildKey(
    String value, {
    required bool isLetter,
    String? label,
    double? customWidth,
    double? height,
  }) {
    bool isBackspace = value == '⌫';
    bool isAction = value == 'ACTION';

    if (value.isEmpty) return const SizedBox();

    final bool isActionDisabled =
        isAction && _chars.where((c) => c.isNotEmpty).length < 7;

    return GestureDetector(
      onTap: isActionDisabled ? null : () => _handleKeyPress(value),
      child: Container(
        width: customWidth ?? (isLetter ? 48 : null),
        height: height ?? (isLetter ? 48 : null),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isBackspace
              ? Colors.red.withOpacity(0.1)
              : isAction
              ? (isActionDisabled
                    ? Colors.grey
                    : AppColors.primaryColor(context))
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isBackspace
                ? Colors.transparent
                : isAction
                ? Colors.transparent
                : Colors.grey.withOpacity(0.2),
          ),
          boxShadow: (isBackspace || isAction)
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    offset: const Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
        ),
        child: isBackspace
            ? const Icon(Icons.backspace_outlined, color: Colors.red)
            : isAction
            ? Text(
                widget.actionLabel ?? 'ADD', // Default to ADD if null/adding
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              )
            : Text(
                label ?? value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
