# Simple Delivery App

A Flutter mobile application for delivery tracking, built as an interview task demonstrating API integration, Google Maps, and location services.

## Features

- **Phase 1**: Display hardcoded delivery details with Google Map
- **Phase 2**: Fetch delivery data from REST API
- **Bonus**: Google Directions API for actual road routes

## Project Structure

```
lib/
├── main.dart                      # Entry point
├── config/
│   └── env_config.dart            # Environment configuration
├── models/
│   └── delivery.dart              # Delivery data model
├── services/
│   ├── delivery_service.dart      # PHASE 2: API integration
│   └── directions_service.dart    # Directions API service
├── screens/
│   └── delivery_screen.dart       # Main screen
└── widgets/
    ├── delivery_details_card.dart # Details card widget
    └── delivery_map.dart          # Map widget
```

## Tech Stack

- **Flutter** (latest stable)
- **google_maps_flutter** - Map display and markers
- **geolocator** - Location permissions and GPS
- **http** - API calls
- **flutter_dotenv** - Environment configuration

## Setup Instructions

```bash
cd delivery_app_task
flutter pub get
flutter run
```

## API Format

The app expects the following JSON format:

```json
{
  "customerName": "John Doe",
  "packageDetails": "Small box - documents",
  "destination": {
    "address": "Colombo Fort",
    "latitude": 6.9344,
    "longitude": 79.8428
  }
}
```

## Phase Implementation Details

### Phase 1: Hardcoded Data
- Delivery details card (Customer, Package, Destination)
- Google Map with current location marker
- Destination marker with InfoWindow
- Straight-line polyline route

### Phase 2: API Integration
- Fetch delivery data via HTTP GET
- Loading indicator while fetching
- Error handling with Retry button
- Refresh button in AppBar

### Bonus: Directions API
- Actual road route from Google Directions API
- Polyline decoder for encoded routes
- Fallback to straight line on error

## Architecture

- **StatefulWidget + setState** (no Riverpod/Bloc as per requirements)
- Separation of concerns with models, services, widgets, and screens
- Clear comments marking Phase 1 and Phase 2 code

## Permissions

Android permissions configured in `AndroidManifest.xml`:
- `ACCESS_FINE_LOCATION` - GPS location
- `ACCESS_COARSE_LOCATION` - Approximate location
- `INTERNET` - API calls and map tiles
