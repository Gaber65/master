
import 'package:squeak/features/layout/domain/entites/post/notification_post_entity.dart';

class DataContainer {
  // Private constructor
  DataContainer._privateConstructor();

  // Singleton instance
  static final DataContainer _instance = DataContainer._privateConstructor();

  // Factory constructor to return the singleton instance
  factory DataContainer() {
    return _instance;
  }

  // Data that needs to be shared
  dynamic _sharedData;

  // Method to update the data
  void updateData(dynamic newData) {
    _sharedData = newData;
  }

  // Method to get the data
  dynamic getData() {
    return _sharedData;
  }

  // Method to clear the data
  void clearData() {
    _sharedData = null;
  }
}