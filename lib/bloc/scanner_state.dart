import 'dart:io';
import '../models/card_details.dart';
import '../models/bank_details.dart';

abstract class ScannerState {}

class ScannerInitial extends ScannerState {}

class ScannerLoading extends ScannerState {}

class CardScanSuccess extends ScannerState {
  final CardDetails details;
  final File image;
  CardScanSuccess(this.details, this.image);
}

class PassbookScanSuccess extends ScannerState {
  final BankDetails details;
  final File image;
  PassbookScanSuccess(this.details, this.image);
}

class ScannerFailure extends ScannerState {
  final String error;
  ScannerFailure(this.error);
}
