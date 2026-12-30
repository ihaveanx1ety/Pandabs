# Pandabs

Pandabs (previously called Mugful) started out of frustration with having to pay for apps just to track my workouts and food intake. I was taking a Data Structures class at the time, so I decided to make my own tracker as a personal project.

I started off working with the food data in Python and later built the iOS app in Xcode with AI assistance. I'm still working on it.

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

One of the harder parts was getting the USDA food data to fit on a phone. I used Python scripts to process about 3.3 GB of USDA files, remove duplicates and invalid entries, and keep only the data the app needed. The final app ships with about 45 MB of food data.

The SQLite database has 430,210 packaged foods, and there's a separate file with about 13,400 generic foods. I also used Python to cross-check nutrition values and barcode matches against USDA data and read workout splits from an Excel file.

The resulting food data is included in this repo, but the original Python scripts aren't.

## Tech

Python (data processing), Swift, SwiftUI, SQLite (FTS5), WidgetKit, ActivityKit and AVFoundation.

## Running the app

Open `Pandabs.xcodeproj` in Xcode, select the Pandabs scheme and run it on an iPhone or simulator. You might need to set your own signing team if you're running it on a physical device.

Food data is from [USDA FoodData Central](https://fdc.nal.usda.gov/). Barcode lookups for products that aren't found locally use [Open Food Facts](https://world.openfoodfacts.org/).
