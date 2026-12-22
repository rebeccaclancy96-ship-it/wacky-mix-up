---
name: ios-widgets
description: Build iOS WidgetKit home-screen/lock-screen widgets that share data with the main app via App Groups. Use when the user asks to add a widget, widget extension, or any feature where the main app needs to share state with a widget target.
---

# iOS Widgets

Adding a WidgetKit extension to the Vibecode iOS app. The project uses `PBXFileSystemSynchronizedRootGroup`, and the main app builds from the physical `ios/Info.plist` (`GENERATE_INFOPLIST_FILE = NO`). **Widget extensions need their own physical Info.plist** and explicit pbxproj wiring.

## App Group identifier — fixed format

The app group MUST be exactly `group.<main-app-bundle-id>` — the literal string `group.` followed by the app target's `PRODUCT_BUNDLE_IDENTIFIER` verbatim.

Example: app bundle ID `com.vibecodeapp.app-k7m2q9xbd4rt` → group `group.com.vibecodeapp.app-k7m2q9xbd4rt`.

Do NOT invent a short name like `group.myapp.shared`. On real devices the signing pipeline derives the app group from the main bundle ID; any other value is stripped from entitlements, so sharing works on simulator but silently fails on device.

The identical `group.<main-app-bundle-id>` string must appear in three places:

1. App target's `.entitlements` under `com.apple.security.application-groups`
2. Widget extension target's `.entitlements` under `com.apple.security.application-groups`
3. Every Swift call: `UserDefaults(suiteName: "group.<main-app-bundle-id>")`

`UserDefaults.standard` is NOT shared between targets — always use the suite.

## Widget extension bundle ID

Widget target's `PRODUCT_BUNDLE_IDENTIFIER` must be `<app-bundle-id>.<widget-name>` (e.g. `com.vibecodeapp.app-k7m2q9xbd4rt.MyWidget`). Set in both Debug and Release build settings.

## Widget Info.plist — use the template verbatim

WidgetKit extensions need a physical Info.plist. Past AI attempts regenerating this plist have produced broken variants. Copy [assets/WidgetInfo.plist](assets/WidgetInfo.plist) and do not add extra keys.

Non-obvious points embedded in the template:

- `CFBundlePackageType` is `XPC!` — literal, including the `!`.
- `CFBundleIdentifier` MUST be `$(PRODUCT_BUNDLE_IDENTIFIER)`. Hardcoding or omitting it causes iOS to reject the app with _"Embedded binary's bundle identifier is not prefixed with the parent app's bundle identifier."_
- Use `$(PRODUCT_NAME)`, `$(EXECUTABLE_NAME)`, `$(MARKETING_VERSION)`, `$(CURRENT_PROJECT_VERSION)` verbatim — do NOT substitute concrete values.
- Do NOT add `NSExtensionPrincipalClass` or `NSExtensionMainStoryboard`. WidgetKit uses SwiftUI `@main` on the widget bundle.

## project.pbxproj wiring

For the widget target, in both Debug and Release `XCBuildConfiguration` blocks:

- `CODE_SIGN_ENTITLEMENTS = <path-to-widget.entitlements>;` — without this the entitlements file is ignored and App Group access silently fails.
- `PRODUCT_BUNDLE_IDENTIFIER = <app-bundle-id>.<widget-name>;`
- `INFOPLIST_FILE = <path-to-widget/Info.plist>;`
- `GENERATE_INFOPLIST_FILE = NO;` for the widget target (the main app is already NO; leave it).

Do the same for the app target (Debug and Release): add `CODE_SIGN_ENTITLEMENTS = <path-to-app.entitlements>;`.

### Exclude widget Info.plist from the synchronized root group

If the widget folder is a `PBXFileSystemSynchronizedRootGroup` (Xcode 16+ default), it auto-includes every file in the folder — including `Info.plist`. Combined with `INFOPLIST_FILE` this causes: _"Multiple commands produce ...Info.plist"_.

