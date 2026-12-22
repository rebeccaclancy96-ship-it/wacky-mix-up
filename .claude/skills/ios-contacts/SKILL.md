---
name: ios-contacts
description: Build iOS features using Contacts / ContactsUI. Use when the user asks for contact browsing, a contact picker, or anything reading CNContact.
---

# iOS Contacts — avoiding "Unauthorized Keys" error

Two rules to prevent the `"Unauthorized Keys"` runtime crash:

1. **Never fetch `CNContactNoteKey`.** It requires the `com.apple.developer.contacts.notes` entitlement, which this app may not have. Including it in `keysToFetch` aborts the whole `enumerateContacts` call.

2. **Guard every `CNContact` property read with `isKeyAvailable(...)`.** Reading a key that wasn't fetched crashes — this happens with contacts from `CNContactPickerViewController` (only picker's default keys) and mock `CNMutableContact` objects (only fields you set). After the picker returns, re-fetch by identifier via `store.unifiedContact(withIdentifier:keysToFetch:)` so the detail view has full keys.
