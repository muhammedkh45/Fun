# Fitness Tracker - Flutter Version

A native Flutter fitness tracking app for logging workouts, tracking progress, and viewing statistics.

## Features

- 💪 **Start & Track Workouts** - Real-time workout timer and exercise logging
- 📊 **Statistics** - Track total workouts, volume lifted, and workout streaks
- 📝 **Workout History** - View all past workouts with detailed breakdowns
- 🏆 **Profile Stats** - Lifetime statistics and favorite exercises
- 🎨 **Dark Theme** - Burgundy accent with dark mode design
- 💾 **Offline-First** - All data stored locally with Hive database

## Tech Stack

- **Framework:** Flutter 3.x
- **State Management:** Riverpod 2.5
- **Local Database:** Hive 2.2
- **Navigation:** go_router 14.0
- **Data Models:** Freezed (immutable models)
- **Date Formatting:** intl

## Project Structure

```
lib/
├── core/
│   ├── constants/      # Exercise database
│   ├── router/         # go_router configuration
│   └── theme/          # App colors and theme
├── data/
│   ├── models/         # Data models (Freezed)
│   ├── repositories/   # Data access layer
│   └── storage/        # Hive service
├── pages/              # 7 main pages
├── providers/          # Riverpod providers
├── widgets/            # Reusable components
├── app.dart            # Main app widget
└── main.dart           # Entry point
```

## Setup & Installation

### Prerequisites
- Flutter SDK 3.2.0 or higher
- Dart 3.2.0 or higher

### Installation

1. Install dependencies:
```bash
flutter pub get
```

2. Generate code for Freezed models:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

3. Run the app:
```bash
flutter run
```

## Usage

1. **Start Workout** - Tap "Start Workout" from home
2. **Add Exercises** - Tap the + button to browse and select exercises
3. **Log Sets** - Enter weight and reps, then add sets
4. **Mark Complete** - Tap the circle to mark sets as complete
5. **Finish** - Save your workout with optional notes
6. **View History** - See all past workouts in the History tab
7. **Check Stats** - View lifetime statistics in Profile

## Key Features Explained

### Workout Session
- Live timer tracking workout duration
- Add multiple exercises from categorized database
- Real-time progress display

### Exercise Detail
- Weight/reps adjustment with +/- buttons
- Set completion tracking
- Repeat last set feature
- Delete individual sets

### Statistics
- **Streak**: Consecutive days with workouts
- **Total Volume**: Sum of (weight × reps) across all sets
- **Favorite Exercise**: Most frequently performed exercise

## Database Schema

Uses Hive for local storage with JSON serialization:
- **Workouts Box**: Completed workout history
- **Session Box**: Active workout session

## Navigation Flow

```
Home → Workout Session → Select Exercise → Exercise Detail
                      ↓
                Workout Summary → Home
```

## Color Scheme

- **Primary**: Burgundy (#800020)
- **Background**: Dark Gray (#1C1C1C)
- **Surface**: Medium Gray (#2A2A2A)
- **Text**: White (#FFFFFF) / Gray (#B3B3B3)

## Development Notes

### Code Generation
The project uses Freezed for immutable data classes. After modifying models, run:
```bash
flutter pub run build_runner watch
```

### State Management
- `workoutsProvider`: Manages workout history
- `sessionProvider`: Manages active workout session

### Testing
```bash
flutter test
```

## Migration from React

This app is a Flutter port of the original React web app, maintaining feature parity while leveraging native mobile capabilities.

**Key Differences:**
- Hive database instead of localStorage
- Riverpod instead of React hooks
- Native navigation instead of React Router
- Material 3 design system

## License

MIT License

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run code generation and tests
5. Submit a pull request

## Support

For issues or questions, please open an issue on GitHub.

---

Built with ❤️ using Flutter
