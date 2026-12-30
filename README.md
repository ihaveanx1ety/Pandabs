# Pandabs

A workout and calorie tracker I made for iOS. I lift pretty regularly and wanted one app where I could track my food and workouts without switching between apps.

It started off as a Python project and I later built the iOS version in Xcode with AI assistance. I'm still working on it.

## Screenshots

<p align="center">
  <img src="screenshots/today.png" width="245" alt="Food and calorie tracking">
  <img src="screenshots/train.png" width="245" alt="Workout routines">
  <img src="screenshots/splits.png" width="245" alt="Workout splits">
</p>

## Features

- Calorie and macro tracking
- Food search that works offline
- Barcode scanning with Open Food Facts as a fallback
- Custom workout splits, sets, reps and weights
- Rest timers and Live Activities
- Workout history and progress graphs
- Local storage and CSV exports

## The food database

One of the more interesting parts of this project was getting the food database to fit on a phone. The original database took up roughly 3 GB, so I reduced it to the fields the app actually needs.

The iOS version uses a 44 MB SQLite database with 430,210 packaged foods and a separate file with about 13,400 generic foods.

## Tech

Swift, SwiftUI, SQLite (FTS5), WidgetKit, ActivityKit and AVFoundation.

## Running the app

Open `Mugful.xcodeproj` in Xcode, select the Mugful scheme and run it on an iPhone or simulator. You might need to set your own signing team if you're running it on a physical device.

Food data is from [USDA FoodData Central](https://fdc.nal.usda.gov/). Barcode lookups for products that aren't found locally use [Open Food Facts](https://world.openfoodfacts.org/).
