import 'package:bloc/bloc.dart';
import 'package:hive/hive.dart';

import 'BlockedTerm.dart';

class BlockedTermsCubit extends Cubit<List<BlockedTerm>> {
  Box blockedTermsBox;

  BlockedTermsCubit(this.blockedTermsBox) : super([]) {
    refresh();
  }

  static Map<String, dynamic> toMap(BlockedTerm term) => {
        'pattern': term.pattern,
        'regex': term.regex,
        'caseSensitive': term.caseSensitive,
      };

  static BlockedTerm? fromMap(dynamic value) {
    if (value is! Map || value['pattern'] is! String) return null;
    return BlockedTerm(
      pattern: value['pattern'],
      regex: value['regex'] == true,
      caseSensitive: value['caseSensitive'] == true,
    );
  }

  Future<void> refresh() async {
    emit([
      for (final value in blockedTermsBox.values)
        if (fromMap(value) case final term?) term,
    ]);
  }

  Future<void> _save(List<BlockedTerm> terms) async {
    emit(terms);
    await blockedTermsBox.clear();
    await blockedTermsBox.addAll(terms.map(toMap));
  }

  Future<void> add(BlockedTerm blockedTerm) => _save([...state, blockedTerm]);

  Future<void> remove(BlockedTerm blockedTerm) => _save(state.where((term) => term != blockedTerm).toList());

  Future<void> update(BlockedTerm blockedTerm, BlockedTerm replacement) =>
      _save(state.map((term) => term == blockedTerm ? replacement : term).toList());
}
