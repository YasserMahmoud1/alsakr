import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:alsaqr/features/my_files/data/api/my_files_consts.dart';
import 'package:alsaqr/features/my_files/data/models/collection_model/collection_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyFilesService {
  final SupabaseClient _supabase;

  MyFilesService(this._supabase);

  Future<List<CollectionModel>> getUserCollections() async {
    final response = await _supabase.rpc(MyFilesConsts.getUserCollections);
    return (response as List).map((e) => CollectionModel.fromJson(e)).toList();
  }

  Future<Uint8List> exportCollectionExcel(String collectionId) async {
    try {
      final session = _supabase.auth.currentSession;
      if (session == null) throw Exception('No session');

      final supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
      if (supabaseUrl.isEmpty) throw Exception('Supabase URL not found');

      final functionUrl =
          '$supabaseUrl/functions/v1/${MyFilesConsts.getExcelFileToShare}';

      final response = await http.post(
        Uri.parse(functionUrl),
        headers: {
          'Authorization': 'Bearer ${session.accessToken}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'collection_id': collectionId}),
      );

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        debugPrint(response.body);
        throw Exception(
          'Function returned ${response.statusCode}: ${response.body}',
        );
      }
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }
}
