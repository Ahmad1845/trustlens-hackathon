# TrustLens 🛡️

**TrustLens** is a modern, AI-powered compliance and onboarding platform built for digital wallets and financial institutions. By leveraging advanced Large Language Models (LLMs) and real-time data persistence, TrustLens provides immediate risk scoring and Enhanced Due Diligence (EDD) recommendations for new applicants.

![TrustLens Architecture](architecture_diagram.html)

## 🚀 Features

*   **Intelligent Onboarding:** A streamlined, responsive intake form for gathering critical applicant KYC/AML data (CNIC, Employment Type, Income, Transaction Volume).
*   **AI Risk Assessment:** Integrated with **Groq (Llama-3)** for lightning-fast, contextual risk analysis. The AI evaluates the holistic profile (e.g., distinguishing between plausible informal income and highly suspicious transaction ratios) and returns a structured JSON risk score.
*   **Robust Offline Fallback:** Designed for high availability. If the AI API fails, rate-limits, or loses connectivity, TrustLens instantly falls back to a deterministic, math-based risk model (Income-to-Volume ratio calculation) so onboarding never stops.
*   **Compliance Officer Dashboard:** A sleek, Material 3 administration panel featuring:
    *   Interactive Risk Distribution Charts (powered by `fl_chart`).
    *   Real-time metrics (Total Applications, EDD Queue size).
    *   Detailed Case Review Modals for officers to manually Approve, Reject, or Escalate applications based on the AI's reasoning.
*   **Real-time Database:** Backed by **Supabase** for secure, instantaneous data synchronization.

## 🛠️ Tech Stack

*   **Frontend:** [Flutter](https://flutter.dev/) (Dart)
*   **Backend/Database:** [Supabase](https://supabase.com/) (PostgreSQL)
*   **AI Engine:** [Groq API](https://groq.com/) (`llama-3.3-70b-versatile`)
*   **State Management:** `provider`
*   **Networking:** `dio`

## ⚙️ Getting Started

### Prerequisites
*   Flutter SDK (^3.10.4)
*   A Supabase Project
*   A Groq API Key

### Installation

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/Ahmad1845/trustlens-hackathon.git
    cd trustlens-hackathon
    ```

2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Environment Variables:**
    Create a `.env` file in the root directory of the project and add your keys:
    ```env
    SUPABASE_URL=https://your-project-id.supabase.co
    SUPABASE_ANON_KEY=your-anon-key
    GROQ_API_KEY=your-groq-api-key
    ```
    *(Note: Ensure you have disabled Row Level Security (RLS) on your `applications` table in Supabase for testing purposes).*

4.  **Run the app:**
    ```bash
    # For Windows Desktop
    flutter run -d windows
    
    # For Android
    flutter run -d android
    ```

## 🤝 Collaboration
Built collaboratively by **Ahmad1845** and **Abdullah01607** during the hackathon.

---
*Disclaimer: This is a hackathon prototype designed for demonstration purposes. It does not perform actual government CNIC verification.*
