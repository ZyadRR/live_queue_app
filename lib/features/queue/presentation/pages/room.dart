import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clean_starter/core/di/injection_container.dart';
import 'package:flutter_clean_starter/features/queue/presentation/bloc/queue_bloc.dart';
import 'package:flutter_clean_starter/features/queue/presentation/bloc/queue_event.dart';
import 'package:flutter_clean_starter/features/queue/presentation/bloc/queue_state.dart';
import 'package:flutter_clean_starter/features/queue/presentation/pages/host.dart';
import 'package:flutter_clean_starter/features/queue/presentation/pages/student.dart';

class RoomPage extends StatelessWidget {
  const RoomPage({super.key, required this.code, required this.uid});

  final String code;
  final String uid;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<QueueBloc>()
        ..add(QueueRoomStarted(code: code, currentuid: uid)),
      child: const _RoomView(),
    );
  }
}

class _RoomView extends StatelessWidget {
  const _RoomView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<QueueBloc, QueueState>(
    
      listenWhen: (prev, curr) =>
          curr.feedback != null && curr.feedback != prev.feedback,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(state.feedback!.msg)));
      },
      child: Scaffold(
        appBar: AppBar(
          title: BlocBuilder<QueueBloc, QueueState>(
            builder: (_, state) => Text(state.room?.title ?? 'Queue'),
          ),
        ),
        body: BlocBuilder<QueueBloc, QueueState>(
          builder: (context, state) {
            if (state.status == QueueViewStatus.error) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.errormsg ?? 'Something went wrong'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context.read<QueueBloc>().add(
                            QueueRoomStarted(
                              code: state.code,
                              currentuid: state.uid,
                            ),
                          ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            if (state.status == QueueViewStatus.loading || state.room == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return state.ishost
                ? HostView(state: state)
                : StudentView(state: state);
          },
        ),
      ),
    );
  }
}