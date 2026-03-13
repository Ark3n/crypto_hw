import 'package:crypto_bloc/bloc/crypto_bloc.dart';
import 'package:crypto_bloc/bloc/crypto_event.dart';
import 'package:crypto_bloc/bloc/crypto_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive.dart';

class CryptoPage extends StatelessWidget {
  const CryptoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Crypto App'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.shopping_cart_checkout_rounded),
          ),
          IconButton(
            onPressed: () {
              context.read<CryptoBloc>().add(ClearCache());
            },
            icon: Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: BlocConsumer<CryptoBloc, CryptoState>(
        listener: (context, state) {
          if (state.error != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Error')));
          }
        },
        builder: (context, state) {
          final lastUpdated = Hive.box(
            'settingsBox',
          ).get('last_updated', defaultValue: 'never updated');
          var displayList = state.cryptoList;

          if (state.showOnlyFavorites) {
            displayList = displayList.where((c) {
              return state.favoritesIds.contains(c.id);
            }).toList();
          }

          if (state.isLoading && state.cryptoList.isEmpty) {
            return Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              SizedBox(height: 20),
              if (state.isLoading && state.cryptoList.isNotEmpty)
                LinearProgressIndicator(),
              Text('Last Updated : $lastUpdated'),
              SizedBox(height: 20),
              Wrap(
                spacing: 8,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      context.read<CryptoBloc>().add(FilterGainers());
                    },
                    child: Text('Growth'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CryptoBloc>().add(FilterFavorites());
                    },
                    child: Text('Favorites'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CryptoBloc>().add(ClearAllFavorites());
                    },
                    child: Text('Clear Favorites'),
                  ),

                  ElevatedButton(
                    onPressed: () {
                      context.read<CryptoBloc>().add(ResetFilter());
                    },
                    child: Text('Reset'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CryptoBloc>().add(FilterTopTen());
                    },
                    child: Text('Top 10'),
                  ),

                  ElevatedButton(
                    onPressed: () {
                      context.read<CryptoBloc>().add(FilterFall());
                    },
                    child: Text('Fall'),
                  ),
                ],
              ),
              SizedBox(height: 20),

              Expanded(
                child: ListView.builder(
                  itemCount: displayList.length,
                  itemBuilder: (context, index) {
                    final crypto = displayList[index];
                    final isFavorite = state.favoritesIds.contains(crypto.id);
                    return Card(
                      child: ListTile(
                        title: Text(crypto.name),
                        subtitle: Text('${crypto.priceUsd}\$'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${crypto.percentChange24h}%',
                              style: TextStyle(
                                color:
                                    double.parse(crypto.percentChange24h) >= 0
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                context.read<CryptoBloc>().add(
                                  ToggleFavorite(crypto.id),
                                );
                              },
                              icon: isFavorite
                                  ? Icon(Icons.star)
                                  : Icon(Icons.star_border),
                              color: isFavorite ? Colors.yellow : Colors.grey,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