Fix: add a `PBXFileSystemSynchronizedBuildFileExceptionSet` as a **separate top-level object** referenced by id from the widget's synchronized group. Do NOT remove `INFOPLIST_FILE` (breaks code signing) and do NOT inline the exception object inside `exceptions = (...)` (crashes Xcode on open).

```
<WIDGET_GROUP_ID> = {
    isa = PBXFileSystemSynchronizedRootGroup;
    exceptions = ( <EXCEPTION_ID> , );
    path = <widget-folder>;
    sourceTree = "<group>";
};

/* Begin PBXFileSystemSynchronizedBuildFileExceptionSet section */
    <EXCEPTION_ID> = {
        isa = PBXFileSystemSynchronizedBuildFileExceptionSet;
        membershipExceptions = ( Info.plist, );
        target = <WIDGET_TARGET_ID>;
    };
/* End PBXFileSystemSynchronizedBuildFileExceptionSet section */
```

## Embed Foundation Extensions — required

The app target MUST have a `PBXCopyFilesBuildPhase` named **"Embed Foundation Extensions"** with `dstSubfolderSpec = 13` that copies the widget's `.appex` into the app bundle's PlugIns folder.

A `PBXTargetDependency` alone is NOT enough. Without the embed phase the widget builds but never ships inside the installed app, so it never appears in the iOS widget gallery.

The phase should:

- Be in the app target's `buildPhases` array.
- Reference the widget's `.appex` product via a `PBXBuildFile` with `settings = {ATTRIBUTES = (RemoveHeadersOnCopy, ); }`.
- Have `dstPath = ""`, `dstSubfolderSpec = 13`, `name = "Embed Foundation Extensions"`.

## Data sharing pattern

```swift
let defaults = UserDefaults(suiteName: "group.<main-app-bundle-id>")
defaults?.set(value, forKey: "key")
// In the widget:
WidgetCenter.shared.reloadAllTimelines() // call after the app writes
```

SwiftData can be shared via an App Group container — pass `ModelConfiguration(groupContainer: .identifier("group.<main-app-bundle-id>"))` in BOTH the app and widget `ModelContainer` setup.

**Never lose the user's existing data.** Pointing an existing app's store at the App Group container opens a new, empty store; everything saved before the update disappears for every user. Before the app first opens the shared store, move the old data over, once:
- SwiftData / Core Data: if the group store file does not exist yet and the old store (`default.store` in Application Support, plus its `-wal` and `-shm` files) does, copy all three into a temporary folder inside the group container, and only once all three copies succeeded rename them into place under the same names; then open the shared container. A failed or half-finished copy leaves no `default.store` behind, so the next launch migrates again. Delete the old files only after the rename.
- `UserDefaults.standard` or files in Documents: copy each key or file into the group suite or container on first launch, then set a one-time `didMigrateToAppGroup` flag.
Verify in the simulator: create data in the old build, install the new build over it, and confirm that data is still there and shows in the widget.

## Checklist before declaring done

1. App `.entitlements` and widget `.entitlements` both list the identical `group.<main-app-bundle-id>`.
2. Both targets have `CODE_SIGN_ENTITLEMENTS` set in Debug AND Release.
3. Widget `Info.plist` matches [assets/WidgetInfo.plist](assets/WidgetInfo.plist) exactly.
4. Widget `PRODUCT_BUNDLE_IDENTIFIER` = `<app-bundle-id>.<widget-name>`.
5. App target has an "Embed Foundation Extensions" copy phase (`dstSubfolderSpec = 13`) referencing the widget `.appex`.
6. All Swift reads/writes use `UserDefaults(suiteName:)` with the full group identifier.
7. Widget folder's `PBXFileSystemSynchronizedRootGroup` has a `PBXFileSystemSynchronizedBuildFileExceptionSet` excluding `Info.plist` (prevents _"Multiple commands produce ...Info.plist"_ build error).
8. If the app already stored data before this change, it is migrated into the App Group (see above) and still visible after the update in the simulator.
