# Xcode Setup Guide - Fixing the Build

## Current Issue
You're seeing: `No such module 'XCTest'` in the test files.

This happens because the test files need to be properly added to the **test target** in Xcode.

## Quick Fix Steps

### 1. Open Your Project
```bash
cd /Users/elodietusac/Documents/projects/CoffeeTracker
open CoffeeTracker.xcodeproj
```

### 2. Add Source Files to Main Target

**Add the main app files first:**

1. In Xcode, select your project in the Navigator (top level "CoffeeTracker")
2. Right-click on the "CoffeeTracker" group (blue folder icon)
3. Select **"Add Files to CoffeeTracker..."**
4. Navigate to: `/Users/elodietusac/Documents/projects/CoffeeTracker/CoffeeTracker/`
5. Select these folders:
   - `Models`
   - `Repositories`
   - `ViewModels`
   - `Views`
   - `Utilities`
6. Also select: `CoffeeTrackerApp.swift`
7. In the dialog, ensure:
   - ✅ **"Copy items if needed"** is UNCHECKED (files are already in the right place)
   - ✅ **"Create groups"** is selected
   - ✅ **"Add to targets"** has **"CoffeeTracker"** checked
   - ❌ **"CoffeeTrackerTests"** should be UNCHECKED
8. Click **"Add"**

### 3. Add Test Files to Test Target

**Now add the test files:**

1. In Xcode Project Navigator, find the **"CoffeeTrackerTests"** group
2. Right-click on **"CoffeeTrackerTests"** folder
3. Select **"Add Files to CoffeeTracker..."**
4. Navigate to: `/Users/elodietusac/Documents/projects/CoffeeTracker/CoffeeTrackerTests/`
5. Select these files:
   - `CafeRepositoryTests.swift`
   - `EntriesListViewModelTests.swift`
6. In the dialog, ensure:
   - ✅ **"Copy items if needed"** is UNCHECKED
   - ✅ **"Create groups"** is selected
   - ✅ **"Add to targets"** has **"CoffeeTrackerTests"** checked
   - ❌ **"CoffeeTracker"** should be UNCHECKED
7. Click **"Add"**

### 4. Configure Test Target

The test target needs to import the main app module. Let's verify the settings:

1. Click on the **CoffeeTracker** project (top of navigator)
2. Select the **CoffeeTrackerTests** target
3. Go to **"Build Settings"** tab
4. Search for **"Defines Module"**
5. Ensure the main **CoffeeTracker** target has **"Defines Module"** set to **Yes**

### 5. Clean and Build

1. **Clean Build Folder**: `Cmd + Shift + K`
2. **Build**: `Cmd + B` (should succeed)
3. **Run Tests**: `Cmd + U` (should pass)
4. **Run App**: `Cmd + R` (should launch)

---

## Alternative: Manual File Addition

If the above doesn't work, try adding files one by one:

### For Main App Files:

1. Select each Swift file in Finder
2. Drag into Xcode under the appropriate group
3. In the dialog:
   - Uncheck "Copy items if needed"
   - Select "Create groups"
   - Check "CoffeeTracker" target only

### For Test Files:

1. Select each test file in Finder
2. Drag into the "CoffeeTrackerTests" group in Xcode
3. In the dialog:
   - Uncheck "Copy items if needed"
   - Select "Create groups"
   - Check "CoffeeTrackerTests" target only

---

## Verify Target Membership

For each file, you can verify it's in the correct target:

1. Select a file in Xcode
2. Open the **File Inspector** (right panel, first tab)
3. Look at **"Target Membership"** section
4. Ensure:
   - Main app files: Only **CoffeeTracker** is checked
   - Test files: Only **CoffeeTrackerTests** is checked

---

## Delete Old Template Files

Make sure to remove the auto-generated template files:

1. In Xcode, find these files (if they exist):
   - `ContentView.swift`
   - `Item.swift`
2. Select each file
3. Press **Delete** key
4. Choose **"Move to Trash"**

---

## Project Settings Checklist

### General Settings
1. Click project name at top of navigator
2. Select **CoffeeTracker** target
3. **General** tab:
   - **Minimum Deployments**: iOS 17.0 or later
   - **Bundle Identifier**: Set your own (e.g., `com.yourname.CoffeeTracker`)

### Signing
1. Go to **Signing & Capabilities** tab
2. Check **"Automatically manage signing"**
3. Select your **Team**

### Build Settings
1. **Build Settings** tab
2. Search for **"Swift Language Version"**
   - Should be **Swift 5** or later

---

## Expected Project Structure in Xcode

After adding all files correctly, your Xcode Navigator should show:

```
CoffeeTracker
├── CoffeeTrackerApp.swift          ← Main app entry
├── Models/
│   ├── Cafe.swift
│   ├── CoffeeEntry.swift
│   ├── Drink.swift
│   └── EntryCategory.swift
├── Repositories/
│   ├── CafeRepository.swift
│   ├── CategoryRepository.swift
│   ├── CoffeeEntryRepository.swift
│   └── DrinkRepository.swift
├── ViewModels/
│   └── (8 ViewModel files)
├── Views/
│   ├── Categories/
│   ├── Components/
│   ├── Drinks/
│   ├── Log/
│   ├── Places/
│   └── MainTabView.swift
├── Utilities/
│   ├── ColorExtensions.swift
│   └── SeedDataService.swift
└── Assets.xcassets

CoffeeTrackerTests
├── CoffeeTrackerTests.swift        ← Original test file (can keep)
├── CafeRepositoryTests.swift       ← New test
└── EntriesListViewModelTests.swift ← New test
```

---

## Common Errors and Solutions

### "No such module 'XCTest'"
- **Cause**: Test file not added to test target
- **Fix**: Ensure file's Target Membership includes "CoffeeTrackerTests"

### "No such module 'CoffeeTracker'" in tests
- **Cause**: Main target not configured as module
- **Fix**: In Build Settings, set "Defines Module" to "Yes" for main target

### "Cannot find type 'Cafe' in scope" in tests
- **Cause**: Main app files not compiled or not in correct target
- **Fix**: Ensure all model files are in "CoffeeTracker" target, not test target

### Duplicate symbol errors
- **Cause**: File added to both main and test targets
- **Fix**: Select file, check File Inspector, uncheck wrong target

### Build succeeds but tests fail to build
- **Cause**: Test files in wrong target or missing `@testable import`
- **Fix**: Verify test files are only in test target

---

## Testing After Setup

Once everything builds:

### 1. Build Main Target
```
Cmd + B
```
Should show: **Build Succeeded**

### 2. Run Tests
```
Cmd + U
```
Should show: **Tests Passed** (5 tests should pass)

### 3. Run App
```
Cmd + R
```
Should show:
- App launches on simulator
- 4 tabs visible
- Sample data loaded

---

## If Nothing Works: Start Fresh

As a last resort, you can create a brand new Xcode project:

1. **Create new project**:
   - File → New → Project
   - iOS → App
   - Product Name: `CoffeeTracker`
   - Interface: SwiftUI
   - Storage: SwiftData
   - Language: Swift

2. **Delete template files**:
   - Delete `ContentView.swift`
   - Delete `Item.swift`

3. **Add all source files** using the steps above

4. **Build and run**

---

## Need Help?

If you're still having issues:

1. Check the **Issue Navigator** (Cmd + 5) for specific errors
2. Look at the **Build Log** for detailed error messages
3. Ensure you're using **Xcode 15.0+**
4. Verify your **macOS** version supports the latest Xcode

The project code is correct - it's just a matter of getting the files into Xcode with the proper target membership!
