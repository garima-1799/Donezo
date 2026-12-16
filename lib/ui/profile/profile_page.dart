
import 'package:Donezo/core/notification/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../home/home_view_model.dart';
import 'profile_view_model.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _editProfile(
      BuildContext context,
      ProfileViewModel vm,
      ) async {
    await showDialog<bool>(
      context: context,
      builder: (_) => EditProfileDialog(
        profileViewModel: vm,
      ),
    );
  }

  void _comingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Coming soon!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>();
    final home = context.watch<HomeViewModel>();

    if (profile.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
        children: [
          // PROFILE HEADER
          Center(
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 65,
                      backgroundColor: kBannerBg,
                      child: Text(
                        profile.name.isEmpty
                            ? 'U'
                            : profile.name[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 46,
                          color: kGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        backgroundColor: kGreen,
                        child: IconButton(
                          onPressed: () =>
                              _editProfile(context, profile),
                          icon: const Icon(
                            Icons.edit,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  profile.name,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: kTextDark,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  profile.tagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    color: kTextMuted,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 26),

          // STATISTICS
          Container(
            padding: const EdgeInsets.symmetric(vertical: 22),
            decoration: _cardDecoration(),
            child: Row(
              children: [
                _StatItem(
                  icon: Icons.local_fire_department_outlined,
                  value: '${home.currentStreak} days',
                  label: 'STREAK',
                ),
                _StatItem(
                  icon: Icons.check_circle_outline,
                  value: '${home.totalCompletedTasks}',
                  label: 'COMPLETED',
                ),
                const _StatItem(
                  icon: Icons.people_outline,
                  value: '0',
                  label: 'FRIENDS',
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // PAIRED FRIENDS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _SectionTitle('Paired friends'),
              _Pill(
                label: '0 active',
                background: kBannerBg,
                foreground: kGreen,
              ),
            ],
          ),

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(22),
            decoration: _cardDecoration(),
            child: const Column(
              children: [
                Icon(
                  Icons.people_outline,
                  size: 38,
                  color: kTextMuted,
                ),
                SizedBox(height: 10),
                Text(
                  'No paired friends yet',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: kTextDark,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Your paired friends will appear here.',
                  style: TextStyle(
                    fontSize: 13,
                    color: kTextMuted,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            height: 58,
            child: ElevatedButton.icon(
              onPressed: () => _comingSoon(context),
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Enter invite code'),
              style: ElevatedButton.styleFrom(
                backgroundColor: kBannerBg,
                foregroundColor: kGreen,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),

          const _SectionTitle('Preferences'),
          const SizedBox(height: 14),

          // PREFERENCES
          Container(
            decoration: _cardDecoration(),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(
                    Icons.notifications_none,
                    color: kTextMuted,
                  ),
                  title: const Text('Notifications'),
                  value: profile.notificationsEnabled,
                  activeTrackColor: kGreen,

                  onChanged: (enabled) async {
                    if (enabled) {
                      await NotificationService.instance.requestPermissions();
                    }

                    await profile.setNotifications(enabled);

                    await NotificationService.instance.syncTaskReminders(
                      tasks: home.allTasks,
                      enabled: enabled,
                    );
                  },
                ),

                const Divider(
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                ),

                ListTile(
                  leading: const Icon(
                    Icons.palette_outlined,
                    color: kTextMuted,
                  ),
                  title: const Text('Theme'),
                  trailing: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Light'),
                      SizedBox(width: 8),
                      Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () => _comingSoon(context),
                ),

                const Divider(
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                ),
                ElevatedButton(
                  onPressed: () async {
                    await NotificationService.instance.requestPermissions();

                    await NotificationService.instance.showTestNotification();
                  },
                  child: const Text('Test Notification'),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.logout,
                    color: Colors.red,
                  ),
                  title: const Text(
                    'Sign out',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () => _comingSoon(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: kGreen, size: 21),
              const SizedBox(width: 5),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: kTextDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: kTextMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: kTextDark,
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class EditProfileDialog extends StatefulWidget {
  const EditProfileDialog({
    super.key,
    required this.profileViewModel,
  });

  final ProfileViewModel profileViewModel;

  @override
  State<EditProfileDialog> createState() =>
      _EditProfileDialogState();
}

class _EditProfileDialogState
    extends State<EditProfileDialog> {

  late TextEditingController nameController;
  late TextEditingController taglineController;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.profileViewModel.name,
    );

    taglineController = TextEditingController(
      text: widget.profileViewModel.tagline,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    taglineController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    await widget.profileViewModel.updateProfile(
      name: nameController.text,
      tagline: taglineController.text,
    );

    if (!mounted) return;

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Edit Profile'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Name',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: taglineController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Tagline',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: saveProfile,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.035),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );
}
