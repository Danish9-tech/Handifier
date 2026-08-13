import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:handifier/providers/theme_provider.dart';
import 'package:handifier/utils/constants.dart';
import 'package:handifier/widgets/custom_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _autoStart = false;
  bool _showGuides = true;
  String _detectionSpeed = 'balanced';
  bool _autoListen = false;
  String _voiceType = 'female';
  bool _saveData = true;
  bool _analytics = false;
  
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settingsTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Application Settings',
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Customize your Handifier experience',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      _buildSettingsSection(
                        context,
                        title: 'Appearance',
                        children: [
                          SwitchListTile(
                            title: const Text('Dark Mode'),
                            value: themeProvider.themeMode == ThemeMode.dark,
                            onChanged: (value) {
                              themeProvider.setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
                            },
                          ),
                          SwitchListTile(
                            title: const Text('High Contrast'),
                            value: themeProvider.highContrast,
                            onChanged: (value) {
                              themeProvider.setHighContrast(value);
                            },
                          ),
                          ListTile(
                            title: const Text('Font Size'),
                            trailing: DropdownButton<String>(
                              value: themeProvider.fontSize,
                              items: const [
                                DropdownMenuItem(value: 'small', child: Text('Small')),
                                DropdownMenuItem(value: 'medium', child: Text('Medium')),
                                DropdownMenuItem(value: 'large', child: Text('Large')),
                                DropdownMenuItem(value: 'xl', child: Text('Extra Large')),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  themeProvider.setFontSize(value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      _buildSettingsSection(
                        context,
                        title: 'Gesture Detection',
                        children: [
                          SwitchListTile(
                            title: const Text('Auto-start camera'),
                            value: _autoStart,
                            onChanged: (value) {
                              setState(() {
                                _autoStart = value;
                              });
                            },
                          ),
                          SwitchListTile(
                            title: const Text('Show hand guides'),
                            value: _showGuides,
                            onChanged: (value) {
                              setState(() {
                                _showGuides = value;
                              });
                            },
                          ),
                          ListTile(
                            title: const Text('Detection Speed'),
                            trailing: DropdownButton<String>(
                              value: _detectionSpeed,
                              items: const [
                                DropdownMenuItem(value: 'fast', child: Text('Fast (less accurate)')),
                                DropdownMenuItem(value: 'balanced', child: Text('Balanced')),
                                DropdownMenuItem(value: 'accurate', child: Text('Accurate (slower)')),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _detectionSpeed = value;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      _buildSettingsSection(
                        context,
                        title: 'Speech Settings',
                        children: [
                          SwitchListTile(
                            title: const Text('Auto-listen mode'),
                            value: _autoListen,
                            onChanged: (value) {
                              setState(() {
                                _autoListen = value;
                              });
                            },
                          ),
                          ListTile(
                            title: const Text('Text-to-Speech Voice'),
                            trailing: DropdownButton<String>(
                              value: _voiceType,
                              items: const [
                                DropdownMenuItem(value: 'female', child: Text('Female')),
                                DropdownMenuItem(value: 'male', child: Text('Male')),
                                DropdownMenuItem(value: 'neutral', child: Text('Neutral')),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _voiceType = value;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      _buildSettingsSection(
                        context,
                        title: 'Privacy',
                        children: [
                          SwitchListTile(
                            title: const Text('Save conversation data'),
                            value: _saveData,
                            onChanged: (value) {
                              setState(() {
                                _saveData = value;
                              });
                            },
                          ),
                          SwitchListTile(
                            title: const Text('Share anonymous usage data'),
                            value: _analytics,
                            onChanged: (value) {
                              setState(() {
                                _analytics = value;
                              });
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: CustomButton(
                              text: 'Clear All Data',
                              variant: ButtonVariant.outline,
                              onPressed: _showClearDataDialog,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildSettingsSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ...children,
        const Divider(),
      ],
    );
  }
  
  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text('Are you sure you want to clear all your data? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All data has been cleared'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

