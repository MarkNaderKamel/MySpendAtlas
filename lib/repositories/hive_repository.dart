import 'package:hive_flutter/hive_flutter.dart';

class HiveRepository<T extends HiveObject> {
  final Box<T> box;

  HiveRepository(this.box);

  List<T> getAll() {
    return box.values.toList();
  }

  T? get(String id) {
    // Hive uses dynamic keys, but we can search or use the key if we set it as the ID.
    // For simplicity, we assume we might filter by ID or use the key directly if managed.
    // Here we'll just return based on custom ID logic if needed, or key.
    // Since we extended HiveObject, objects have a 'key'.
    try {
      return box.values.firstWhere((element) => (element as dynamic).id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> add(T item) async {
    await box.add(item);
  }

  Future<void> update(T item) async {
    try {
      // Find the existing item in the box by matching ID
      final existingItem = box.values.cast<T?>().firstWhere(
        (element) {
          try {
            return (element as dynamic).id == (item as dynamic).id;
          } catch (e) {
            return false;
          }
        },
        orElse: () => null,
      );

      if (existingItem != null) {
        // If found, replace the existing item at its key with the new item
        await box.put(existingItem.key, item);
      } else {
        // If not found, add it as new
        await box.add(item);
      }
    } catch (e) {
      // Fallback: try saving directly if ID lookup fails
      await item.save();
    }
  }

  Future<void> delete(T item) async {
    try {
      // 1. Try direct delete if connected to a box
      if (item.isInBox) {
        await item.delete();
        return;
      }
      
      // 2. Try to find the item in the box by its dynamic ID property
      // This is common if the item passed is a copy (e.g. from copyWith or list regeneration)
      final itemId = (item as dynamic).id;
      if (itemId != null) {
        final keyToDelete = box.keys.firstWhere((k) {
          final val = box.get(k);
          return val != null && (val as dynamic).id == itemId;
        }, orElse: () => null);

        if (keyToDelete != null) {
          await box.delete(keyToDelete);
          return;
        }
      }

      // 3. Fallback: If no ID or not found, try to match by equality if equatable
      final keyByEquality = box.keys.firstWhere((k) {
        return box.get(k) == item;
      }, orElse: () => null);

      if (keyByEquality != null) {
        await box.delete(keyByEquality);
        return;
      }
      
    } catch (e) {
      // Last resort: just try to delete if it claims to be an object
      try {
        await box.delete(item.key);
      } catch (_) {}
    }
  }
  
  Future<void> clear() async {
      await box.clear();
  }
}
