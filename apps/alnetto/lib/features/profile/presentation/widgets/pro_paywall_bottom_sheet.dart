import 'dart:async';

import 'package:alnetto/app/app_info.dart';
import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/features/profile/application/profile_controller.dart';
import 'package:alnetto/features/profile/application/profile_state.dart';
import 'package:alnetto/features/profile/infrastructure/cloud_sync_service.dart';
import 'package:alnetto/features/profile/infrastructure/pro_waitlist_service.dart';
import 'package:alnetto/features/profile/presentation/auth_account_flow_helper.dart';
import 'package:alnetto/features/profile/presentation/widgets/pro_paywall_header.dart';
import 'package:alnetto/features/profile/presentation/widgets/pro_paywall_sections.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet showcasing AlNetto PRO features and the Beta smoke-test waitlist.
class ProPaywallBottomSheet extends ConsumerStatefulWidget {
  /// Creates a [ProPaywallBottomSheet].
  const ProPaywallBottomSheet({required this.source, super.key});

  /// Feature entry point from which this paywall was launched.
  final ProPaywallSource source;

  /// Displays the AlNetto PRO paywall / waitlist sheet modally.
  static Future<void> show(BuildContext context, {required ProPaywallSource source}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ProPaywallBottomSheet(source: source),
    );
  }

  @override
  ConsumerState<ProPaywallBottomSheet> createState() => _ProPaywallBottomSheetState();
}

class _ProPaywallBottomSheetState extends ConsumerState<ProPaywallBottomSheet> {
  bool _hasTrackedView = false;
  bool _isCheckingStatus = false;
  bool _isSubmitting = false;
  String? _checkedUserId;
  ProWaitlistEntry? _waitlistEntry;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final profileState = ref.read(profileControllerProvider).asData?.value;
    _maybeTrackPaywallViewed(profileState);
    final profile = profileState?.profile;
    if (profile != null && !profile.isGuest && !profile.tier.isPro) {
      unawaited(_checkExistingEntry(profile.id.value));
    }
  }

  void _maybeTrackPaywallViewed(ProfileState? profileState) {
    if (_hasTrackedView || profileState == null) return;
    _hasTrackedView = true;
    if (!profileState.profile.tier.isPro) {
      unawaited(ref.read(proWaitlistServiceProvider).trackPaywallViewed(source: widget.source));
    }
  }

  Future<void> _checkExistingEntry(String userId) async {
    _checkedUserId = userId;
    if (mounted) setState(() => _isCheckingStatus = true);
    try {
      final entry = await ref.read(proWaitlistServiceProvider).fetchEntry(userId: userId);
      if (!mounted || _checkedUserId != userId) return;
      setState(() {
        if (!_isSubmitting) _waitlistEntry = entry;
        _isCheckingStatus = false;
      });
    } on Object {
      if (!mounted || _checkedUserId != userId) return;
      setState(() {
        if (!_isSubmitting) _waitlistEntry = null;
        _isCheckingStatus = false;
      });
    }
  }

  Future<void> _handleJoinWaitlist() async {
    if (_isSubmitting) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final localeCode = Localizations.maybeLocaleOf(context)?.languageCode ?? 'it';
    final connectivity = ref.read(networkConnectivityServiceProvider);

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    if (!await connectivity.isConnected()) {
      _failWaitlist(l10n.proPaywallOfflineError);
      return;
    }

    var activeProfile =
        ref.read(profileControllerProvider).asData?.value.profile ??
        await ref.read(userProfileRepositoryProvider).getProfile();

    if (activeProfile == null || activeProfile.isGuest) {
      if (!mounted) return;
      final linked = await AuthAccountFlowHelper.linkGoogleWithUserConfirmation(context, ref);
      if (!linked || !mounted) {
        if (mounted) setState(() => _isSubmitting = false);
        return;
      }
      activeProfile = await ref.read(userProfileRepositoryProvider).getProfile();
    }

    if (activeProfile == null || activeProfile.isGuest || activeProfile.tier.isPro) {
      if (mounted) setState(() => _isSubmitting = false);
      return;
    }

    final email = activeProfile.email?.trim() ?? '';
    if (email.isEmpty) {
      _failWaitlist(l10n.proPaywallJoinError);
      return;
    }
    if (!await connectivity.isConnected()) {
      _failWaitlist(l10n.proPaywallOfflineError);
      return;
    }

    try {
      final entry = await ref
          .read(proWaitlistServiceProvider)
          .joinWaitlist(
            userId: activeProfile.id.value,
            email: email,
            displayName: activeProfile.displayName,
            source: widget.source,
            localeCode: localeCode,
            appVersion: AppInfo.version,
          );
      if (!mounted) return;
      setState(() {
        _checkedUserId = activeProfile!.id.value;
        _waitlistEntry = entry;
        _isSubmitting = false;
        _errorMessage = null;
      });
      if (messenger != null && messenger.mounted) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.proPaywallWaitlistJoinedSnackbar),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } on Object catch (error) {
      _failWaitlist(
        CloudSyncErrorClassifier.isTransientNetworkError(error)
            ? l10n.proPaywallOfflineError
            : l10n.proPaywallJoinError,
      );
    }
  }

  void _failWaitlist(String message) {
    if (!mounted) return;
    setState(() {
      _errorMessage = message;
      _isSubmitting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<ProfileState>>(profileControllerProvider, (_, next) {
      _maybeTrackPaywallViewed(next.asData?.value);
      final profile = next.asData?.value.profile;
      if (profile == null) return;
      if (!profile.isGuest &&
          !profile.tier.isPro &&
          _checkedUserId != profile.id.value &&
          !_isCheckingStatus &&
          !_isSubmitting) {
        unawaited(_checkExistingEntry(profile.id.value));
      } else if (profile.isGuest && (_checkedUserId != null || _waitlistEntry != null)) {
        setState(() {
          _checkedUserId = null;
          _waitlistEntry = null;
        });
      }
    });

    final profileAsync = ref.watch(profileControllerProvider);
    if (profileAsync.isLoading && !profileAsync.hasValue) {
      return const SafeArea(
        top: false,
        child: Padding(
          padding: AppSpacing.insetsXl,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final profile = profileAsync.asData?.value.profile;
    final isGuest = profile?.isGuest ?? true;
    final isPro = profile?.tier.isPro ?? false;
    final isJoined =
        !isGuest && !isPro && _waitlistEntry != null && _waitlistEntry!.userId == profile?.id.value;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: AppSpacing.insetsLg.copyWith(top: AppSpacing.md, bottom: AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProPaywallHeader(isPro: isPro, onClose: () => Navigator.of(context).pop()),
            AppSpacing.gapVLg,
            ProPaywallStatusSection(
              isPro: isPro,
              isJoined: isJoined,
              joinedEmail: _waitlistEntry?.email,
              errorMessage: _errorMessage,
            ),
            ProPaywallFeatureList(isPro: isPro),
            AppSpacing.gapVLg,
            ProPaywallFooterActions(
              isPro: isPro,
              isJoined: isJoined,
              isGuest: isGuest,
              isSubmitting: _isSubmitting,
              isCheckingStatus: _isCheckingStatus,
              userEmail: profile?.email,
              onJoin: () => unawaited(_handleJoinWaitlist()),
              onClose: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
