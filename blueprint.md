## **Project Overview**

This project is a Flutter application designed to help users manage their cigar collection. The app allows users to track their cigar inventory, view details about each cigar, add new cigars to their collection, and view statistics about their collection.

### **Implemented Features:**

*   **Cigar Model:** A `Cigar` class that defines the properties of a cigar, including its name, brand, origin, and other details.
*   **Cigar List:** A main screen that displays a list of all the cigars in the user's collection.
*   **Cigar Details:** A detail screen that shows all the information about a specific cigar.
*   **Add/Edit Cigar:** A form that allows users to add new cigars to their collection or edit existing ones.
*   **Statistics Screen:** A screen that displays statistics about the user's cigar collection, including a pie chart of cigar origins and cards with quick stats.
*   **Logbook:** A screen that displays a history of smoked cigars.

## **Current Task: Integrate Statistics Screen**

The current task was to integrate the `statistics_screen.dart` into the main application. This involved the following steps:

*   **Fixing the `statistics_screen.dart`:** The `_buildStatCard` method was moved out of the `build` method to fix a build error.
*   **Importing the `statistics_screen.dart`:** The `statistics_screen.dart` file was imported into `lib/main.dart`.
*   **Adding a Navigation Link:** A new `ListTile` was added to the `Drawer` in `lib/main.dart` to allow navigation to the `StatisticsScreen`.
