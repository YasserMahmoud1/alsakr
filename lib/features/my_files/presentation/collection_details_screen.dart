import 'package:alsaqr/features/manage_plates/presentation/manage_plates.dart';
import 'package:alsaqr/features/my_files/data/models/collection_model/collection_model.dart';
import 'package:flutter/material.dart';

class CollectionDetailsScreen extends StatelessWidget {
  const CollectionDetailsScreen({super.key, required this.collection});
  final CollectionModel collection;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(collection.name),
      ),
      body:ManagePlates(collectionId: collection.id,),
    );
  }
}