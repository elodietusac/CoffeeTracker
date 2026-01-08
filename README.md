# Coffee Tracker

A personal iOS app for logging and tracking your coffee experiences. Built with SwiftUI and SwiftData, following MVVM architecture and Apple Human Interface Guidelines.

## Features

### Core Functionality
- **Coffee Journal**: Log every coffee experience with detailed information
- **Cafe Management**: Track your favorite coffee shops with location data
- **Drink Library**: Maintain a personal database of coffee drinks
- **Categories**: Organize entries with custom, color-coded categories
- **Insights**: Monthly statistics and trends for your coffee habits

### Entry Details
Each coffee entry can include:
- Date and time
- Cafe (with quick add)
- Drink type (with quick add)
- Category (with quick add)
- Temperature (Hot/Iced)
- Size (Small/Medium/Large)
- Milk type
- Syrup or flavor additions
- 1-5 star rating
- Price
- Notes (journal-style)
- Tags
- Favorite marking

### Smart Features
- **Search & Filter**: Find entries by cafe, drink, category, tags, notes, date range, rating, or favorites
- **Statistics**: View total visits, average ratings, and most common drinks/categories for cafes and drinks
- **Monthly Insights**: Track total coffees, spending, average ratings, and top items
- **Reorderable Categories**: Drag to reorder categories in your preferred order
- **Data Snapshots**: Entry history preserved even if cafes/drinks/categories are renamed

## Technical Details

### Architecture
- **MVVM Pattern**: Strict separation of concerns
  - Views: SwiftUI declarative UI
  - ViewModels: @Observable presentation logic
  - Models: SwiftData entities
  - Repositories: Data access layer with protocols for testability

### Technology Stack
- **iOS 17.0+** minimum deployment target
- **SwiftUI** for UI
- **SwiftData** for local persistence
- **Swift Concurrency** (async/await) for async operations
- **MapKit** for cafe location display
- **SF Symbols** for category icons

### Project Structure
```
CoffeeTracker/
├── Models/
│   ├── CoffeeEntry.swift
│   ├── Cafe.swift
│   ├── Drink.swift
│   └── EntryCategory.swift
├── Repositories/
│   ├── CoffeeEntryRepository.swift
│   ├── CafeRepository.swift
│   ├── DrinkRepository.swift
│   └── CategoryRepository.swift
├── ViewModels/
│   ├── EntriesListViewModel.swift
│   ├── EntryFormViewModel.swift
│   ├── CafesListViewModel.swift
│   ├── CafeFormViewModel.swift
│   ├── DrinksListViewModel.swift
│   ├── DrinkFormViewModel.swift
│   ├── CategoriesListViewModel.swift
│   └── CategoryFormViewModel.swift
├── Views/
│   ├── Log/
│   │   ├── EntriesListView.swift
│   │   ├── EntryDetailView.swift
│   │   ├── EntryFormView.swift
│   │   └── FiltersView.swift
│   ├── Places/
│   │   ├── CafesListView.swift
│   │   ├── CafeDetailView.swift
│   │   └── CafeFormView.swift
│   ├── Drinks/
│   │   ├── DrinksListView.swift
│   │   ├── DrinkDetailView.swift
│   │   └── DrinkFormView.swift
│   ├── Categories/
│   │   ├── CategoriesListView.swift
│   │   ├── CategoryDetailView.swift
│   │   └── CategoryFormView.swift
│   ├── Components/
│   │   ├── CategoryPill.swift
│   │   ├── StarRating.swift
│   │   ├── InsightsHeader.swift
│   │   └── TagsEditor.swift
│   └── MainTabView.swift
├── Utilities/
│   ├── ColorExtensions.swift
│   └── SeedDataService.swift
└── CoffeeTrackerApp.swift
```

## Setup Instructions

### Prerequisites
- macOS with Xcode 15.0 or later
- iOS 17.0+ device or simulator

### Installation Steps

1. **Clone or download the project**
   ```bash
   cd /Users/elodietusac/Documents/projects/CoffeeTracker
   ```

