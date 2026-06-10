import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/ui.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Antoni Ashraf',
                      style: text.headlineMedium!.copyWith(fontSize: 24),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: W.gray100,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.star, size: 14, color: W.gold),
                          SizedBox(width: 4),
                          Text(
                            '4.90',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const CircleAvatar(
                radius: 32,
                backgroundColor: W.ink,
                child: Text(
                  'AA',
                  style: TextStyle(
                    color: W.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Quick actions.
          Row(
            children: const [
              _QuickAction(icon: Icons.help_outline, label: 'Help'),
              SizedBox(width: 10),
              _QuickAction(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Wallet',
              ),
              SizedBox(width: 10),
              _QuickAction(icon: Icons.receipt_long_outlined, label: 'Activity'),
            ],
          ),
          const SizedBox(height: 20),

          // Membership banner.
          Pressable(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: W.goldBg,
                borderRadius: BorderRadius.circular(W.rMd),
              ),
              child: Row(
                children: [
                  const Icon(Icons.workspace_premium, color: W.gold, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Wasalny One',
                          style: text.titleMedium!.copyWith(fontSize: 15),
                        ),
                        Text(
                          'Save 5% on every ride · 1 month free',
                          style: text.bodySmall!.copyWith(fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: W.gray500),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Settings list.
          for (final (icon, label) in const [
            (Icons.person_outline, 'Manage account'),
            (Icons.star_border, 'Saved places'),
            (Icons.lock_outline, 'Privacy & data'),
            (Icons.mail_outline, 'Messages'),
            (Icons.card_giftcard, 'Send a gift'),
            (Icons.business_center_outlined, 'Set up your business profile'),
            (Icons.settings_outlined, 'Settings'),
            (Icons.info_outline, 'Legal'),
          ])
            PlaceRow(
              icon: icon,
              title: label,
              trailing: const Icon(Icons.chevron_right, color: W.gray400),
              onTap: () {},
            ),
          const Divider(height: 24),
          PlaceRow(
            icon: Icons.logout,
            title: 'Sign out',
            onTap: () {},
          ),
          const SizedBox(height: 12),
          Center(
            child: Text('Wasalny v1.0.0', style: text.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Pressable(
        onTap: () {},
        child: Container(
          height: 78,
          decoration: BoxDecoration(
            color: W.gray100,
            borderRadius: BorderRadius.circular(W.rMd),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
