# Pandabs

Pandabs (previously called Mugful) started out of frustration with having to pay for apps just to track my workouts and food intake. I was taking a Data Structures class at the time, so I decided to make my own tracker as a personal project.

It started off in Python and I later brought it to iOS using Xcode with AI assistance. I'm still working on it.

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

Open `Pandabs.xcodeproj` in Xcode, select the Pandabs scheme and run it on an iPhone or simulator. You might need to set your own signing team if you're running it on a physical device.

Food data is from [USDA FoodData Central](https://fdc.nal.usda.gov/). Barcode lookups for products that aren't found locally use [Open Food Facts](https://world.openfoodfacts.org/).
