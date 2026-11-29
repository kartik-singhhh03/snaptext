/**
 * Single source for public website release-state copy.
 * Update when the owner confirms Play rollout of the expanded workspaces.
 */
export const releaseStatus = {
  /** Public production listing confirmed live with install URL. */
  publicPlayListingLive: false,
  /** Closed / internal testing in progress. */
  closedTestingInProgress: true,
  /** Latest closed testing submission is published on Google Play. */
  closedTestingPublished: true,
  /**
   * Product capability messaging for the marketing site.
   * `upcoming` = in the developed app build, not necessarily on the public store yet.
   */
  workspacesAvailability: 'upcoming' as 'live' | 'upcoming',
  heroNote:
    'Android app · Closed testing published on Google Play Alpha · Expanded PDF, Text and Image workspaces available to eligible testers',
  upcomingLabel: 'Available in the current closed-testing release',
  /** Verified Pro entitlement for public marketing — do not invent extras. */
  proBenefitNote:
    'SnapText Pro currently removes the Home-screen advertisement while the subscription is active.',
} as const;
