# OCR Scanner App - Technical Assignment

A Flutter application that scans and extracts structured data from physical cards and bank passbooks using OCR and custom parsing logic.

## Features
- **Card Scanner**: Extracts Card Number, Expiry Date, and Card Holder Name.
- **Passbook Scanner**: Extracts Account Holder Name, Account Number, and IFSC Code.
- **Luhn Algorithm**: Manually implemented to validate credit card numbers.
- **Masking**: Card numbers are masked in the UI for security (XXXX XXXX XXXX 1234).
- **Camera/Gallery Integration**: Supports real-time camera scanning and gallery uploads for passbooks.

## Libraries Used
- `google_mlkit_text_recognition`: For extracting raw text from images.
- `camera` & `image_picker`: For capturing and selecting images.
- `flutter_bloc`: For state management.
- `permission_handler`: For handling camera and storage permissions.

## How to Run
1. Ensure you have Flutter installed and an Android device/emulator connected.
2. Run `flutter pub get` to install dependencies.
3. Run `flutter run`.

## Assumptions Made
- **Name Detection**: Names on cards and passbooks are often noisy. The parser assumes the name is a line with at least two words and no digits, excluding common card labels.
- **IFSC Format**: Assumes the standard 11-character format (4 letters, '0', 6 alphanumeric).
- **Date Format**: Detects MM/YY, MM-YY, and MMYY.

## What was skipped and why
- **Advanced Image Pre-processing**: Grayscale conversion or thresholding before OCR was skipped to keep the implementation within the time limit, relying on ML Kit's robust default processing.
- **Real-time Camera Overlay**: Used `image_picker` for simplicity; a custom camera controller with a bounding box overlay would provide a better UX but takes more time to implement.

## Parsing Logic Details
- **Card Parser**: Uses RegEx to find potential 13-19 digit numbers, then validates them using the manual Luhn implementation.
- **Passbook Parser**: Searches for keywords like "Account", "Name", "IFSC" to locate relevant fields in proximity.
