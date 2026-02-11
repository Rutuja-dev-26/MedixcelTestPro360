import 'package:flutter/material.dart';
import 'package:html_editor_enhanced/html_editor.dart';

class HtmlEditorWidget extends StatefulWidget {
  final String title1;
  final String title2;
  final HtmlEditorController controller1;
  final HtmlEditorController controller2;
  final String initialText1; // new
  final String initialText2; // new

  const HtmlEditorWidget({
    Key? key,
    required this.title1,
    required this.title2,
    required this.controller1,
    required this.controller2,
    required this.initialText1,
    required this.initialText2,
  }) : super(key: key);

  @override
  State<HtmlEditorWidget> createState() => _HtmlEditorWidgetState();
}

class _HtmlEditorWidgetState extends State<HtmlEditorWidget> {
  bool showFirst = true; // toggle between editors

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top bar with two clickable titles
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: Row(
              children: [
                _buildTab(widget.title1, showFirst, () => setState(() => showFirst = true)),
                const SizedBox(width: 10),
                _buildTab(widget.title2, !showFirst, () => setState(() => showFirst = false)),
              ],
            ),
          ),

          // Editor area
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: showFirst
                  ? _buildEditor(widget.controller1, widget.initialText1, key: const ValueKey(1))
                  : _buildEditor(widget.controller2, widget.initialText2, key: const ValueKey(2)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String text, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        style: TextStyle(
          color: isSelected ? Colors.black : Colors.grey[500],
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          fontSize: 16,
        ),
      ),
    );
  }

  /// Build editor and set `initialHtml` in onInit (no await, setText returns void)
  Widget _buildEditor(HtmlEditorController controller, String initialHtml, {Key? key}) {
    return HtmlEditor(
      key: key,
      controller: controller,
      htmlEditorOptions: const HtmlEditorOptions(
        shouldEnsureVisible: true,
        autoAdjustHeight: true,
        hint: '', // no hint
      ),
      htmlToolbarOptions: const HtmlToolbarOptions(
        toolbarType: ToolbarType.nativeExpandable,
        defaultToolbarButtons: [
          StyleButtons(),
          FontButtons(),
          FontSettingButtons(),
          ParagraphButtons(),
          InsertButtons(),
          OtherButtons(),
        ],
      ),
      callbacks: Callbacks(
        onInit: () {
          if (initialHtml.isNotEmpty) {
            controller.setText(initialHtml);
          }
        },
      ),
      otherOptions: const OtherOptions(
        decoration: BoxDecoration(),
      ),
    );
  }
}
