import 'package:Donezo/core/notification/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../auth/auth_page.dart';
import '../auth/auth_view_model.dart';
import '../../data/repositories/friend_repository.dart';
import '../../data/repositories/user_profile_repository.dart';

import '../../core/theme.dart';
import '../home/home_view_model.dart';
import 'profile_view_model.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _showAddFriendDialog(
    BuildContext context,
    FriendRepository repository,
    User user,
    String currentName,
  ) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var submitting = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add a friend'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              textCapitalization: TextCapitalization.characters,
              maxLength: 8,
              decoration: const InputDecoration(
                labelText: 'Friend invite code',
                hintText: 'e.g. SUGJYHSP',
              ),
              validator: (value) => value == null || value.trim().length != 8
                  ? 'Enter the 8-character invite code.'
                  : null,
            ),
          ),
          actions: [
            TextButton(
              onPressed: submitting ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: submitting
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => submitting = true);
                      try {
                        await repository.sendFriendRequest(
                          currentUser: user,
                          senderName: currentName,
                          inviteCode: controller.text,
                        );
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Friend request sent.'),
                            ),
                          );
                        }
                      } catch (e) {
                        setDialogState(() => submitting = false);
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(e.toString())));
                      }
                    },
              child: submitting
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Send request'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  Future<void> _editProfile(BuildContext context, ProfileViewModel vm) async {
    await showDialog<bool>(
      context: context,
      builder: (_) => EditProfileDialog(
        profileViewModel: vm,
        user: context.read<AuthViewModel>().currentUser,
        userProfileRepository: context.read<UserProfileRepository>(),
      ),
    );
  }

  void _comingSoon(BuildContext context) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Coming soon!')));
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>();
    final home = context.watch<HomeViewModel>();
    final auth = context.watch<AuthViewModel>();
    final user = auth.currentUser;
    final friendRepository = context.read<FriendRepository>();
    final userProfileRepository = context.read<UserProfileRepository>();

    if (profile.isLoading) {
      return const Center(child: CircularProgressIndicator());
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
                      backgroundImage: profile.photoBytes != null
                          ? MemoryImage(profile.photoBytes!)
                          : (user?.photoURL != null
                                    ? NetworkImage(user!.photoURL!)
                                    : null)
                                as ImageProvider?,
                      child:
                          profile.photoBytes == null && user?.photoURL == null
                          ? Text(
                              profile.name.isEmpty
                                  ? 'U'
                                  : profile.name[0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 46,
                                color: kGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        backgroundColor: kGreen,
                        child: IconButton(
                          onPressed: () async {
                            await profile.pickProfilePhoto();
                          },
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
                  style: const TextStyle(fontSize: 15, color: kTextMuted),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _editProfile(context, profile),
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Edit profile'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 26),

          // ACCOUNT
          Container(
            padding: const EdgeInsets.all(18),
            decoration: _cardDecoration(),
            child: user == null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Donezo account',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: kTextDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Sign in to share tasks and access your account.',
                        style: TextStyle(color: kTextMuted),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AuthPage(),
                              ),
                            );
                          },
                          child: const Text('Sign in / Create account'),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: kBannerBg,
                            child: Icon(Icons.verified_user, color: kGreen),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Signed in',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: kTextDark,
                                  ),
                                ),
                                Text(
                                  user.email ?? user.displayName ?? 'Account',
                                  style: const TextStyle(
                                    color: kTextMuted,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.logout, color: Colors.red),
                          label: const Text(
                            'Sign out',
                            style: TextStyle(color: Colors.red),
                          ),
                          onPressed: auth.isLoading
                              ? null
                              : () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (dialogContext) => AlertDialog(
                                      title: const Text('Sign out?'),
                                      content: const Text(
                                        'Are you sure you want to sign out? '
                                        'You can continue using Donezo as a guest.',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(
                                            dialogContext,
                                            false,
                                          ),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.pop(
                                            dialogContext,
                                            true,
                                          ),
                                          child: const Text('Sign out'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirmed != true || !context.mounted) {
                                    return;
                                  }

                                  final authViewModel = context
                                      .read<AuthViewModel>();
                                  final success = await authViewModel.signOut();

                                  if (!context.mounted) return;

                                  if (!success) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          authViewModel.errorMessage ?? 'Could not sign out. Please try again.',
                                        ),
                                      ),
                                    );
                                  }
                                },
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
                _StatItem(
                  icon: Icons.people_outline,
                  value: user == null ? '0' : '…',
                  label: 'FRIENDS',
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // MY FRIEND CODE
          if (user != null) ...[
            const _SectionTitle('Your friend code'),
            const SizedBox(height: 14),
            FutureBuilder<Map<String, dynamic>?>(
              future: userProfileRepository.getMyProfile(user.uid),
              builder: (context, snapshot) {
                final code = snapshot.data?['inviteCode'] as String?;
                return Container(
                  padding: const EdgeInsets.all(18),
                  decoration: _cardDecoration(),
                  child: Row(
                    children: [
                      const Icon(Icons.qr_code_2, color: kGreen, size: 30),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Share this code with a friend',
                              style: TextStyle(color: kTextMuted),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              snapshot.connectionState ==
                                      ConnectionState.waiting
                                  ? 'Loading code…'
                                  : (code ?? 'Code unavailable'),
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                                color: kGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copy code',
                        onPressed: code == null
                            ? null
                            : () async {
                                await Clipboard.setData(
                                  ClipboardData(text: code),
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Friend code copied.'),
                                    ),
                                  );
                                }
                              },
                        icon: const Icon(Icons.copy),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () => _showAddFriendDialog(
                  context,
                  friendRepository,
                  user,
                  profile.name,
                ),
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Enter friend invite code'),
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
            const SizedBox(height: 28),

            const _SectionTitle('Friend requests'),
            const SizedBox(height: 12),
            StreamBuilder(
              stream: friendRepository.watchIncomingRequests(user.uid),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _InfoCard(message: 'Could not load friend requests.');
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const _InfoCard(
                    message: 'No pending friend requests.',
                  );
                }
                return Column(
                  children: snapshot.data!.docs.map((requestDoc) {
                    final request = requestDoc.data();
                    final senderName = request['fromName'] ?? 'Donezo user';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: _cardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$senderName wants to pair with you',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: kTextDark,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    try {
                                      await friendRepository
                                          .acceptFriendRequest(
                                            requestId: requestDoc.id,
                                            currentUser: user,
                                            currentUserName: profile.name,
                                          );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'You are now paired with $senderName.',
                                            ),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(content: Text(e.toString())),
                                        );
                                      }
                                    }
                                  },
                                  child: const Text('Accept'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () async {
                                    try {
                                      await friendRepository
                                          .declineFriendRequest(
                                            requestId: requestDoc.id,
                                            currentUid: user.uid,
                                          );
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(content: Text(e.toString())),
                                        );
                                      }
                                    }
                                  },
                                  child: const Text('Decline'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 28),
          ],

          // PAIRED FRIENDS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _SectionTitle('Paired friends'),
              if (user != null)
                StreamBuilder(
                  stream: friendRepository.watchFriends(user.uid),
                  builder: (context, snapshot) {
                    final count = snapshot.data?.docs.length ?? 0;
                    return _Pill(
                      label: '$count paired',
                      background: kBannerBg,
                      foreground: kGreen,
                    );
                  },
                )
              else
                const _Pill(
                  label: 'Sign in required',
                  background: kBannerBg,
                  foreground: kGreen,
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (user == null)
            const _InfoCard(message: 'Sign in to connect with friends.')
          else
            StreamBuilder(
              stream: friendRepository.watchFriends(user.uid),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const _InfoCard(
                    message: 'Could not load paired friends.',
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const _InfoCard(
                    message: 'No paired friends yet. Share your code or enter a friend’s code to connect.',
                  );
                }
                return Column(
                  children: docs.map((friendship) {
                    final data = friendship.data();
                    final members = Map<String, dynamic>.from(
                      data['members'] as Map? ?? {},
                    );
                    final otherUid = (data['memberUids'] as List)
                        .cast<String>()
                        .firstWhere((id) => id != user.uid);
                    final friend = Map<String, dynamic>.from(
                      members[otherUid] as Map? ?? {},
                    );
                    final friendName = friend['displayName'] ?? 'Donezo friend';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: _cardDecoration(),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: kBannerBg,
                            child: Text(
                              friendName.toString().isEmpty
                                  ? '?'
                                  : friendName.toString()[0].toUpperCase(),
                              style: const TextStyle(color: kGreen),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              friendName.toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: kTextDark,
                              ),
                            ),
                          ),
                          const Icon(Icons.check_circle, color: kGreen),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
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
                      final granted =
                      await NotificationService.instance.requestPermissions();

                      if (!context.mounted) return;

                      if (!granted) {
                        await profile.setNotifications(false);

                        await NotificationService.instance.syncTaskReminders(
                          tasks: home.allTasks,
                          enabled: false,
                        );

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Notification permission is required to enable reminders.',
                            ),
                          ),
                        );
                        return;
                      }
                    }

                    await profile.setNotifications(enabled);

                    await NotificationService.instance.syncTaskReminders(
                      tasks: home.allTasks,
                      enabled: enabled,
                    );
                  },
                ),

                const Divider(height: 1, indent: 20, endIndent: 20),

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

                const Divider(height: 1, indent: 20, endIndent: 20),
                /* ElevatedButton(
                  onPressed: () async {
                    await NotificationService.instance.requestPermissions();

                    // await NotificationService.instance.showTestNotification();
                  },
                  child: const Text('Test Notification'),
                ),*/
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: kTextMuted),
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
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: TextStyle(color: foreground, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class EditProfileDialog extends StatefulWidget {
  const EditProfileDialog({
    super.key,
    required this.profileViewModel,
    required this.user,
    required this.userProfileRepository,
  });

  final ProfileViewModel profileViewModel;
  final User? user;
  final UserProfileRepository userProfileRepository;

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late TextEditingController nameController;
  late TextEditingController taglineController;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(text: widget.profileViewModel.name);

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
    final name = nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Name cannot be empty.')));
      return;
    }

    setState(() => isSaving = true);
    try {
      await widget.profileViewModel.updateProfile(
        name: name,
        tagline: taglineController.text,
      );

      if (widget.user != null) {
        await widget.userProfileRepository.updateProfile(
          user: widget.user!,
          displayName: name,
          bio: taglineController.text,
        );
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update profile: $e')));
    }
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
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: taglineController,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Tagline'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: isSaving ? null : saveProfile,
          child: isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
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
