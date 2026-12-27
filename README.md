
# Flutter Mobile Application Development

## CSC 307 – Holiday Assignment

This repository contains two Flutter mobile applications developed as part of the CSC 307 Holiday Assignment at Thomas Adewumi University.

The projects demonstrate mobile application development using Flutter and Dart, including user interface design, navigation, state management, user interaction, and local data persistence.

---

## Applications

### 1. Student Digital ID & Profile Card

**Project folder:** `app1_profile_card/`

A digital student identification application designed to display a student's personal and academic information in an organized profile-card interface.

**Features**
- Digital student profile card.
- Student name, matriculation number, department, and academic level.
- Student contact information.
- Custom profile avatar.
- Copy matriculation number functionality.
- Light and dark mode support.

### 2. SpendWise – Personal Expense & Budget Tracker

**Project folder:** `app3_expense_tracker/`

SpendWise is a personal finance application designed to help users record, monitor, and manage their income and expenses.

**Features**
- Dashboard displaying total balance, income, and expenses.
- Add income and expense transactions.
- Transaction categorization.
- Transaction history.
- Filter transactions by category.
- Swipe-to-delete transactions.
- Delete transactions.
- Undo deleted transactions.
- Automatic balance updates.
- Permanent local transaction storage using SharedPreferences.

---

## Screenshots

### Student Digital ID & Profile Card

**Light Mode**

![Student ID Light Mode](app1_profile_card/screenshot/student-id-light.png.png)

**Dark Mode**

![Student ID Dark Mode](app1_profile_card/screenshot/student-id-dark.png.png)

### SpendWise Expense Tracker

**Dashboard**

![SpendWise Dashboard](app3_expense_tracker/screenshots/spendwise_dashboard.png)

**Transaction History**

![SpendWise Transaction History](app3_expense_tracker/screenshots/spendwise_history.png)

---

## Technologies Used

- Flutter - version 3.50.1
- Dart
- Material Design
- SharedPreferences
- JSON Serialization
- Android Studio

---

## Project Structure

```text
tau-csc307-holiday-2410mss077/
│
├── app1_profile_card/
│   ├── lib/
│   ├── assets/
│   ├── screenshot/
│   └── pubspec.yaml
│
├── app3_expense_tracker/
│   ├── lib/
│   ├── screenshots/
│   └── pubspec.yaml
│
└── README.md
```

---

## Getting Started

### Requirements

- Flutter SDK
- Dart SDK
- Android Studio 
- Android Emulator 

### Running Application 1

```bash
cd app1_profile_card
flutter pub get
flutter run
```

### Running Application 2

```bash
cd app3_expense_tracker
flutter pub get
flutter run
```

---

## Data Storage

SpendWise uses SharedPreferences for local data persistence.

Transaction records are converted into JSON before being saved locally. When the application is reopened, previously saved transactions are loaded and displayed.

---

## Author

**Abisade Owodele**

Software Engineering Student  
Thomas Adewumi University

24/10MSS077

GitHub: https://github.com/Owodele004

---

## Repository

[CSC 307 Holiday Assignment – GitHub Repository](https://github.com/Owodele004/tau-csc307-holiday-2410mss077)
