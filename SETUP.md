# Coffee Tracker - Quick Setup Guide

## Important Note About Xcode Project

This project was generated with source files but requires Xcode to create a proper project file. Follow these steps to get started:

## Option 1: Create New Xcode Project (Recommended)

1. **Open Xcode**
2. **Create a new project:**
   - Choose "iOS" → "App"
   - Product Name: `CoffeeTracker`
   - Interface: `SwiftUI`
   - Storage: `SwiftData`
   - Language: `Swift`
   - Minimum Deployment: `iOS 17.0`

3. **Replace the generated files:**
   - Delete the auto-generated `ContentView.swift` and `Item.swift`
   - Copy all files from `CoffeeTracker/CoffeeTracker/` into your new Xcode project:
     ```
     Models/
     Repositories/
     ViewModels/
     Views/
     Utilities/
     CoffeeTrackerApp.swift
     ```

4. **Add files to Xcode:**
   - Right-click on the project in Xcode Navigator
   - Choose "Add Files to CoffeeTracker..."
   - Select all the folders you copied
   - Make sure "Copy items if needed" is checked
   - Make sure "Create groups" is selected
   - Click "Add"

5. **Configure Info.plist (if needed):**
   - The app should work with default settings
   - No special permissions required

6. **Build and Run:**
   - Select a simulator or device
   - Press `Cmd + R`
   - The app will launch with sample data!

## Option 2: Use Existing Project Structure

If you prefer to use the existing structure:

1. **Navigate to the project:**
   ```bash
   cd /Users/elodietusac/Documents/projects/CoffeeTracker/CoffeeTracker
   ```

2. **Open the project file:**
   ```bash
   open CoffeeTracker.xcodeproj
   ```

3. **Fix any build issues:**
   - Xcode may need to index the project
   - Set your development team in Signing & Capabilities
   - Build the project (`Cmd + B`)

4. **Run the app:**
   - Select a simulator
   - Press `Cmd + R`

## Project Structure

Once set up, your project should have this structure:

```
CoffeeTracker/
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
│   ├── CafeFormViewModel.swift
│   ├── CafesListViewModel.swift
│   ├── CategoriesListViewModel.swift
│   ├── CategoryFormViewModel.swift
│   ├── DrinkFormViewModel.swift
│   ├── DrinksListViewModel.swift
│   ├── EntriesListViewModel.swift
│   └── EntryFormViewModel.swift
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
└── CoffeeTrackerApp.swift
```

## Troubleshooting

### "Cannot find type 'ModelContainer' in scope"
- Make sure you've imported SwiftData in files that use it
- Verify your deployment target is iOS 17.0 or later

### "No such module 'SwiftData'"
- Clean build folder: `Cmd + Shift + K`
- Rebuild: `Cmd + B`

### App crashes on launch
- Check the console for error messages
- Verify all files are properly added to the target
- Make sure the app has proper entitlements

### Sample data not appearing
- The seed data runs on first launch
- Delete the app from simulator and reinstall
- Check `SeedDataService.swift` is included in the build

## First Run

On first launch, you'll see:
- 4 sample cafes
- 8 sample drinks
- 6 sample categories
- 4 sample coffee entries

You can delete or modify these as needed!

## Running Tests

1. Open the project in Xcode
2. Press `Cmd + U` to run all tests
3. Tests are located in `CoffeeTrackerTests/`

## Features to Try

1. **Log your first coffee:**
   - Tap "Log" tab → "+" button
   - Select cafe, drink, category
   - Add rating, notes, tags
   - Save!

2. **Create a custom category:**
   - Tap "Categories" tab → "+"
   - Choose a name, color, and icon
   - Save and use it in entries

3. **View insights:**
   - Go to "Log" tab
   - See monthly stats at the top
   - Explore filters and search

4. **Check cafe statistics:**
   - Tap "Places" tab
   - Open any cafe
   - See visit count and most common drinks

## Support

If you encounter any issues:
1. Check the README.md for detailed documentation
2. Review the inline code comments
3. Verify all dependencies are properly configured

Enjoy tracking your coffee journey! ☕️
