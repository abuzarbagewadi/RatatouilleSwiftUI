# Ratatouille SwiftUI

Ratatouille SwiftUI is a native iOS rebuild of the original Flutter food recommendation prototype that my team and me had built for a hackathon. The app helps users turn pantry ingredients into Indian recipe ideas, with recommendations running locally from a bundled dataset.

The goal of this version is to show a cleaner iOS product direction: SwiftUI, native navigation, on-device data, and a path toward Vision/Core ML ingredient recognition.

## Screenshots

<p align="center">
  <img src="Docs/Screenshots/01-home.png" width="260" alt="Ratatouille home screen">
  <img src="Docs/Screenshots/02-pantry.png" width="260" alt="Pantry ingredient entry screen">
  <img src="Docs/Screenshots/03-results.png" width="260" alt="Recipe match results screen">
</p>

## Features

- Add pantry ingredients manually.
- Match ingredients against a local Indian recipes CSV.
- Rank recipes by matched ingredients, missing ingredients, and cooking time.
- View matched and missing ingredients for each recipe.
- Import an ingredient photo as the starting point for future on-device recognition.
- Works without Firebase, paid APIs, or a hosted backend.

## Tech Stack

- SwiftUI
- Swift
- PhotosUI
- Local CSV data
- Xcode / iOS Simulator

## Why This Exists

The original Ratatouille app was a Flutter hackathon-style prototype. This native version keeps the same product idea but rebuilds it in a way that better fits the Apple ecosystem:

- SwiftUI for a native interface.
- Local data for a free, reliable demo.
- A cleaner architecture for future Core ML and Vision work.
- A stronger portfolio story from prototype to native iOS product.

## Project Structure

```text
RatatouilleSwiftUI/
  RatatouilleSwiftUI.xcodeproj
  RatatouilleSwiftUI/
    Models/
      PantryStore.swift
      Recipe.swift
    Services/
      CSVParser.swift
      RecipeRecommender.swift
    Views/
      HomeView.swift
      PantryView.swift
      ResultsView.swift
      RecipeDetailView.swift
      IngredientScannerView.swift
    Resources/
      indian_food.csv
    Assets.xcassets/
  Docs/
    Screenshots/
```

## How To Run

1. Install Xcode.
2. Open `RatatouilleSwiftUI.xcodeproj`.
3. Select an iPhone simulator.
4. Press Run.

From Terminal:

```bash
xcodebuild \
  -project RatatouilleSwiftUI.xcodeproj \
  -scheme RatatouilleSwiftUI \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  build
```

## Dataset

The app uses `RatatouilleSwiftUI/Resources/indian_food.csv`, a local Indian food dataset with dish names, ingredients, diet type, preparation time, cooking time, flavor profile, course, state, and region.

## Screenshot Modes

The app includes hidden launch arguments for capturing clean portfolio screenshots:

```text
--screenshot-pantry
--screenshot-results
```

These preload sample pantry ingredients and open directly to the target screen. They are not visible to normal users.

## Roadmap

- Add recipe filters for diet, region, course, and cooking time.
- Add local pantry history.
- Add ingredient aliases such as `maida` -> `flour`.
- Add substitutions for missing ingredients.
- Train or integrate a small Core ML ingredient classifier.
- Use Vision/Core ML to identify ingredients from photos on-device.
- Add unit tests for CSV parsing and recommendation ranking.

## Current Status

This is a working native iOS v2 prototype focused on the core recommendation flow. It is ready to run locally and use as a portfolio project.
