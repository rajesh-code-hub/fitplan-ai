# FitPlan AI

An iOS workout planner that runs on Apple's on-device model. Describe the workout you want, get a structured plan, then tap once and let the timer run every set and rest for you.

Built with SwiftUI, SwiftData, Foundation Models and Swift Charts. No third-party dependencies, no server and no API key.

| Dashboard | Saved plans | AI plan | Live session | Logs |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/dashboard.png" width="160" alt="Dashboard screen"> | <img src="docs/screenshots/workouts.png" width="160" alt="Saved plans screen"> | <img src="docs/screenshots/plan.png" width="160" alt="AI plan screen"> | <img src="docs/screenshots/session.png" width="160" alt="Live session screen"> | <img src="docs/screenshots/logs.png" width="160" alt="Logs screen"> |

## Features

- **AI Coach:** turns a prompt such as "20 min at home, no equipment, sore legs" into a full plan, on the device.
- **Hands-free session:** get ready, set, rest, next exercise. Pause, resume or end early, and progress is saved.
- **Dashboard:** streak, completion rate, active time and a weekly chart.
- **Logs:** every session, filtered by completed or ended early.

## How it works

### Structured output, no JSON parsing

`Workout` is a `@Generable` type, so the model fills a Swift struct directly. `@Guide` limits the values, for example 4 to 8 exercises and 0 to 120 seconds of rest.

### Tool calling

`RecentWorkoutsTool` gives the model access to the user's saved sessions. The instructions tell it to check recent workouts first and avoid training the same muscles two days in a row.

### A timer based on dates

`WorkoutSessionEngine` turns a plan into a list of timed steps and compares end dates with the current time instead of counting ticks. After the app has been in the background, it moves through every step that finished in the meantime. The clock is injected, so tests don't have to wait.

## Architecture

MVVM with one `@Observable` view model per screen.

```
FitPlanAI/
├── App/            Entry point, dependency container, router
├── Features/       Dashboard, Coach, WorkoutList, Workout, Logs
├── Services/       Generator, AI tool, session engine, repositories
├── Models/         SwiftData models, plan types, statistics
├── DesignSystem/   Theme and shared components
└── Utilities/
FitPlanAITests/     Session engine, parsing, statistics, navigation
```

- **Dependency injection:** `AppDependencies` builds the services once and passes them to the view models.
- **Repositories:** views never touch SwiftData. The repositories publish observable state, so a saved session updates the Dashboard and Logs immediately.

## Requirements

- Xcode 27 or later
- iOS 27.2 or later
- A device that supports Apple Intelligence, with it turned on, to generate plans

## Run it

1. Clone the repository and open `FitPlanAI.xcodeproj`.
2. Choose your team under **Signing & Capabilities**.
3. Run the app.

## Author

Rajesh Gondaliya · [Portfolio](https://rajesh-code-hub.github.io/portfolio/) · [LinkedIn](https://www.linkedin.com/in/rajesh-gondaliya-8a40a1190)
