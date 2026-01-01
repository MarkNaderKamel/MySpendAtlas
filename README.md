# My Spend Atlas  
### AI-Augmented Personal Finance Intelligence Platform

My Spend Atlas is a **professional-grade personal finance application** built with **Flutter**, designed to help individuals and freelancers **gain clarity, control, and long-term insight into their financial lives**.

Unlike traditional expense trackers, My Spend Atlas focuses on **financial understanding and decision-making**, combining structured money management with **AI-powered insights**, advanced analytics, and a clean, modern user experience.

This app provides financial information only and does not offer professional financial advice. All financial decisions remain the user’s responsibility.

---

## ✨ What Makes My Spend Atlas Different?

- Not just tracking — **financial intelligence**
- AI-assisted insights, not generic tips
- Offline-first & privacy-focused
- Designed for real-world use cases (freelancers, individuals, long-term planners)
- Full Arabic (RTL) & English localization

---

## 🧩 Feature Overview

### 💰 Core Money Management
- Income & expense tracking with flexible categories
- Monthly budgets with progress indicators
- Savings goals with visual tracking
- Detailed transaction history with advanced filters

### 🤖 AI-Augmented Financial Insights
- Integrated **Gemini AI Financial Advisor**
- Smart alerts for:
  - Overspending patterns
  - Low savings rate
  - High debt-to-income ratio
- **Financial Health Score (A–F)** summarizing overall financial wellness

> AI is used as a **decision-support tool**, while all financial logic and calculations are explicitly engineered and validated.

---

### 📈 Advanced Financial Modules
- **Investment Portfolio Tracking**
  - Crypto
  - Stocks
  - Real Estate
- Net worth calculation & growth tracking
- **Debt Payoff Planning**
  - Snowball method
  - Avalanche method
- **Freelancer & Project Management**
  - Client projects
  - Payments & invoices
- Calendar-based daily expense visualization

---

### 📊 Reports & Export
- Visual analytics (Pie & Bar charts)
- Cash flow analysis
- **PDF report generation** and printing support

---

## 🌍 Localization & UX
- English & Arabic languages
- Full Right-to-Left (RTL) layout support
- Modern dark UI with focus on readability and usability
- First-time user onboarding experience

---

## 🛠️ Technology Stack

- **Framework:** Flutter (Dart)
- **Architecture:** Modular & scalable
- **State Management:** Riverpod
- **Local Storage:** Hive (offline-first NoSQL)
- **AI Integration:** Google Gemini API
- **Charts & Analytics:** fl_chart
- **PDF Generation:** pdf & printing

---

## 📱 Screenshots

| Dashboard | Dashboard | Expenses | Add Option | Calender | Investment |
|----------|--------|-----------|----------|--------|-----------|
| ![Dashboard](screenshots/001.png) | ![Dashboard](screenshots/002.png) | ![Expenses](screenshots/003.png) | ![Add Option](screenshots/004.png) | ![Calender](screenshots/005.png) | ![Investment](screenshots/007.png) | 

| More Screen | More Screen 2 | AI Advisor | Net Worth | Reports | Reports PDF |
|----------|--------|-----------|----------|--------|-----------|
![More Screen](screenshots/010.png) | ![More Screen 2](screenshots/024.png) |  ![AI Advisor](screenshots/012.png) | ![Net Worth](screenshots/019.png) | ![Reports](screenshots/020.png) | ![Reports PDF](screenshots/016.png) |

| Financial Healh | Debts | Debts | Savings | Savings | Future Plans |
|----------|--------|-----------|----------|--------|-----------|
![Financial Healh](screenshots/017.png) | ![Debts](screenshots/025.png) | ![Debts](screenshots/026.png) | ![Savings](screenshots/027.png) | ![Savings](screenshots/028.png) | ![Future Plans](screenshots/029.png) |

| Future Plans | Card Payments | Settings |
|----------|--------|-----------|
|![Future Plans](screenshots/030.png) | ![Card Payments](screenshots/031.png) | ![Settings](screenshots/034.png) |
---

## 🛠️ Tech Stack

- **Framework:** Flutter (Dart)
- **State Management:** Riverpod
- **Local Storage:** Hive (Offline-first NoSQL)
- **AI Integration:** Google Gemini API
- **Charts:** fl_chart
- **PDF Generation:** pdf & printing packages

---

## 🔒 Privacy & Data

- All financial data is stored locally on the device

- No forced cloud sync

- AI requests only use anonymized financial summaries
---
## 🏁 Getting Started

### Prerequisites
- Flutter SDK (latest stable)
- Java 11 or 17
- Google Gemini API Key

### Installation

```bash
git clone https://github.com/MarkNaderKamel/MySpendAtlas.git
cd my-spend-atlas
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
flutter build apk --release

