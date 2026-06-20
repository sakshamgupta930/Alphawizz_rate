import 'package:get/get.dart';
import '../model/rate_model.dart';
import '../services/storage_service.dart';

class RateController extends GetxController {
  final StorageService _storageService = StorageService();

  final RxList<Rate> rates = <Rate>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadRates();
  }

  // Load all rates
  Future<void> loadRates() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final loadedRates = await _storageService.loadRates();
      rates.assignAll(loadedRates);
    } catch (e) {
      errorMessage.value = 'Failed to load rates: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // Add a new rate
  Future<bool> addRate({
    required String milkType,
    required String collection,
    required double startingAmount,
    required List<Map<String, dynamic>> fatSteps,
    required List<Map<String, dynamic>> snfSteps,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final newRate = Rate(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        milkType: milkType,
        collection: collection,
        startingAmount: startingAmount,
        fatSteps: fatSteps,
        snfSteps: snfSteps,
      );

      rates.add(newRate);
      final success = await _storageService.saveRates(rates);
      if (!success) {
        rates.remove(newRate);
        errorMessage.value = 'Failed to save rate to local storage';
        return false;
      }
      return true;
    } catch (e) {
      errorMessage.value = 'Error adding rate: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Delete a rate
  Future<bool> deleteRate(String id) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final index = rates.indexWhere((r) => r.id == id);
      if (index == -1) return false;

      final removedRate = rates.removeAt(index);
      final success = await _storageService.saveRates(rates);
      if (!success) {
        // Rollback
        rates.insert(index, removedRate);
        errorMessage.value = 'Failed to save changes after deletion';
        return false;
      }
      return true;
    } catch (e) {
      errorMessage.value = 'Error deleting rate: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
