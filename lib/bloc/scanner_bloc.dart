import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/ocr_service.dart';
import '../utils/parsers.dart';
import 'scanner_event.dart';
import 'scanner_state.dart';

class ScannerBloc extends Bloc<ScannerEvent, ScannerState> {
  final OCRService ocrService;

  ScannerBloc({required this.ocrService}) : super(ScannerInitial()) {
    on<ScanCardRequested>((event, emit) async {
      emit(ScannerLoading());
      try {
        final text = await ocrService.extractText(event.image);
        final details = CardParser.parseCard(text);
        emit(CardScanSuccess(details, event.image));
      } catch (e) {
        emit(ScannerFailure(e.toString()));
      }
    });

    on<ScanPassbookRequested>((event, emit) async {
      emit(ScannerLoading());
      try {
        final text = await ocrService.extractText(event.image);
        final details = PassbookParser.parsePassbook(text);
        emit(PassbookScanSuccess(details, event.image));
      } catch (e) {
        emit(ScannerFailure(e.toString()));
      }
    });

    on<ResetScanner>((event, emit) {
      emit(ScannerInitial());
    });
  }
}
