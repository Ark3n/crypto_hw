import 'package:crypto_bloc/models/crypto_model.dart';

class CryptoRepository {
  Future<List<CryptoModel>> fetchCryptoData() async {
    await Future.delayed(Duration(seconds: 5));

    return [
      CryptoModel(name: 'Bitcoin', symbol: '', price: 65000, change: 2.5),
      CryptoModel(name: 'Ethereum', symbol: '', price: 3200, change: -1.2),
      CryptoModel(name: 'Solano', symbol: '', price: 150, change: 4.8),
      CryptoModel(name: 'Cardano', symbol: '', price: 0.55, change: 0.3)
    ];
  }
}
