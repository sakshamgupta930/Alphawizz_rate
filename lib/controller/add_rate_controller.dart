import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/app_snackbar.dart';
import 'rate_controller.dart';

class AddRateController extends GetxController {
  final RateController _rateController = Get.find<RateController>();

  // Text Editing Controllers
  final TextEditingController startingAmountController = TextEditingController();
  final TextEditingController fatStepValController = TextEditingController();
  final TextEditingController fatAmountController = TextEditingController();
  final TextEditingController snfStepValController = TextEditingController();
  final TextEditingController snfAmountController = TextEditingController();

  // Scroll Controllers for Table Synchronization
  final ScrollController horizontalHeaderController = ScrollController();
  final ScrollController horizontalBodyController = ScrollController();
  final ScrollController verticalHeaderController = ScrollController();
  final ScrollController verticalBodyController = ScrollController();

  // Reactive variables
  final RxString selectedMilkType = 'Cow'.obs;
  final RxString selectedCollection = 'Morning'.obs;
  final RxList<Map<String, dynamic>> fatSteps = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> snfSteps = <Map<String, dynamic>>[].obs;
  final RxDouble startingAmount = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    startingAmountController.addListener(() {
      final val = double.tryParse(startingAmountController.text);
      if (val != null) {
        startingAmount.value = val;
      } else {
        startingAmount.value = 0.0;
      }
    });

    // Synchronize horizontal scrolling
    horizontalBodyController.addListener(() {
      if (horizontalHeaderController.hasClients) {
        horizontalHeaderController.jumpTo(horizontalBodyController.offset);
      }
    });

    // Synchronize vertical scrolling
    verticalBodyController.addListener(() {
      if (verticalHeaderController.hasClients) {
        verticalHeaderController.jumpTo(verticalBodyController.offset);
      }
    });
  }

  @override
  void onClose() {
    startingAmountController.dispose();
    fatStepValController.dispose();
    fatAmountController.dispose();
    snfStepValController.dispose();
    snfAmountController.dispose();
    horizontalHeaderController.dispose();
    horizontalBodyController.dispose();
    verticalHeaderController.dispose();
    verticalBodyController.dispose();
    super.onClose();
  }

  void addFatStep() {
    final step = double.tryParse(fatStepValController.text);
    final amt = double.tryParse(fatAmountController.text);
    if (step != null && amt != null) {
      fatSteps.add({'step': step, 'amount': amt});
      fatStepValController.clear();
      fatAmountController.clear();
      _sortSteps(fatSteps);
    } else {
      AppSnackbar.showWarning(
        title: 'Invalid Step',
        message: 'Please enter valid numbers for both Step and Amount',
      );
    }
  }

  void addSnfStep() {
    final step = double.tryParse(snfStepValController.text);
    final amt = double.tryParse(snfAmountController.text);
    if (step != null && amt != null) {
      snfSteps.add({'step': step, 'amount': amt});
      snfStepValController.clear();
      snfAmountController.clear();
      _sortSteps(snfSteps);
    } else {
      AppSnackbar.showWarning(
        title: 'Invalid Step',
        message: 'Please enter valid numbers for both Step and Amount',
      );
    }
  }

  void removeFatStep(int index) {
    fatSteps.removeAt(index);
  }

  void removeSnfStep(int index) {
    snfSteps.removeAt(index);
  }

  void _sortSteps(RxList<Map<String, dynamic>> steps) {
    steps.sort((a, b) => (a['step'] as num).compareTo(b['step'] as num));
  }

  // Calculate rate for a specific FAT and SNF based on configuration
  double calculateCellRate(double fat, double snf) {
    double rate = startingAmount.value;

    if (fatSteps.isEmpty || snfSteps.isEmpty) {
      return rate;
    }

    // 1. FAT Calculation
    double baseFat = fatSteps.first['step'] as double;
    double fatAddition = 0.0;
    if (fat > baseFat) {
      int numSteps = ((fat - baseFat) / 0.1).round();
      for (int i = 0; i < numSteps; i++) {
        double currentFat = double.parse((baseFat + (i * 0.1)).toStringAsFixed(1));
        double stepAmount = 0.0;
        for (var rule in fatSteps) {
          if ((rule['step'] as num) <= currentFat) {
            stepAmount = (rule['amount'] as num).toDouble();
          }
        }
        fatAddition += stepAmount;
      }
    }

    // 2. SNF Calculation
    double baseSnf = snfSteps.first['step'] as double;
    double snfAddition = 0.0;
    if (snf > baseSnf) {
      int numSteps = ((snf - baseSnf) / 0.1).round();
      for (int i = 0; i < numSteps; i++) {
        double currentSnf = double.parse((baseSnf + (i * 0.1)).toStringAsFixed(1));
        double stepAmount = 0.0;
        for (var rule in snfSteps) {
          if ((rule['step'] as num) <= currentSnf) {
            stepAmount = (rule['amount'] as num).toDouble();
          }
        }
        snfAddition += stepAmount;
      }
    }

    return rate + fatAddition + snfAddition;
  }

  Future<bool> submitForm(GlobalKey<FormState> formKey) async {
    if (formKey.currentState!.validate()) {
      if (fatSteps.isEmpty || snfSteps.isEmpty) {
        AppSnackbar.showError(
          title: 'Missing Steps',
          message: 'Please add at least one FAT and SNF step to generate matrix',
        );
        return false;
      }

      final success = await _rateController.addRate(
        milkType: selectedMilkType.value,
        collection: selectedCollection.value,
        startingAmount: startingAmount.value,
        fatSteps: List<Map<String, dynamic>>.from(fatSteps),
        snfSteps: List<Map<String, dynamic>>.from(snfSteps),
      );

      if (success) {
        return true;
      } else {
        AppSnackbar.showError(
          title: 'Error',
          message: _rateController.errorMessage.value ?? 'Error saving rate chart',
        );
        return false;
      }
    }
    return false;
  }
}
