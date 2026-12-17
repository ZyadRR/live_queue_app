import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clean_starter/features/queue/domain/entities/queue_entry_entity.dart';
import 'package:flutter_clean_starter/features/queue/presentation/bloc/queue_bloc.dart';
import 'package:flutter_clean_starter/features/queue/presentation/bloc/queue_event.dart';
import 'package:flutter_clean_starter/features/queue/presentation/bloc/queue_state.dart';

class StudentView extends StatelessWidget {
  const StudentView({super.key, required this.state});

  final QueueState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final room = state.room!;
    final mine = state.getentry;
    final bloc = context.read<QueueBloc>();

    Widget content;
    if (mine == null) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(room.opened ? 'Join the line' : 'This queue is closed'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: room.opened ? () => bloc.add(const QueueRequestJoin()) : null,
            child: const Text('Join'),
          ),
        ],
      );
    } else if (mine.status == EntryStatus.called) {
      content = Text("It's your turn!", style: theme.textTheme.headlineMedium);
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('You are', style: theme.textTheme.titleMedium),
          Text('#${state.position}', style: theme.textTheme.displayLarge),
          Text('Your ticket: ${mine.ticketnum}'),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => bloc.add(const QueueLeaveRequest()),
            child: const Text('Leave the line'),
          ),
        ],
      );
    }

    return Center(child: content);
  }
}