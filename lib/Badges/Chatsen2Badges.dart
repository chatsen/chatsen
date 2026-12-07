import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_chatsen_irc/Twitch.dart' as twitch;

class Chatsen2Badges extends Cubit<Map<String, List<twitch.Badge>>> {
  Chatsen2Badges() : super({}) {
    refresh();
  }

  Future<void> refresh() async {
    try {
      final response = await http.get(Uri.parse('https://api.chatsen.app/account/badges'));
      final responseJson = json.decode(utf8.decode(response.bodyBytes));

      final badges = <String, List<twitch.Badge>>{};
      for (final badgeData in responseJson) {
        final badge = twitch.Badge(
          title: badgeData['name'],
          id: badgeData['id'],
          description: badgeData['description'],
          name: badgeData['name'],
          tag: badgeData['name'],
          mipmap: List<String>.from(badgeData['mipmap']),
        );
        for (final user in badgeData['users']) {
          badges.putIfAbsent('$user', () => []).add(badge);
        }
      }
      emit(badges);
    } catch (e) {
      print(e);
    }
  }

  List<twitch.Badge> getBadgesForUser(String id) {
    if (state.containsKey(id)) return state[id]!;
    return [];
  }
}
