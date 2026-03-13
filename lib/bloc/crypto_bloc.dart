import 'package:crypto_bloc/bloc/crypto_event.dart';
import 'package:crypto_bloc/bloc/crypto_state.dart';
import 'package:crypto_bloc/crypto_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CryptoBloc extends Bloc<CryptoEvent, CryptoState> {
  final CryptoRepository cryptoRepository;

  CryptoBloc(this.cryptoRepository) : super(const CryptoState()) {
    on<LoadCryptoData>((event, emit) async {
      final localData = cryptoRepository.getLocalCryptoData();
      if (localData.isNotEmpty) {
        emit(
          state.copyWith(cryptoList: localData, isLoading: false, error: null),
        );
      } else {
        emit(state.copyWith(isLoading: true, error: null));

        await Future.delayed(Duration(seconds: 5));

        try {
          final data = await cryptoRepository.fetchCryptoData();
          emit(state.copyWith(cryptoList: data, isLoading: false));
        } catch (e) {
          print(e);
          emit(state.copyWith(error: e.toString(), isLoading: false));
        }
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
      final topTen = sortedList.take(10).toList();
      emit(state.copyWith(cryptoList: topTen));
    });

    on<FilterFall>((event, emit) {
      add(LoadCryptoData());
      final fallList = List.of(state.cryptoList);
      fallList.sort(
        (a, b) => double.parse(
          a.percentChange24h,
        ).compareTo(double.parse(b.percentChange24h)),
      );
      emit(state.copyWith(cryptoList: fallList.toList()));
    });

    on<ClearCache>((event, emit) async {
      await cryptoRepository.clearCache();

      emit(state.copyWith(cryptoList: []));
    });

    on<ToggleFavorite>((event, emit) {
      final currentFavorites = Set<String>.from(state.favoritesIds);
      if (currentFavorites.contains(event.id)) {
        currentFavorites.remove(event.id);
      } else {
        currentFavorites.add(event.id);
      }
      cryptoRepository.toggleFavorite(event.id);
      emit(state.copyWith(favoritesIds: currentFavorites));
    });

    on<FilterFavorites>((event, emit) {
      emit(state.copyWith(showOnlyFavorites: !state.showOnlyFavorites));
    });

    on<ClearAllFavorites>((event, emit) {
      cryptoRepository.clearFavorites();
      emit(state.copyWith(favoritesIds: {}));
    });
  }
}
