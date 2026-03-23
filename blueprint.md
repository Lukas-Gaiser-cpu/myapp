## **Project Overview**

This project is a Flutter application designed to help users manage their cigar collection. The app allows users to track their cigar inventory, view details about each cigar, and add new cigars to their collection.

### **Implemented Features:**

*   **Cigar Model:** A `Cigar` class that defines the properties of a cigar, including its name, brand, origin, and other details.
*   **Cigar List:** A main screen that displays a list of all the cigars in the user's collection.
*   **Cigar Details:** A detail screen that shows all the information about a specific cigar.
*   **Add/Edit Cigar:** A form that allows users to add new cigars to their collection or edit existing ones.

## **Current Task: UI/UX Redesign and Feature Enhancement**

The current task is to redesign the user interface of the application to be more visually appealing and user-friendly. This includes the following changes:

*   **Project Restructuring:**
    *   Create a `models` directory to store the `Cigar` class.
    *   Create a `widgets` directory to store reusable UI components.
    *   Move the `Cigar` class to its own file, `cigar.dart`, within the `models` directory.
    *   Create a new file, `cigar_card.dart`, in the `widgets` directory to encapsulate the UI for displaying a single cigar.
*   **UI Redesign:**
    *   Replace the existing `ListView` with a more visually engaging `GridView`.
    *   Create a new `CigarCard` widget that displays each cigar in a visually appealing way, with a placeholder for the cigar image, elegant styling with dark colors and gold accents, and a layout that is both visually appealing and easy to read.
*   **Feature Enhancement:**
    *   Add a new field to the `Cigar` class to store the image of the cigar.
    *   Update the `Cigar` class to include `toJson` and `fromJson` methods that handle the new image field.
    *   Update the main screen to use the new `GridView` and `CigarCard` widget.
    *   Replace the hardcoded cigar data with a dynamic list that can be updated by the user.