2. **Open in Xcode**
   ```bash
   open CoffeeTracker/CoffeeTracker.xcodeproj
   ```

3. **Build and Run**
   - Select your target device (iPhone simulator or physical device)
   - Press `Cmd + R` or click the Play button
   - The app will launch with pre-seeded sample data

### First Launch
On first launch, the app automatically seeds:
- 4 sample cafes (Blue Bottle, Sightglass, Ritual, Philz)
- 8 sample drinks (Latte, Cappuccino, Americano, Espresso, Cold Brew, Pour Over, Cortado, Flat White)
- 6 sample categories (Workday, Weekend Treat, New Cafe, To-go, Study Session, Social)
- 4 sample coffee entries

You can modify or delete these samples and add your own data.

## Usage Guide

### Logging a Coffee
1. Tap the **Log** tab
2. Tap the **+** button
3. Fill in required fields (Cafe, Drink, Category)
4. Optionally add details: temperature, size, milk, syrup, rating, price, notes, tags
5. Tap **Save**

### Adding Quick Entities
While logging a coffee, you can quickly add:
- **New Cafe**: Tap "Add New Cafe" in the entry form
- **New Drink**: Tap "Add New Drink" in the entry form
- **New Category**: Tap "Add New Category" in the entry form

### Searching and Filtering
1. Use the search bar to find entries by text
2. Tap the filter icon for advanced filters:
   - Date range
   - Specific cafe, drink, or category
   - Minimum rating
   - Favorites only
   - Tags
3. Use the sort menu to order by newest, highest rated, or price

### Managing Categories
1. Go to the **Categories** tab
2. Tap **Edit** to reorder categories by dragging
3. Tap a category to view statistics
4. Edit to change name, color, or icon (SF Symbol)

### Viewing Statistics
- **Monthly Insights**: Shown at the top of the Log tab
- **Cafe Stats**: Open any cafe to see visit count, average rating, most common drink/category
- **Drink Stats**: Open any drink to see order count, average rating, most common cafe/category
- **Category Stats**: Open any category to see entry count, average rating, last used date

## Accessibility Features

The app includes comprehensive accessibility support:
- **VoiceOver** labels for all interactive elements
- **Dynamic Type** support for text scaling
- **Dark Mode** full support
- **Sufficient contrast** for all text and UI elements
- **Semantic labels** for screen readers
- **Keyboard navigation** support

## Data Management

### Local Storage
- All data is stored locally using SwiftData
- Data persists between app launches
- No cloud sync (offline-first, privacy-focused)

### Data Snapshots
The app preserves entry history through snapshots:
- When you log a coffee, it saves the current names of the cafe, drink, and category
- If you later rename a cafe, drink, or category, old entries still show the original name
- This ensures your coffee journal remains accurate over time

## Testing

The project includes unit tests for:
- Repository layer (CRUD operations)
- ViewModel layer (business logic, filtering, sorting)

Run tests:
```bash
Cmd + U
```

## Architecture Decisions

### MVVM Pattern
- **Models**: SwiftData entities with relationships
- **Views**: Pure SwiftUI, no business logic
- **ViewModels**: @Observable classes with async operations
- **Repositories**: Protocol-based for testability and dependency injection

### Dependency Injection
All ViewModels and Views receive dependencies through initializers, enabling:
- Easy testing with mock repositories
- Clear dependency graphs
- No singletons or global state

### SwiftData vs Core Data
SwiftData was chosen for:
- Modern Swift-first API
- Better type safety
- Simpler relationship management
- Native async/await support

## Future Enhancements

Potential features for future versions:
- iCloud sync across devices
- Export data to CSV/JSON
- Photo attachments for entries
- Brew method tracking (espresso machine, pour-over setup, etc.)
- Coffee bean/roaster tracking
- Caffeine intake tracking
- Custom themes
- Widgets for quick logging
- Apple Watch companion app
- Location-based cafe suggestions
- Social sharing features

## License

This is a personal project. Feel free to use and modify for your own purposes.

## Support

For issues or questions about the code, please refer to the inline documentation and comments throughout the project.
