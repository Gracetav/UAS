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
  DateTime? _lastUpdated;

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
      _lastUpdated = DateTime.now();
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
    final primaryColor = Color(0xFF1565C0); // Example primary color
    final bgColor = Color(0xFFF7F9FB); // Off-white background

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('Konverter Mata Uang'),
        backgroundColor: primaryColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontFamily: 'MyCustomFont',
          fontWeight: FontWeight.bold,
          fontSize: 22,
        ),
      ),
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

            // Calculate exchange rate for info display
            final double? fromRate = (_latestRates![_fromCurrency] as num?)?.toDouble();
            final double? toRate = (_latestRates![_toCurrency] as num?)?.toDouble();
            double? exchangeRate;
            if (fromRate != null && toRate != null) {
              exchangeRate = toRate / fromRate;
            }

            return Center(
              child: SingleChildScrollView(
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  child: Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Currency Converter',
                          style: TextStyle(
                            fontFamily: 'MyCustomFont',
                            fontWeight: FontWeight.bold,
                            fontSize: 26,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _amountController,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(
                            fontFamily: 'MyCustomFont',
                            fontSize: 18,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Jumlah yang akan dikonversi',
                            labelStyle: const TextStyle(fontFamily: 'MyCustomFont'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: primaryColor, width: 2),
                            ),
                            prefixIcon: Icon(Icons.attach_money, color: primaryColor),
                          ),
                          onChanged: (_) => _performConversion(),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _fromCurrency,
                                items: currencies
                                    .map(
                                      (code) => DropdownMenuItem<String>(
                                        value: code,
                                        child: Text(
                                          code,
                                          style: const TextStyle(fontFamily: 'MyCustomFont'),
                                        ),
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
                                decoration: InputDecoration(
                                  labelText: 'Dari',
                                  labelStyle: const TextStyle(fontFamily: 'MyCustomFont'),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                style: const TextStyle(fontFamily: 'MyCustomFont', fontSize: 16),
                                iconEnabledColor: primaryColor,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: IconButton(
                                icon: Icon(Icons.swap_horiz, color: primaryColor, size: 28),
                                onPressed: _swapCurrencies,
                                tooltip: 'Tukar mata uang',
                                splashRadius: 24,
                              ),
                            ),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _toCurrency,
                                items: currencies
                                    .map(
                                      (code) => DropdownMenuItem<String>(
                                        value: code,
                                        child: Text(
                                          code,
                                          style: const TextStyle(fontFamily: 'MyCustomFont'),
                                        ),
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
                                decoration: InputDecoration(
                                  labelText: 'Ke',
                                  labelStyle: const TextStyle(fontFamily: 'MyCustomFont'),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                style: const TextStyle(fontFamily: 'MyCustomFont', fontSize: 16),
                                iconEnabledColor: primaryColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        Text(
                          _resultText.isEmpty ? 'Masukkan jumlah' : _resultText,
                          style: TextStyle(
                            fontFamily: 'MyCustomFont',
                            fontWeight: FontWeight.bold,
                            fontSize: 28,
                            color: primaryColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        if (exchangeRate != null)
                          Column(
                            children: [
                              Text(
                                '1 $_fromCurrency = ${exchangeRate.toStringAsFixed(4)} $_toCurrency',
                                style: const TextStyle(
                                  fontFamily: 'MyCustomFont',
                                  fontSize: 16,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Last Updated: ${_lastUpdated != null ? "${_lastUpdated!.hour.toString().padLeft(2, '0')}:${_lastUpdated!.minute.toString().padLeft(2, '0')}" : "-"}',
                                style: const TextStyle(
                                  fontFamily: 'MyCustomFont',
                                  fontSize: 13,
                                  color: Colors.black38,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
