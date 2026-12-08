import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/statistics.dart';
import '../../domain/usecases/get_statistics_usecase.dart';

sealed class StatisticsState extends Equatable {
  const StatisticsState();

  @override
  List<Object?> get props => [];
}

class StatisticsInitial extends StatisticsState {
  const StatisticsInitial();
}

class StatisticsLoading extends StatisticsState {
  const StatisticsLoading();
}

class StatisticsLoaded extends StatisticsState {
  const StatisticsLoaded(this.statistics);

  final AppStatistics statistics;

  @override
  List<Object?> get props => [statistics];
}

class StatisticsError extends StatisticsState {
  const StatisticsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class StatisticsCubit extends Cubit<StatisticsState> {
  StatisticsCubit(this._getStatistics) : super(const StatisticsInitial());

  final GetStatisticsUseCase _getStatistics;

  Future<void> load() async {
    if (state is! StatisticsLoaded) emit(const StatisticsLoading());
    try {
      emit(StatisticsLoaded(await _getStatistics()));
    } catch (e) {
      emit(StatisticsError(errorMessage(e)));
    }
  }
}
