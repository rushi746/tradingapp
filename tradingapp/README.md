# Flutter Trading App Assignment

A fully functional, simulated market trading app built with Flutter and Riverpod. 
This project fulfills the requirements for the "021 Trading App Flutter Assignment".

## Features Completed
1. **Watchlist**: Create, delete, reorder, and add stocks to multiple watchlists. Watchlists persist across restarts.
2. **Live Prices Mimic**: A custom `MarketDataService` emits continuous price ticks for 10 mock stocks. Prices update smoothly without jank, flashing green/red on changes.
3. **Buy/Sell Ticket**: Validates margins/holdings before submitting. Deducts from the simulated wallet balance and updates holdings seamlessly.
4. **Holdings**: Displays your portfolio with real-time P&L updating automatically alongside the market feed. Includes sorting options.
5. **Persistence**: The wallet balance, watchlists, and portfolio holdings all persist across app restarts using `shared_preferences`.

## Stack
- Flutter (Stable Channel)
- State Management: `flutter_riverpod`
- Local Storage: `shared_preferences`
- Styling: Google Fonts (Inter)

## How to Run
1. Ensure you have Flutter installed and on the stable channel.
2. Clone this repository.
3. Navigate to the project root directory.
4. Run the following command:
   ```bash
   flutter pub get && flutter run
   ```
5. No extra backend or configuration is required!

## Walkthrough Video
*(Attach your Loom or screen recording link here before submission)*
