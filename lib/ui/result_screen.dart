import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/scanner_bloc.dart';
import '../bloc/scanner_state.dart';
import '../bloc/scanner_event.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Result'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.read<ScannerBloc>().add(ResetScanner());
            Navigator.pop(context);
          },
        ),
      ),
      body: BlocBuilder<ScannerBloc, ScannerState>(
        builder: (context, state) {
          if (state is ScannerLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CardScanSuccess) {
            return _buildCardResult(context, state);
          } else if (state is PassbookScanSuccess) {
            return _buildPassbookResult(context, state);
          } else if (state is ScannerFailure) {
            return Center(child: Text('Error: ${state.error}'));
          }
          return const Center(child: Text('No data found'));
        },
      ),
    );
  }

  Widget _buildCardResult(BuildContext context, CardScanSuccess state) {
    final details = state.details;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Image.file(state.image, height: 200, fit: BoxFit.contain),
          ),
          const SizedBox(height: 24),
          const Text('Card Details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Divider(),
          _infoTile('Card Number', details.maskedCardNumber),
          _infoTile('Expiry Date', details.expiryDate ?? 'Not detected'),
          _infoTile('Holder Name', details.holderName ?? 'Not detected'),
          const SizedBox(height: 16),
          if (!details.isValid)
            const Text('Invalid Card Number (Luhn check failed)', style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }

  Widget _buildPassbookResult(BuildContext context, PassbookScanSuccess state) {
    final details = state.details;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Image.file(state.image, height: 200, fit: BoxFit.contain),
          ),
          const SizedBox(height: 24),
          const Text('Passbook Details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Divider(),
          _infoTile('Account Holder', details.accountHolderName ?? 'Not detected'),
          _infoTile('Account Number', details.accountNumber ?? 'Not detected'),
          _infoTile('IFSC Code', details.ifscCode ?? 'Not detected'),
        ],
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
