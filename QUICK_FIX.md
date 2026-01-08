# Quick Fix for Build Errors

## The Problem
Your errors show that files are added to the wrong targets in Xcode. Here's how to fix it:

## Step-by-Step Fix

### 1. Remove Test Files from Main Target

The test files are incorrectly in the main app target. Fix this:

1. **Open Xcode**
2. In the Project Navigator, find these files:
   - `CafeRepositoryTests.swift`
   - `EntriesListViewModelTests.swift`
3. **Select each test file**
4. Open **File Inspector** (right sidebar, first tab)
5. Under **"Target Membership"**:
   - ❌ **UNCHECK** "CoffeeTracker"
   - ✅ **CHECK** "CoffeeTrackerTests"
6. Repeat for both test files

### 2. Remove CoffeeTrackerApp_OLD.swift

1. In Xcode Project Navigator, find `CoffeeTrackerApp_OLD.swift`
2. Right-click → **Delete**
3. Choose **"Move to Trash"**

### 3. Verify Only One CoffeeTrackerApp.swift Exists

There should only be ONE CoffeeTrackerApp.swift file:
- Located in: `CoffeeTracker/CoffeeTracker/CoffeeTrackerApp.swift`

If you see multiple:
1. Keep only the one in `CoffeeTracker/CoffeeTracker/`
2. Delete any others

### 4. Clean and Rebuild

1. **Product** → **Clean Build Folder** (or `Cmd + Shift + K`)
2. **Product** → **Build** (or `Cmd + B`)

## Expected Result

After these fixes:
- ✅ Build should succeed
- ✅ No duplicate CoffeeTrackerApp errors
- ✅ Test files compile correctly
- ✅ App runs on simulator

## Visual Guide: Target Membership

### Main App Files (in CoffeeTracker target only)
```
All files in:
- Models/
- Repositories/
- ViewModels/
- Views/
- Utilities/
- CoffeeTrackerApp.swift

Target Membership:
✅ CoffeeTracker
❌ CoffeeTrackerTests
```

### Test Files (in CoffeeTrackerTests target only)
```
Files:
- CafeRepositoryTests.swift
- EntriesListViewModelTests.swift

Target Membership:
❌ CoffeeTracker
✅ CoffeeTrackerTests
```

## If Still Not Working

### Option A: Remove and Re-add Files

1. Select all test files in Xcode
2. Right-click → **Delete** → Choose **"Remove Reference"** (don't move to trash)
3. Right-click on "CoffeeTrackerTests" group
4. Select **"Add Files to CoffeeTracker..."**
5. Navigate to `/Users/elodietusac/Documents/projects/CoffeeTracker/CoffeeTrackerTests/`
6. Select the test files
7. **IMPORTANT**: In the dialog:
   - ❌ Uncheck "Copy items if needed"
   - ✅ Check only "CoffeeTrackerTests" target
   - ❌ Uncheck "CoffeeTracker" target
8. Click "Add"

### Option B: Check Project Settings

1. Click on project name at top of navigator
2. Select **CoffeeTracker** target
3. Go to **Build Phases** tab
4. Expand **"Compile Sources"**
5. **Remove** these if present:
   - CafeRepositoryTests.swift
   - EntriesListViewModelTests.swift
6. These should ONLY be in the test target's compile sources

## Verification Checklist

After fixing, verify:

- [ ] Only ONE CoffeeTrackerApp.swift in project
- [ ] No CoffeeTrackerApp_OLD.swift in project
- [ ] Test files show "CoffeeTrackerTests" badge in navigator
- [ ] Main app files show "CoffeeTracker" badge in navigator
- [ ] Build succeeds (`Cmd + B`)
- [ ] Tests build (`Cmd + U`)
- [ ] App runs (`Cmd + R`)

## Need More Help?

If you're still stuck, please share:
1. Screenshot of Xcode Project Navigator
2. Screenshot of Build Phases for both targets
3. The exact error messages

The code is correct - this is purely an Xcode project configuration issue!
