SpendWise — Expense Tracker
SpendWise is a native iOS expense tracker that helps users record everyday spending, organize expenses into categories, understand monthly spending patterns, and receive AI-generated financial observations.

Team members
Add your team member name(s) here.
Main features
Dashboard with current-month and all-time spending totals.
Create, read, update, and delete expense records.
Create categories from the Categories page or directly from the expense creation form.
Manage categories with friendly color names and icon choices.
Search expenses by title or notes and filter by category.
Monthly reports with a category breakdown chart.
Gemini AI spending insights and natural-language questions, such as:
Where am I spending the most money?
What category increased the most this month?
How can I reduce my spending?
AI comparisons use current- and previous-month category totals to generate observations and possible savings suggestions.
Technologies
Swift 5
SwiftUI
SwiftData
MVVM architecture
Repository pattern
Swift Charts
NavigationStack and sheet presentation
Google Gemini API (Gemini 3.8 Flash)
Local Resources/secrets.plist configuration for the Gemini API key
Architecture
The project is organized into:

Models/: SwiftData Expense and Category models.
Views/: SwiftUI screens and reusable components.
ViewModels/: SpendWiseViewModel, which owns CRUD operations and presentation data.
Data/: repository protocol and SwiftData repository implementation.
Services/: currency formatting, loading the Gemini API key from the app bundle, and Gemini API communication.
The view model coordinates CRUD operations through the repository. Views display state and forward user actions to the view model. SwiftData persists records locally on the device. The Gemini service is isolated from the UI and is called only when the user explicitly requests an AI analysis or asks a question.

Requirements
Xcode 15 or later
iOS 17.0 or later
macOS capable of running the required Xcode version
A Gemini API key for the optional AI feature
Run the app
Unzip the project.
Open SpendWise.xcodeproj in Xcode.
Select the SpendWise scheme.
Choose an iOS 17+ simulator or connected iPhone.
Press Run (⌘R).
Starter categories are created automatically on first launch.
Configure Gemini AI (optional)
Create a Gemini API key in Google AI Studio: https://aistudio.google.com/app/apikey
In Finder, open SpendWise/Resources/.
Make a copy of secrets.example.plist in the same folder.
Rename the copy to exactly secrets.plist (keep the example file unchanged).
Open secrets.plist and replace PASTE_YOUR_GEMINI_API_KEY_HERE with your real API key. Keep the key under the GEMINI_API_KEY key.
In Xcode, add secrets.plist to the Resources group in the Project Navigator. In the add-file dialog, enable Copy items if needed and select the SpendWise app target. Confirm that secrets.plist appears under SpendWise → Build Phases → Copy Bundle Resources. If it does not, add it to that phase. Do not use a separate Copy Files phase with a Resources destination: the app loads the file from the main bundle root. Do not add secrets.example.plist as the runtime secrets file.
Run SpendWise and open the Reports tab. Tap Analyze my spending or type a question and tap Ask SpendWise AI.
The app is configured to call gemini-3.8-flash. The real secrets.plist is excluded by .gitignore; never commit your real key to GitHub. An API key included in an iOS app bundle can still be extracted, so this protects against accidental source-control exposure, not determined reverse engineering. The AI request sends category-level monthly totals and month labels to Google Gemini; it does not send individual transaction titles or notes. The feature requires an internet connection and a valid API key. If no key is configured, all non-AI expense tracking features continue to work.

Gemini troubleshooting

HTTP 503 / overloaded / too much traffic: Gemini may be temporarily unavailable or experiencing high demand. Wait a few minutes and try again. This response alone does not mean your API key or secrets.plist is incorrect. Avoid repeatedly sending requests in quick succession.
HTTP 404 / model not found: Check that the app is using the model name configured in Services/Formatters.swift and that the model is available to the API key/project.
Missing API key message: Confirm the file is named exactly secrets.plist, contains the GEMINI_API_KEY entry, and is included in Copy Bundle Resources.
The app currently displays Gemini request errors to the user; it does not automatically retry HTTP 503 responses.

GitHub submission
Create a public GitHub repository and push the complete project. Replace this section with your public repository URL before submitting.

Notes
Currency formatting follows the device's current locale.
Expense and category data is stored locally with SwiftData.
AI observations are informational estimates, not professional financial advice.
