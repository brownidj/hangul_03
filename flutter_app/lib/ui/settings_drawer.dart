import 'package:flutter/material.dart';

import '../domain/accent.dart';
import 'presenters/hangul_presenter.dart';

class SettingsDrawer extends StatelessWidget {
  const SettingsDrawer({
    super.key,
    required this.presenter,
  });

  final HangulPresenter presenter;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListenableBuilder(
        listenable: presenter,
        builder: (context, _) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Playback Speed',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${presenter.wpm} wpm',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  Slider(
                    min: 40,
                    max: 160,
                    divisions: 3,
                    value: presenter.wpm.toDouble(),
                    label: '${presenter.wpm}',
                    onChanged: (value) {
                      presenter.setWpm(value.round());
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '40   80   120   160',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Choose hint accent',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    children: [
                      RadioListTile<String>(
                        title: Image.asset(
                          'assets/images/icons/UK_flag_icon.png',
                          width: 20,
                          height: 20,
                          fit: BoxFit.contain,
                        ),
                        value: 'british',
                        groupValue: presenter.accent.key,
                        onChanged: (value) {
                          if (value == null) {
                            return;
                          }
                          presenter.setAccent(
                            Accent.british,
                          );
                        },
                        dense: true,
                      ),
                      RadioListTile<String>(
                        title: Image.asset(
                          'assets/images/icons/AU_flag_icon.png',
                          width: 20,
                          height: 20,
                          fit: BoxFit.contain,
                        ),
                        value: 'australian',
                        groupValue: presenter.accent.key,
                        onChanged: (value) {
                          if (value == null) {
                            return;
                          }
                          presenter.setAccent(
                            Accent.australian,
                          );
                        },
                        dense: true,
                      ),
                      RadioListTile<String>(
                        title: Image.asset(
                          'assets/images/icons/US_flag_icon.png',
                          width: 20,
                          height: 20,
                          fit: BoxFit.contain,
                        ),
                        value: 'american',
                        groupValue: presenter.accent.key,
                        onChanged: (value) {
                          if (value == null) {
                            return;
                          }
                          presenter.setAccent(
                            Accent.american,
                          );
                        },
                        dense: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Include special syllables',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    subtitle: const Text(
                      'Show rare/marked combinations in selection.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    value: presenter.includeSpecialSyllables,
                    onChanged: presenter.setIncludeSpecialSyllables,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
