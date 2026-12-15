# Dompet Mahasiswa

A personal finance tracking and budget planning Flutter application designed specifically for college students, featuring a clean, modern minimalist interface.

## Screenshots

| Dashboard (Light) | Dashboard (Dark) | Monthly Report | AI Budget Planner |
| :---: | :---: | :---: | :---: |
| <img width="200" alt="Dashboard Light Mode" src="https://github.com/user-attachments/assets/25dc2e2e-a689-4777-8b70-85bded05f189" /> | <img width="200" alt="Dashboard Dark Mode" src="https://github.com/user-attachments/assets/d873bb6d-c671-4971-b877-4f366e0b83ef" /> | <img width="200" alt="Monthly Report" src="https://github.com/user-attachments/assets/62c95bda-c3f4-4a76-ba85-f715178dea96" /> | <img width="200" alt="AI Budget Planner" src="https://github.com/user-attachments/assets/3601759c-6697-4aaf-aad0-e95a77e724b1" /> |

## Key Features

- **Dashboard & Balance Summary:** Displays active total balance, monthly income, and monthly expenses in real time.
- **Currency Exchange Conversion:** Converts the main balance directly into foreign currencies (`USD` and `JPY`) using reference exchange rates from the [Frankfurter API](https://www.frankfurter.dev/).
- **Monthly Budget Management:** Sets spending limits per expense category (*Makanan*, *Transportasi*, *Kuliah*) complete with visual progress indicators and automatic alerts when any category exceeds its budget limit.
- **AI-Powered Budget Planner:** Automatically recommends fund allocations (Food & Drinks, Tuition & Data, Transportation & Emergency, Mandatory Savings) and daily spending limits based on remaining allowance and duration using the Google Gemini API.
- **Transaction Logging & History:** Adds, edits, and deletes income and expense transactions with automatic thousands separators (`1.000.000`) and history filters (*Semua*, *Masuk*, *Keluar*).
- **Monthly Reports & Charts:** Visualizes monthly income vs. expense comparisons alongside category-by-category spending breakdowns.
- **Dark Mode & Light Mode:** Supports seamless switching between dark and light themes with smooth animated transitions.

## Design & Color Palette

This application follows a strict minimalist color system:
- **Ink (`#0B0B0C`):** Dark Mode background and Light Mode primary text.
- **White (`#FFFFFF`):** Light Mode background and Dark Mode primary text.
- **Lime (`#C6F432`):** Primary accent color for the balance card, action buttons, and progress indicators.
- **Semantic Status:** Green (`#16A34A`) for income and Red (`#EF4444`) for expenses and budget limit warnings.

## Project Structure

```text
lib/
├── database/
│   └── database_helper.dart        # Local SQLite storage (transactions & settings)
├── providers/
│   └── transaction_provider.dart   # State management using Provider
├── screens/
│   ├── add_transaction_screen.dart # Add & edit transaction form
│   ├── dashboard_screen.dart       # Main home dashboard
│   ├── plan_screen.dart            # AI-powered budget planner
│   ├── profile_screen.dart         # Monthly category budget settings
│   ├── report_screen.dart          # Monthly reports & category breakdowns
│   └── transaction_screen.dart     # Transaction history list & filters
├── services/
│   ├── ai_service.dart             # Google Gemini API integration
│   └── currency_service.dart       # Currency exchange rate integration (frankfurter.dev)
├── utils/
│   └── currency_formatter.dart     # Rupiah, date, and thousands input formatters
├── widgets/
│   ├── balance_card.dart           # Balance summary & currency conversion card
│   ├── budget_card.dart            # Monthly budget overview card
│   ├── monthly_chart.dart          # Monthly comparison bar chart
│   └── transaction_item.dart       # Individual transaction card item
└── main.dart                       # Theme configuration, navigation, and entry point

## Prerequisites

Before running this project, make sure you have installed:

- [Flutter SDK](https://docs.flutter.dev/get-started/install) >= 3.10.0
- Dart SDK >= 3.0.0
- [Android Studio](https://developer.android.com/studio) or [Visual Studio Code](https://code.visualstudio.com/)
- Android Emulator or a physical Android device
- Google Gemini API Key (optional, required only for the AI Budget Planner)

## Getting Started

Follow these steps to set up and run the project locally.

### 1. Clone the Repository

```bash
git clone <your-repository-url>
cd dompet_mahasiswa
```

### 2. Install Dependencies

Run the following command to install all required Flutter packages:

```bash
flutter pub get
```

### 3. Configure Google Gemini API Key

The Gemini API key is required only for the AI Budget Planner feature.

1. Visit [Google AI Studio](https://aistudio.google.com/).
2. Generate your Gemini API key.
3. Create a `.env` file in the root directory of the project.
4. Add your API key:

```env
GEMINI_API_KEY=your_api_key_here
```

5. Make sure `.env` is listed in your `.gitignore` file.
6. Run the application:

```bash
flutter run
```

**Note:** The Gemini API key is optional. Without it, core features such as transaction management, monthly budgeting, financial reports, and currency conversion will continue to work normally. Only the AI Budget Planner requires the API key.e.

### 4. Run the Application

If you do not need the AI Budget Planner, simply run:

```bash
flutter run
```

## Tech Stack

| Technology | Description |
|---|---|
| Flutter | Cross-platform application framework |
| Dart | Primary programming language |
| Provider | State management |
| SQLite (sqflite) | Local database storage |
| HTTP | API communication |
| Google Generative AI | AI-powered budget recommendations |
| Frankfurter API | Foreign currency exchange rates |

## External APIs

### Frankfurter API

Used to retrieve reference exchange rates for converting the main balance

### Google Gemini API

Used to generate personalized budget allocation recommendations based on the user's available funds and budget duration.

Website: https://aistudio.google.com/

Purpose: AI-powered budget planning.

### Supported Platforms
Android

## Contributors

- [Lukman Nur Hakim](https://github.com/lukmannm) (@lukmannm)
- [Ninis Indah Trisia](https://github.com/trisiaa) (@trisiaa)
- [Bintang Hanifatul Manunggal](https://github.com/bintanghan07) (@bintanghan07)
- [Permadi Pratama](https://github.com/YoiMiya04mei) (@YoiMiya04mei)
