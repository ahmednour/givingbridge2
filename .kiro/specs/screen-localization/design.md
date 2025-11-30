# Design Document

## Overview

This design document outlines the approach for localizing hardcoded English strings in four Flutter screen files within the Giving Bridge application. The solution involves identifying all hardcoded strings, creating appropriate translation keys in the existing localization infrastructure, and replacing hardcoded text with AppLocalizations calls. This ensures complete internationalization support for English and Arabic languages.

## Architecture

The localization system follows Flutter's standard l10n architecture:

```
frontend/lib/l10n/
├── app_en.arb          # English translations
├── app_ar.arb          # Arabic translations
└── app_localizations.dart  # Generated localization class

frontend/lib/screens/
├── donor_impact_screen.dart
├── donor_browse_requests_screen.dart
├── donations_with_filters_screen.dart
└── login_screen.dart
```

### Localization Flow

1. Translation keys are defined in .arb files
2. Flutter's l10n tool generates AppLocalizations class
3. Screens access translations via `AppLocalizations.of(context)!.keyName`
4. Language switching updates all localized text automatically

## Components and Interfaces

### Translation Keys Structure

New translation keys will follow the existing naming conventions:

- **Descriptive names**: `totalImpact`, `filterResults`, `demoDonor`
- **Sentence case for values**: "Total Impact", "Filter Results"
- **Consistent patterns**: Similar concepts use similar naming (e.g., `demo*` for demo buttons)

### Screen Modifications

Each screen file will be modified to:
1. Import AppLocalizations if not already imported
2. Replace hardcoded strings with `AppLocalizations.of(context)!.keyName`
3. Maintain existing UI structure and styling
4. Preserve dynamic content (numbers, user data)

## Data Models

### Translation Entry Format

```json
{
  "keyName": "English Translation",
  "@keyName": {
    "description": "Context about where/how this is used"
  }
}
```

### Identified Hardcoded Strings

#### donor_impact_screen.dart
- "Total Impact"
- "Donations" (stat label)
- "People Helped"
- "Donation Categories"

#### donor_browse_requests_screen.dart
- "Donation #" (prefix for donation ID)

#### donations_with_filters_screen.dart
- "Filter Results"
- "No filters applied"
- "Active Filters"
- "Current Filter Configuration"
- "Search Query"
- "Categories"
- "Statuses"
- "Locations"
- "Date Range"
- "Amount Range"
- "Verified Only"
- "Urgent Only"
- "Distance"
- "Sort By"
- "Page Size"

#### login_screen.dart
- "10,000+" (stat value)
- "5,000+" (stat value)
- "50+" (stat value)
- "Donations" (stat label - branding section)
- "Users" (stat label)
- "Cities" (stat label)
- "Demo Donor"
- "Demo Admin"
- "Demo Receiver"
- "Password must be at least 8 characters"
- "Password must contain uppercase"
- "Sign In to your {appTitle} account" (composite message)

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Complete Localization Coverage

*For any* screen file in the target set (donor_impact_screen.dart, donor_browse_requests_screen.dart, donations_with_filters_screen.dart, login_screen.dart), all user-visible text strings should be retrieved from AppLocalizations rather than hardcoded in the source code.

**Validates: Requirements 1.1, 2.1, 3.1, 3.2, 4.1, 4.2, 4.3, 4.4, 6.1, 6.2, 6.3, 6.4**

### Property 2: Bilingual Translation Completeness

*For any* translation key added to app_en.arb, a corresponding translation key with the same name should exist in app_ar.arb with appropriate Arabic translation.

**Validates: Requirements 5.1**

### Property 3: Language Switching Consistency

*For any* screen displaying localized text, when the user switches language from English to Arabic (or vice versa), all text labels should update to reflect the selected language without requiring screen reload.

**Validates: Requirements 1.2**

### Property 4: Translation Key Naming Consistency

*For any* new translation key added, the key name should follow camelCase convention and the value should use appropriate capitalization (sentence case or title case) consistent with existing translation keys.

**Validates: Requirements 5.2**

### Property 5: JSON Structure Preservation

*For any* modification to .arb files, the resulting JSON should remain valid and maintain the existing structure with proper key-value pairs and optional metadata blocks.

**Validates: Requirements 5.3**

## Error Handling

### Missing Translation Keys

- **Scenario**: AppLocalizations called with non-existent key
- **Handling**: Flutter will throw compile-time error if key doesn't exist in generated class
- **Prevention**: Add all keys to .arb files before modifying screen files

### Null Context Issues

- **Scenario**: AppLocalizations.of(context) returns null
- **Handling**: Use null assertion operator (!) as context is guaranteed in widget build methods
- **Prevention**: Ensure AppLocalizations is properly configured in MaterialApp

### Language Switching Delays

- **Scenario**: UI doesn't update immediately after language change
- **Handling**: Flutter's localization system automatically rebuilds widgets
- **Prevention**: Ensure proper use of LocaleProvider and context

## Testing Strategy

### Unit Testing

1. **Translation Key Existence Tests**
   - Verify all new keys exist in both app_en.arb and app_ar.arb
   - Verify no duplicate keys
   - Verify JSON validity

2. **Screen Rendering Tests**
   - Verify screens render without errors in English
   - Verify screens render without errors in Arabic
   - Verify no hardcoded strings remain (via code inspection)

### Manual Testing

1. **Visual Verification**
   - Load each screen in English and verify all text displays correctly
   - Switch to Arabic and verify all text displays correctly
   - Verify RTL layout works properly for Arabic

2. **Completeness Check**
   - Search source files for remaining hardcoded English strings
   - Verify stat values (numbers) remain dynamic
   - Verify technical identifiers (emails, IDs) are not translated

### Testing Tools

- Flutter's built-in localization testing
- Manual code review using grep/search for string literals
- Visual inspection in both languages

## Implementation Notes

### Composite Messages

For messages that combine multiple translation keys (e.g., "Sign In to your Giving Bridge account"), use string interpolation:

```dart
'${l10n.signIn} to your ${l10n.appTitle} account'
```

### Stat Values vs Labels

- **Values** (10,000+, 5,000+, 50+): Keep as hardcoded strings (they're branding, not user data)
- **Labels** (Donations, Users, Cities): Localize these

### Existing Keys Reuse

Before adding new keys, check if suitable keys already exist:
- `donations` - already exists
- `users` - already exists  
- `all`, `pending`, `approved`, etc. - already exist

### Code Style

Maintain consistency with existing codebase:
- Use `final l10n = AppLocalizations.of(context)!;` for cleaner code
- Keep existing formatting and indentation
- Preserve all comments and documentation
