import 'package:rxdart/rxdart.dart';
import '../models/item_model.dart';
import '../resources/repository.dart';
import 'dart:async';

// rxdart

// Convenience: It combines the Stream and Sink into a single object, which can be slightly cleaner.
// Consistency: It fits into the broader Rx ecosystem of Subjects.
// Operators: The stream you get from it has all the extra RxDart extension methods (like debounceTime, switchMap, etc.) available directly.

class CommentsBloc {
  final _repository = Repository();
  final _commentsFetcher = PublishSubject<int>();
  final _commentsOutput = BehaviorSubject<Map<int, Future<ItemModel?>>>();

  // stream getter
  Stream<Map<int, Future<ItemModel?>>> get itemWithComments =>
      _commentsOutput.stream;

  // sink getter
  Function(int) get fetchItemWithComments => _commentsFetcher.sink.add;

  CommentsBloc() {
    _commentsFetcher.stream
        .transform(_commentsTransformer())
        .pipe(_commentsOutput);
  }

  _commentsTransformer() {
    return ScanStreamTransformer<int, Map<int, Future<ItemModel?>>>(
      // ScanStreamTransformer<S, T>
      (cache, int id, int index) {
        // print(index);
        cache[id] = _repository.fetchItem(id);
        cache[id]?.then((ItemModel? item) {
          for (var kidId in item!.kids!) {
            fetchItemWithComments(kidId);
          }
        });
        return cache;
      },
      <int, Future<ItemModel?>>{}, // flat cache
    );
  }

  dispose() {
    _commentsFetcher.close();
    _commentsOutput.close();
  }
}
