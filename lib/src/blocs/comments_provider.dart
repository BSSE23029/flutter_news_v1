import 'package:flutter/material.dart';
import 'comments_bloc.dart';
export 'comments_bloc.dart';

class CommentsProvider extends InheritedWidget {
  final CommentsBloc bloc;

  CommentsProvider({super.key, Widget? child})
    : bloc = CommentsBloc(),
      super(child: child!);

  @override
  bool updateShouldNotify(CommentsProvider oldWidget) => true; // false, oldWidget.someValue != this.someValue

  static CommentsBloc of(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<CommentsProvider>())!.bloc;
}
