import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clean_starter/features/queue/domain/entities/queue_entry_entity.dart';
import 'package:flutter_clean_starter/features/queue/presentation/bloc/queue_bloc.dart';
import 'package:flutter_clean_starter/features/queue/presentation/bloc/queue_event.dart';
import 'package:flutter_clean_starter/features/queue/presentation/bloc/queue_state.dart';

class HostView extends StatelessWidget {
  const HostView({super.key, required this.state});

  final QueueState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final room = state.room!;
    final waiting = state.entries
        .where((e) => e.status == EntryStatus.waiting)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text('Share this code', style: theme.textTheme.labelLarge),
                SelectableText(room.code, style: theme.textTheme.displaySmall),
                SwitchListTile(
                  title: Text(room.opened ? 'Queue is open' : 'Queue is closed'),
                  value: room.opened,
                  onChanged: (v) =>
                      context.read<QueueBloc>().add(QueueSetOpen(isopen: v)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: waiting.isEmpty
              ? null
              : () => context.read<QueueBloc>().add(const QueueCallNext()),
          child: const Text('Call next'),
        ),
        const SizedBox(height: 12),
        if (waiting.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: Text('Nobody is waiting')),
          )
        else
          for (final e in waiting)
            ListTile(
              leading: CircleAvatar(child: Text('${e.ticketnum}')),
              title: Text(
                (e.displayname == null || e.displayname!.isEmpty)
                    ? 'Ticket #${e.ticketnum}'
                    : e.displayname!,
              ),
            ),
      ],
    );
  }
}