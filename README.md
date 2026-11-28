# PulseLocal

PulseLocal is a SwiftUI iOS app that uses the device's approximate location to:

- match recent WHO Disease Outbreak News notices to locality, region, or country names;
- find nearby hospitals and public-health offices with Apple Maps;
- provide tap-to-call health and emergency contacts when available; and
- show practical do's and don'ts grouped by transmission context.

## Run

1. Open `PulseLocal.xcodeproj` in Xcode 26 or newer.
2. Select the `PulseLocal` scheme and an iOS 18+ simulator or device.
3. Build and run.
4. Choose **Use My Location** inside the app when ready.

The app requests **When In Use** location access only. Simulator testing works best after choosing a simulated location from Xcode's location menu.

## Data and safety boundaries

The WHO endpoint is queried directly from the app and no API key is required. Matching is intentionally conservative and based on place names in notice text; it is not an epidemiological risk model. A missing match is never presented as proof that an area is disease-free.

Hospital, public-health office, phone, and direction data come from Apple Maps and may be incomplete or change. PulseLocal is informational and is not a diagnostic or emergency-response tool.
