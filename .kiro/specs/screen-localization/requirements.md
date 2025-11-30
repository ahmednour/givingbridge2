# Requirements Document

## Introduction

This specification addresses the localization of hardcoded English strings found in four screen files within the Giving Bridge Flutter application. The application currently supports both English and Arabic languages through the AppLocalizations system, but several screen files contain hardcoded English text that prevents proper localization. This feature will ensure complete internationalization support across all user-facing screens.

## Glossary

- **AppLocalizations**: The Flutter localization system used in Giving Bridge to provide multi-language support
- **Hardcoded String**: Text directly embedded in source code rather than retrieved from localization files
- **Translation Key**: A unique identifier used to retrieve localized text from .arb files
- **ARB File**: Application Resource Bundle file format used for Flutter localization (app_en.arb, app_ar.arb)
- **Screen File**: A Dart file containing UI components that users interact with
- **l10n**: Abbreviation for "localization" (L + 10 letters + N)

## Requirements

### Requirement 1

**User Story:** As a user, I want all text in the donor impact screen to appear in my selected language, so that I can understand my donation statistics regardless of my language preference.

#### Acceptance Criteria

1. WHEN the donor impact screen displays statistics THEN the system SHALL render "Total Impact", "Donations", "People Helped", and "Donation Categories" labels using localized strings from AppLocalizations
2. WHEN a user switches between English and Arabic THEN the system SHALL update all text labels on the donor impact screen to reflect the selected language
3. WHEN the donor impact screen shows empty state THEN the system SHALL display the "No donations yet" message using the existing localized string

### Requirement 2

**User Story:** As a user, I want all text in the donor browse requests screen to appear in my selected language, so that I can review incoming donation requests in my preferred language.

#### Acceptance Criteria

1. WHEN the donor browse requests screen displays request cards THEN the system SHALL render "Donation #" prefix using a localized string from AppLocalizations
2. WHEN displaying filter options THEN the system SHALL use existing localized filter labels (all, pending, approved, declined, completed)
3. WHEN showing empty states THEN the system SHALL use existing localized empty state messages

### Requirement 3

**User Story:** As a user, I want all text in the donations with filters screen to appear in my selected language, so that I can search and filter donations in my preferred language.

#### Acceptance Criteria

1. WHEN the donations with filters screen displays filter results THEN the system SHALL render "Filter Results", "Active Filters", and "Current Filter Configuration" labels using localized strings from AppLocalizations
2. WHEN showing filter summary information THEN the system SHALL render "Search Query", "Categories", "Statuses", "Locations", "Date Range", "Amount Range", "Verified Only", "Urgent Only", "Distance", "Sort By", and "Page Size" labels using localized strings
3. WHEN displaying the no filters state THEN the system SHALL render "No filters applied" message using a localized string from AppLocalizations

### Requirement 4

**User Story:** As a user, I want all text in the login screen to appear in my selected language, so that I can authenticate in my preferred language.

#### Acceptance Criteria

1. WHEN the login screen displays branding statistics THEN the system SHALL render "10,000+", "5,000+", "50+" labels with localized descriptions ("Donations", "Users", "Cities") from AppLocalizations
2. WHEN showing demo login buttons THEN the system SHALL render "Demo Donor", "Demo Admin", and "Demo Receiver" labels using localized strings from AppLocalizations
3. WHEN displaying password validation messages THEN the system SHALL render "Password must be at least 8 characters" and "Password must contain uppercase" using localized strings from AppLocalizations
4. WHEN showing the sign-in prompt THEN the system SHALL render the concatenated message "Sign In to your Giving Bridge account" using localized components from AppLocalizations

### Requirement 5

**User Story:** As a developer, I want all new translation keys added to both English and Arabic localization files, so that the application maintains complete bilingual support.

#### Acceptance Criteria

1. WHEN new translation keys are added to app_en.arb THEN the system SHALL include corresponding Arabic translations in app_ar.arb
2. WHEN translation keys are defined THEN the system SHALL use descriptive, consistent naming conventions following existing patterns
3. WHEN adding translations THEN the system SHALL preserve the existing JSON structure and formatting of the .arb files

### Requirement 6

**User Story:** As a developer, I want to verify that no hardcoded English strings remain in the target screen files, so that I can ensure complete localization coverage.

#### Acceptance Criteria

1. WHEN reviewing donor_impact_screen.dart THEN the system SHALL contain zero hardcoded English string literals
2. WHEN reviewing donor_browse_requests_screen.dart THEN the system SHALL contain zero hardcoded English string literals (excluding technical identifiers)
3. WHEN reviewing donations_with_filters_screen.dart THEN the system SHALL contain zero hardcoded English string literals
4. WHEN reviewing login_screen.dart THEN the system SHALL contain zero hardcoded English string literals (excluding technical identifiers like 'demo@example.com')
