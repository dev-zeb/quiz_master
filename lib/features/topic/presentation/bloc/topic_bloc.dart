import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_master/features/topic/domain/repositories/topic_repository.dart';
import 'package:quiz_master/features/topic/presentation/bloc/topic_event.dart';
import 'package:quiz_master/features/topic/presentation/bloc/topic_state.dart';

class TopicBloc extends Bloc<TopicEvent, TopicState> {
  TopicBloc({required TopicRepository topicRepository})
    : _repo = topicRepository,
      super(TopicState.initial()) {
    on<TopicBootstrapped>(_onBootstrapped);
    on<TopicReloadRequested>(_onReload);
    on<ChapterStatusChanged>(_onTopicStatusChanged);
  }

  final TopicRepository _repo;

  Future<void> _onBootstrapped(
    TopicBootstrapped event,
    Emitter<TopicState> emit,
  ) async {
    await _loadTopics(emit);
  }

  Future<void> _onReload(
    TopicReloadRequested event,
    Emitter<TopicState> emit,
  ) async {
    await _loadTopics(emit);
  }

  Future<void> _onTopicStatusChanged(
    ChapterStatusChanged event,
    Emitter<TopicState> emit,
  ) async {
    try {
      await _repo.updateChapterStatus(
        topicId: event.topicId,
        chapterId: event.chapterId,
        status: event.status,
      );
      await _loadTopics(emit);
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e));
    }
  }

  Future<void> _loadTopics(Emitter<TopicState> emit) async {
    try {
      emit(
        state.copyWith(
          isLoading: false,
          topics: _repo.getTopics(),
          error: null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e));
    }
  }
}
