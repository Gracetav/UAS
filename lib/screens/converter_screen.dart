import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/app_drawer.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final ApiService _apiService = ApiService();
  late Future<Map<String, dynamic>> _ratesFuture;

  final TextEditingController _amountController = TextEditingController();
  String _fromCurrency = 'USD';
  String _toCurrency = 'IDR';
  String _resultText = '';

  Map<String, dynamic>? _latestRates;

  @override
  void initState() {
    super.initState();
    _ratesFuture = _apiService.getRates();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _performConversion() {
    final rates = _latestRates;
    if (rates == null) return;

    final inputText = _amountController.text.trim();
    if (inputText.isEmpty) {
      setState(() {
        _resultText = '';
      });
      return;
    }

    final double? amount = double.tryParse(inputText.replaceAll(',', '.'));
    if (amount == null) {
      setState(() {
        _resultText = 'Input tidak valid';
      });
      return;
    }

    final double? fromRate = (rates[_fromCurrency] as num?)?.toDouble();
    final double? toRate = (rates[_toCurrency] as num?)?.toDouble();

    if (fromRate == null || toRate == null) {
      setState(() {
        _resultText = 'Kurs tidak tersedia';
      });
      return;
    }

    final double result = (amount / fromRate) * toRate;
    setState(() {
      _resultText =
          '${amount.toStringAsFixed(2)} $_fromCurrency = ${result.toStringAsFixed(2)} $_toCurrency';
    });
  }

  void _swapCurrencies() {
    setState(() {
      final temp = _fromCurrency;
      _fromCurrency = _toCurrency;
      _toCurrency = temp;
    });
    _performConversion();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Konverter Mata Uang')),
      drawer: const AppDrawer(),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _ratesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }
          if (snapshot.hasData) {
            _latestRates = snapshot.data!;
            final List<String> currencies =
                _latestRates!.keys.map((e) => e.toString()).toList()..sort();

            if (!currencies.contains(_fromCurrency)) _fromCurrency = 'USD';
            if (!currencies.contains(_toCurrency)) {
              _toCurrency = currencies.first;
            }

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah yang akan dikonversi',
                    ),
                    onChanged: (_) => _performConversion(),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: _fromCurrency,
                          items: currencies
                              .map(
                                (code) => DropdownMenuItem<String>(
                                  value: code,
                                  child: Text(code),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              _fromCurrency = value;
                            });
                            _performConversion();
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.swap_vert),
                        onPressed: _swapCurrencies,
                      ),
                      Expanded(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: _toCurrency,
                          items: currencies
                              .map(
                                (code) => DropdownMenuItem<String>(
                                  value: code,
                                  child: Text(code),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              _toCurrency = value;
                            });
                            _performConversion();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Center(
                    child: Text(
                      _resultText,
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
