import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SearchBarWidget extends StatefulWidget {
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback? onVoiceSearch;
  final bool isListening;

  const SearchBarWidget({
    Key? key,
    required this.searchQuery,
    required this.onSearchChanged,
    this.onVoiceSearch,
    this.isListening = false,
  }) : super(key: key);

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  late TextEditingController _controller;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.searchQuery);
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: isDarkMode ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDarkMode ? AppTheme.shadowDark : AppTheme.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        onChanged: widget.onSearchChanged,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: isDarkMode
                  ? AppTheme.textPrimaryDark
                  : AppTheme.textPrimaryLight,
            ),
        decoration: InputDecoration(
          hintText: 'Search transactions...',
          hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDarkMode
                    ? AppTheme.textMutedDark
                    : AppTheme.textMutedLight,
              ),
          prefixIcon: Padding(
            padding: EdgeInsets.all(3.w),
            child: CustomIconWidget(
              iconName: 'search',
              color: isDarkMode
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondaryLight,
              size: 5.w,
            ),
          ),
          suffixIcon: widget.searchQuery.isNotEmpty
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.onVoiceSearch != null) ...[
                      GestureDetector(
                        onTap: widget.onVoiceSearch,
                        child: Container(
                          padding: EdgeInsets.all(2.w),
                          child: CustomIconWidget(
                            iconName: widget.isListening ? 'mic' : 'mic_none',
                            color: widget.isListening
                                ? (isDarkMode
                                    ? AppTheme.warningDark
                                    : AppTheme.warningLight)
                                : (isDarkMode
                                    ? AppTheme.textSecondaryDark
                                    : AppTheme.textSecondaryLight),
                            size: 5.w,
                          ),
                        ),
                      ),
                    ],
                    GestureDetector(
                      onTap: () {
                        _controller.clear();
                        widget.onSearchChanged('');
                      },
                      child: Container(
                        padding: EdgeInsets.all(2.w),
                        child: CustomIconWidget(
                          iconName: 'clear',
                          color: isDarkMode
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                          size: 5.w,
                        ),
                      ),
                    ),
                    SizedBox(width: 2.w),
                  ],
                )
              : widget.onVoiceSearch != null
                  ? GestureDetector(
                      onTap: widget.onVoiceSearch,
                      child: Container(
                        padding: EdgeInsets.all(3.w),
                        child: CustomIconWidget(
                          iconName: widget.isListening ? 'mic' : 'mic_none',
                          color: widget.isListening
                              ? (isDarkMode
                                  ? AppTheme.warningDark
                                  : AppTheme.warningLight)
                              : (isDarkMode
                                  ? AppTheme.textSecondaryDark
                                  : AppTheme.textSecondaryLight),
                          size: 5.w,
                        ),
                      ),
                    )
                  : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
        ),
      ),
    );
  }
}
