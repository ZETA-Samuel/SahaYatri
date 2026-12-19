import 'package:material_ui/material_ui.dart';

import '../theme/driver_theme.dart';

class DriverHeading extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;

  const DriverHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          eyebrow.toUpperCase(),

          style: const TextStyle(
            fontSize: 10,
            letterSpacing: 1.3,
            fontWeight: FontWeight.w700,
            color: DriverColors.primary,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .headlineLarge,
        ),

        const SizedBox(height: 5),

        Text(
          subtitle,

          style: const TextStyle(
            fontSize: 13,
            color: DriverColors.secondaryText,
          ),
        ),

        const SizedBox(height: 22),
      ],
    );
  }
}

class DriverCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const DriverCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,

      decoration: BoxDecoration(
        color: DriverColors.surface,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(
          color: DriverColors.border,
        ),
      ),

      child: child,
    );
  }
}

class DriverButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback? onPressed;

  const DriverButton({
    super.key,
    required this.text,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,

      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 19),

        label: Text(
          text,

          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class DriverSection extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onTap;

  const DriverSection({
    super.key,
    required this.title,
    this.action,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,

            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),

        if (action != null)
          TextButton(
            onPressed: onTap,
            child: Text(action!),
          ),
      ],
    );
  }
}

class DriverBadge extends StatelessWidget {
  final String text;
  final bool warning;

  const DriverBadge({
    super.key,
    required this.text,
    this.warning = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),

      decoration: BoxDecoration(
        color: warning
            ? DriverColors.warningBackground
            : DriverColors.accent,

        borderRadius: BorderRadius.circular(7),
      ),

      child: Text(
        text,

        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,

          color: warning
              ? DriverColors.moderate
              : DriverColors.primary,
        ),
      ),
    );
  }
}

class DriverNumber extends StatelessWidget {
  final String number;

  const DriverNumber({
    super.key,
    required this.number,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minWidth: 42,
        minHeight: 42,
      ),

      padding: const EdgeInsets.all(8),

      alignment: Alignment.center,

      decoration: BoxDecoration(
        color: DriverColors.accent,
        borderRadius: BorderRadius.circular(10),
      ),

      child: Text(
        number,

        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: DriverColors.primary,
        ),
      ),
    );
  }
}

class DriverNotice extends StatelessWidget {
  final String text;

  const DriverNotice({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: DriverColors.accent,
        borderRadius: BorderRadius.circular(10),
      ),

      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            size: 18,
            color: DriverColors.primary,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              text,

              style: const TextStyle(
                fontSize: 12,
                color: DriverColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void driverMessage(
  BuildContext context,
  String message,
) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: DriverColors.primary,
      ),
    );
}