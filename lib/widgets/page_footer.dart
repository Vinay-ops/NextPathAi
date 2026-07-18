import 'package:flutter/material.dart';
import '../core/app_utils.dart';

class PageFooter extends StatelessWidget {
  const PageFooter({super.key});

  static const _links = {
    'Privacy Policy':
        'We respect your privacy. Your data is used only to provide career guidance and is never sold to third parties.',
    'Terms of Service':
        'By using NextPath AI, you agree to use the platform for educational and career guidance purposes.',
    'Contact Support':
        'Email us at support@nextpath.ai for help with your account or career guidance features.',
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            '© 2026 NextPath AI. Built by VB Developer.',
            style: TextStyle(color: Colors.black45, fontSize: 12),
          ),
          Row(
            children: _links.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(left: 24),
                child: InkWell(
                  onTap: () => showInfoDialog(
                    context,
                    title: entry.key,
                    message: entry.value,
                  ),
                  child: Text(
                    entry.key,
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
