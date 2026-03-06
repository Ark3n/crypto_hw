import 'package:crypto_bloc/bloc/crypto_event.dart';
import 'package:crypto_bloc/bloc/crypto_state.dart';
import 'package:crypto_bloc/crypto_repository.dart';
import 'package:crypto_bloc/models/crypto_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CryptoBloc extends Bloc<CryptoEvent, CryptoState> {
  final CryptoRepository cryptoRepository;

  CryptoBloc(this.cryptoRepository) : super(const CryptoState()) {
    on<LoadCryptoData>((event, emit) async {
      emit(state.copyWith(isLoading: false, error: null));

      try {
        final data = await cryptoRepository.fetchCryptoData();
        emit(state.copyWith(cryptoList: data, isLoading: false));
      } catch (e) {
        print(e);
        emit(state.copyWith(error: e.toString(), isLoading: false));
      }
    });

    on<FilterGainers>((event, emit) {
      final gainers = state.cryptoList.where(
        (item) => double.parse(item.percentChange24h) > 0,
      );

      emit(state.copyWith(cryptoList: gainers.toList()));
    });

    on<ResetFilter>((event, emit) {
      add(LoadCryptoData());
    });

    on<FilterTopTen>((event, emit) {
      final sortedList = List.of(state.cryptoList);

      sortedList.sort(
        (a, b) => double.parse(
          b.percentChange24h,
        ).compareTo(double.parse(a.percentChange24h)),
      );
      final topTen = sortedList.take(3).toList();
      emit(state.copyWith(cryptoList: topTen));
    });

    on<FilterFall>((event, emit) {
      final fallList = List.of(state.cryptoList);
      fallList.sort(
        (a, b) => double.parse(
          a.percentChange24h,
        ).compareTo(double.parse(b.percentChange24h)),
      );
      emit(state.copyWith(cryptoList: fallList.toList()));
    });
  }
}
