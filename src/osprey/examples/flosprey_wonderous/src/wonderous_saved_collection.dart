// Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousSavedCollection

import 'wonderous_museum_data.dart';

String _collectionPath(String folder, String id, bool explored) =>
  '$folder/org.ospreylang.wonderous.$id${explored ? ".explored" : ""}';

String collectionFolder() => switch (env('FLOSPREY_WONDEROUS_STORE')) {
  Success(value: final path) => path,
  Error(message: _) => _nativeCollectionFolder(),
};

String _nativeCollectionFolder() => switch (env('FLOSPREY_HOST_HOME')) {
  Success(value: final home) => '$home/Library/Preferences',
  Error(message: _) => '',
};

bool _isSaved(String folder, MuseumObject item, bool explored) =>
    switch (readFile(_collectionPath(folder, item.id, explored))) {
  Success(value: final value) => value == item.id,
  Error(message: _) => false,
};

List<String> loadCollection(String folder, bool explored) => folder == '' ? [] : mapList(
  filterList(museumObjects(), (item) => item.icon != 'highlight' && _isSaved(folder, item, explored)),
  (item) => item.id);

bool saveCollectionItem(String folder, MuseumObject item, bool explored) => folder == '' || switch (
  writeFile(_collectionPath(folder, item.id, explored), item.id)) {
    Success(value: _) => true,
    Error(message: _) => false,
  };
