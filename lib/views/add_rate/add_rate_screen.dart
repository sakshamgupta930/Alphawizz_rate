import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controller/add_rate_controller.dart';
import '../../controller/rate_controller.dart';

class AddRateScreen extends StatelessWidget {
  const AddRateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Inject the screen-specific controller
    final AddRateController controller = Get.put(AddRateController());
    final RateController globalController = Get.find<RateController>();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    Widget buildSelectionCard({
      required String title,
      required bool isSelected,
      required VoidCallback onTap,
      required IconData icon,
    }) {
      final theme = Theme.of(context);
      return Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primary.withAlpha(38)
                  : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? theme.colorScheme.primary
                    : Colors.grey.shade300,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: theme.colorScheme.primary.withAlpha(77),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: Column(
              children: [
                Icon(
                  icon,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : Colors.grey.shade600,
                  size: 32,
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected
                        ? theme.colorScheme.primary
                        : Colors.grey.shade800,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget buildStepSection({
      required String title,
      required RxList<Map<String, dynamic>> steps,
      required TextEditingController stepController,
      required TextEditingController amountController,
      required VoidCallback onAdd,
      required Function(int) onRemove,
    }) {
      return Card(
        margin: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              // Inputs to Add step
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: stepController,
                      decoration: const InputDecoration(
                        labelText: 'Step (e.g. 2.0)',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: amountController,
                      decoration: const InputDecoration(
                        labelText: 'Amount (e.g. 2.00)',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton.filled(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Display List of added steps
              Obx(() {
                if (steps.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      'No steps added yet.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: steps.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    return Chip(
                      label: Text(
                        '${item['step']} ➔ ₹${(item['amount'] as num).toStringAsFixed(2)}',
                      ),
                      onDeleted: () => onRemove(index),
                    );
                  }).toList(),
                );
              }),
            ],
          ),
        ),
      );
    }

    Widget buildPreviewTable() {
      return Obx(() {
        if (controller.fatSteps.isEmpty || controller.snfSteps.isEmpty) {
          return const SizedBox.shrink();
        }

        final double minFat = controller.fatSteps.first['step'] as double;
        final double maxFat =
            controller.fatSteps.last['step'] as double > minFat
            ? controller.fatSteps.last['step'] as double
            : minFat + 1.0;

        final double minSnf = controller.snfSteps.first['step'] as double;
        final double maxSnf =
            controller.snfSteps.last['step'] as double > minSnf
            ? controller.snfSteps.last['step'] as double
            : minSnf + 1.0;

        final List<double> fatValues = [];
        for (double f = minFat; f <= maxFat + 0.01; f += 0.1) {
          fatValues.add(double.parse(f.toStringAsFixed(1)));
        }

        final List<double> snfValues = [];
        for (double s = minSnf; s <= maxSnf + 0.01; s += 0.1) {
          snfValues.add(double.parse(s.toStringAsFixed(1)));
        }

        const double cellWidth = 80.0;
        const double cellHeight = 40.0;
        const double firstColumnWidth = 80.0;
        const double headerHeight = 40.0;
        const int maxRowsToShow = 10;

        final theme = Theme.of(context);

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rate Matrix Preview',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                // Sticky Column & Sticky Row Table Layout
                Container(
                  height: headerHeight + (cellHeight * maxRowsToShow),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      // 1. TOP HEADER (Sticky SNF headers)
                      SizedBox(
                        height: headerHeight,
                        child: Row(
                          children: [
                            // Top-left corner cell (Sticky)
                            Container(
                              width: firstColumnWidth,
                              height: headerHeight,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withAlpha(25),
                                border: Border(
                                  right: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                  bottom: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                              ),
                              child: const Text(
                                'FAT/SNF',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            // Horizontal scrollable headers
                            Expanded(
                              child: SingleChildScrollView(
                                controller:
                                    controller.horizontalHeaderController,
                                scrollDirection: Axis.horizontal,
                                physics: const NeverScrollableScrollPhysics(),
                                child: Row(
                                  children: snfValues
                                      .map(
                                        (snf) => Container(
                                          width: cellWidth,
                                          height: headerHeight,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade100,
                                            border: Border(
                                              right: BorderSide(
                                                color: Colors.grey.shade300,
                                              ),
                                              bottom: BorderSide(
                                                color: Colors.grey.shade300,
                                              ),
                                            ),
                                          ),
                                          child: Text(
                                            snf.toStringAsFixed(1),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // 2. BODY (Sticky Left FAT column + Scrollable rates cells)
                      Expanded(
                        child: Row(
                          children: [
                            // Sticky Left FAT headers
                            SizedBox(
                              width: firstColumnWidth,
                              child: SingleChildScrollView(
                                controller: controller.verticalHeaderController,
                                scrollDirection: Axis.vertical,
                                physics: const NeverScrollableScrollPhysics(),
                                child: Column(
                                  children: fatValues
                                      .map(
                                        (fat) => Container(
                                          width: firstColumnWidth,
                                          height: cellHeight,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade50,
                                            border: Border(
                                              right: BorderSide(
                                                color: Colors.grey.shade300,
                                              ),
                                              bottom: BorderSide(
                                                color: Colors.grey.shade300,
                                              ),
                                            ),
                                          ),
                                          child: Text(
                                            fat.toStringAsFixed(1),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                            ),
                            // Scrollable Rates Data Cells
                            Expanded(
                              child: Scrollbar(
                                controller: controller.verticalBodyController,
                                thumbVisibility: true,
                                child: Scrollbar(
                                  controller:
                                      controller.horizontalBodyController,
                                  thumbVisibility: true,
                                  notificationPredicate: (notification) =>
                                      notification.depth == 1,
                                  child: SingleChildScrollView(
                                    controller:
                                        controller.verticalBodyController,
                                    scrollDirection: Axis.vertical,
                                    child: SingleChildScrollView(
                                      controller:
                                          controller.horizontalBodyController,
                                      scrollDirection: Axis.horizontal,
                                      child: Column(
                                        children: fatValues.map((fat) {
                                          return Row(
                                            children: snfValues.map((snf) {
                                              final calculated = controller
                                                  .calculateCellRate(fat, snf);
                                              return Container(
                                                width: cellWidth,
                                                height: cellHeight,
                                                alignment: Alignment.center,
                                                decoration: BoxDecoration(
                                                  border: Border(
                                                    right: BorderSide(
                                                      color:
                                                          Colors.grey.shade200,
                                                    ),
                                                    bottom: BorderSide(
                                                      color:
                                                          Colors.grey.shade200,
                                                    ),
                                                  ),
                                                ),
                                                child: Text(
                                                  calculated.toStringAsFixed(2),
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              );
                                            }).toList(),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Add Rate Chart')),
      body: Obx(() {
        if (globalController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Milk Type Selection
                const Text(
                  'Select Milk Type',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Obx(
                  () => Row(
                    children: [
                      buildSelectionCard(
                        title: 'Cow',
                        isSelected: controller.selectedMilkType.value == 'Cow',
                        onTap: () => controller.selectedMilkType.value = 'Cow',
                        icon: Icons.cruelty_free,
                      ),
                      const SizedBox(width: 16),
                      buildSelectionCard(
                        title: 'Buffalo',
                        isSelected:
                            controller.selectedMilkType.value == 'Buffalo',
                        onTap: () =>
                            controller.selectedMilkType.value = 'Buffalo',
                        icon: Icons.pets,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Collection Selection
                const Text(
                  'Select Collection Time',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Obx(
                  () => Row(
                    children: [
                      buildSelectionCard(
                        title: 'Morning',
                        isSelected:
                            controller.selectedCollection.value == 'Morning',
                        onTap: () =>
                            controller.selectedCollection.value = 'Morning',
                        icon: Icons.light_mode,
                      ),
                      const SizedBox(width: 16),
                      buildSelectionCard(
                        title: 'Evening',
                        isSelected:
                            controller.selectedCollection.value == 'Evening',
                        onTap: () =>
                            controller.selectedCollection.value = 'Evening',
                        icon: Icons.dark_mode,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Starting Amount Field
                const Text(
                  'Starting Details',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: controller.startingAmountController,
                  decoration: const InputDecoration(
                    labelText: 'Starting Amount (₹)',
                    prefixIcon: Icon(Icons.currency_rupee),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a starting amount';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Please enter a valid number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Fat Steps Section
                buildStepSection(
                  title: 'FAT Steps Config',
                  steps: controller.fatSteps,
                  stepController: controller.fatStepValController,
                  amountController: controller.fatAmountController,
                  onAdd: controller.addFatStep,
                  onRemove: controller.removeFatStep,
                ),

                // SNF Steps Section
                buildStepSection(
                  title: 'SNF Steps Config',
                  steps: controller.snfSteps,
                  stepController: controller.snfStepValController,
                  amountController: controller.snfAmountController,
                  onAdd: controller.addSnfStep,
                  onRemove: controller.removeSnfStep,
                ),

                // Matrix Preview Table
                buildPreviewTable(),

                const SizedBox(height: 32),

                // Save button
                ElevatedButton(
                  onPressed: () async {
                    final success = await controller.submitForm(formKey);
                    if (success) {
                      Get.back();
                    }
                  },
                  child: const Text('Save Rate Chart'),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
