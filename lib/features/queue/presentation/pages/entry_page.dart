import 'package:material_ui/material_ui.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clean_starter/core/di/injection_container.dart';
import 'package:flutter_clean_starter/features/queue/presentation/cubit/entry_cubit.dart';
import 'package:flutter_clean_starter/features/queue/presentation/pages/room.dart';

class EntryPage extends StatefulWidget {
  const EntryPage({super.key, required this.uid});

  final String uid;

  @override
  State<EntryPage> createState() => _EntryPageState();
}

class _EntryPageState extends State<EntryPage> {
  final _title = TextEditingController();
  final _code = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<EntryCubit>(),
      child: BlocConsumer<EntryCubit, EntryState>(
        listener: (context, state) {
          if (state.status == EntryStatus2.error) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message ?? 'Error')));
          }
          if (state.status == EntryStatus2.ready) {
            final cubit = context.read<EntryCubit>();
            Navigator.of(context)
                .push(MaterialPageRoute(
                  builder: (_) => RoomPage(code: state.code, uid: widget.uid),
                ))
                .then((_) => cubit.reset());
          }
        },
        builder: (context, state) {
          final busy = state.status == EntryStatus2.loading;
          final cubit = context.read<EntryCubit>();

          return Scaffold(
            appBar: AppBar(title: const Text('Office Hours Queue')),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  shrinkWrap: true,
                  children: [
                    Text('Host a queue', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _title,
                      decoration: const InputDecoration(labelText: 'Queue title'),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: busy
                          ? null
                          : () => cubit.create(hostUid: widget.uid, title: _title.text),
                      child: const Text('Create queue'),
                    ),
                    const SizedBox(height: 32),
                    Text('Join a queue', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _code,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(labelText: 'Queue code'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: busy ? null : () => cubit.join(_code.text),
                      child: const Text('Join'),
                    ),
                    if (busy)
                      const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}