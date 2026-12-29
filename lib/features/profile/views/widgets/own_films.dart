import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../film_reviews/data/review_repository.dart';
import '../../../home/bloc/home_bloc.dart';
import '../../../home/bloc/home_screen_event.dart';
import '../../../home/bloc/home_screen_state.dart';
import '../../../home/data/home_repository.dart';
import '../../../home/views/tabs/films_tab.dart';
import '../../../movie_lists/data/movie_list_repository.dart';
import 'profile_loading.dart';

/// The viewer's own films, lists and takes on their profile. They are Home's,
/// so a change here shows there; a profile opened over the whole window, with
/// no Home around it, reads them for itself.
class OwnFilms extends StatefulWidget {
  const OwnFilms({super.key, this.reviews, this.movieLists});

  final ReviewRepository? reviews;
  final MovieListRepository? movieLists;

  @override
  State<OwnFilms> createState() => _OwnFilmsState();
}

class _OwnFilmsState extends State<OwnFilms> {
  @override
  void initState() {
    super.initState();
    // Films may have been marked on their own pages since.
    context.read<HomeBloc?>()?.add(HomeRefreshRequested());
  }

  @override
  Widget build(BuildContext context) {
    final films = BlocBuilder<HomeBloc, HomeScreenState>(
      builder: (context, state) => switch (state) {
        HomeLoading() => const ProfileLoading(),
        final HomeLoaded loaded => FilmsTab(
            state: loaded,
            reviews: widget.reviews,
            movieLists: widget.movieLists,
          ),
      },
    );
    if (context.read<HomeBloc?>() != null) return films;
    return BlocProvider(
      create: (_) => HomeBloc(
          repository: ApiHomeRepository(), gateway: FakePointsGateway())
        ..add(const HomeStarted()),
      child: films,
    );
  }
}
