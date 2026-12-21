// Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousSavedCollection

import 'wonderous_museum_data.dart';

String _collectionPath(String folder, String id) => '$folder/org.ospreylang.wonderous.$id';

String collectionFolder() => switch (env('FLOSPREY_WONDEROUS_STORE')) {
  Success(value: final path) => path,
  Error(message: _) => _nativeCollectionFolder(),
};

String _nativeCollectionFolder() => switch (env('FLOSPREY_HOST_HOME')) {
  Success(value: final home) => '$home/Library/Preferences',
  Error(message: _) => '',
};

bool _isSaved(String folder, MuseumObject item) => switch (readFile(_collectionPath(folder, item.id))) {
  Success(value: final value) => value == item.id,
  Error(message: _) => false,
};

List<String> loadCollection(String folder) => folder == '' ? [] : mapList(
  filterList(museumObjects(), (item) => item.icon != 'highlight' && _isSaved(folder, item)),
  (item) => item.id);

bool saveDiscovery(String folder, MuseumObject item) => folder == '' || switch (
  writeFile(_collectionPath(folder, item.id), item.id)) {
    Success(value: _) => true,
    Error(message: _) => false,
  };
