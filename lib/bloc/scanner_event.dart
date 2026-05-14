import 'dart:io';

abstract class ScannerEvent {}

class ScanCardRequested extends ScannerEvent {
  final File image;
  ScanCardRequested(this.image);
}

class ScanPassbookRequested extends ScannerEvent {
  final File image;
  ScanPassbookRequested(this.image);
}

class ResetScanner extends ScannerEvent {}
