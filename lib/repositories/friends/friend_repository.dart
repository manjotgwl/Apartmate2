import 'package:opendoor/models/friends/friend.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads and writes the friend_requests table in Supabase.
class FriendRepository {
  /// The Supabase client used for every query.
  final SupabaseClient _client;

  /// Creates the repository.
  ///
  /// params:
  /// - client: the signed-in Supabase client
  FriendRepository(this._client);

  /// Loads every request and friendship the user is part of, with the
  /// other person's name, photo, and phone number.
  ///
  /// params:
  /// - currentUserId: the signed-in user's id
  /// returns: the other people, newest first
  Future<List<Friend>> fetchAll(String currentUserId) async {
    final rows = await _client
        .from('friend_requests')
        .select(
          'requester_id, addressee_id, status, '
          'requester:profiles!friend_requests_requester_id_fkey'
          '(display_name, avatar_url, phone_number), '
          'addressee:profiles!friend_requests_addressee_id_fkey'
          '(display_name, avatar_url, phone_number)',
        )
        .or('requester_id.eq.$currentUserId,addressee_id.eq.$currentUserId')
        .order('created_at', ascending: false);
    return rows.map((row) => Friend.fromRow(row, currentUserId)).toList();
  }

  /// Sends a friend request from the user to someone else.
  ///
  /// params:
  /// - userId: the person to send it to
  Future<void> sendRequest(String userId) async {
    await _client.from('friend_requests').insert({'addressee_id': userId});
  }

  /// Accepts a request someone sent the user.
  ///
  /// params:
  /// - requesterId: the person who sent it
  /// - currentUserId: the signed-in user's id
  Future<void> accept(String requesterId, String currentUserId) async {
    await _client
        .from('friend_requests')
        .update({'status': 'accepted'})
        .eq('requester_id', requesterId)
        .eq('addressee_id', currentUserId);
  }

  /// Deletes a request someone sent the user.
  ///
  /// params:
  /// - requesterId: the person who sent it
  /// - currentUserId: the signed-in user's id
  Future<void> deny(String requesterId, String currentUserId) async {
    await _client
        .from('friend_requests')
        .delete()
        .eq('requester_id', requesterId)
        .eq('addressee_id', currentUserId);
  }
}
