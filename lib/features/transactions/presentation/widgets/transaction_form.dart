import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TransactionForm extends StatefulWidget {
  final TextEditingController amountController;
  final TextEditingController descriptionController;
  final TextEditingController merchantController;
  final TextEditingController notesController;
  final Function(String) onAmountChanged;
  final Function(String) onDescriptionChanged;
  final Function(String) onMerchantChanged;
  final Function(String) onNotesChanged;

  const TransactionForm({
    super.key,
    required this.amountController,
    required this.descriptionController,
    required this.merchantController,
    required this.notesController,
    required this.onAmountChanged,
    required this.onDescriptionChanged,
    required this.onMerchantChanged,
    required this.onNotesChanged,
  });

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final FocusNode _amountFocusNode = FocusNode();
  final FocusNode _descriptionFocusNode = FocusNode();
  final FocusNode _merchantFocusNode = FocusNode();
  final FocusNode _notesFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _setupFocusListeners();
  }

  void _setupFocusListeners() {
    _amountFocusNode.addListener(() {
      if (_amountFocusNode.hasFocus) {
        // Select all text when focused
        widget.amountController.selection = TextSelection(
          baseOffset: 0,
          extentOffset: widget.amountController.text.length,
        );
      }
    });
  }

  @override
  void dispose() {
    _amountFocusNode.dispose();
    _descriptionFocusNode.dispose();
    _merchantFocusNode.dispose();
    _notesFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Amount Input
        TextFormField(
          controller: widget.amountController,
          focusNode: _amountFocusNode,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            LengthLimitingTextInputFormatter(10),
          ],
          decoration: InputDecoration(
            labelText: 'Amount',
            hintText: '0.00',
            prefixText: '\$ ',
            prefixIcon: const Icon(Icons.attach_money),
            suffixIcon: widget.amountController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      widget.amountController.clear();
                      widget.onAmountChanged('');
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: theme.colorScheme.primary,
                width: 2,
              ),
            ),
          ),
          onChanged: widget.onAmountChanged,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter an amount';
            }
            final amount = double.tryParse(value);
            if (amount == null || amount <= 0) {
              return 'Please enter a valid amount';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Description Input
        TextFormField(
          controller: widget.descriptionController,
          focusNode: _descriptionFocusNode,
          decoration: InputDecoration(
            labelText: 'Description',
            hintText: 'Enter transaction description',
            prefixIcon: const Icon(Icons.description),
            suffixIcon: widget.descriptionController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      widget.descriptionController.clear();
                      widget.onDescriptionChanged('');
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: theme.colorScheme.primary,
                width: 2,
              ),
            ),
          ),
          onChanged: widget.onDescriptionChanged,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter a description';
            }
            if (value.length < 3) {
              return 'Description must be at least 3 characters';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Merchant Input
        TextFormField(
          controller: widget.merchantController,
          focusNode: _merchantFocusNode,
          decoration: InputDecoration(
            labelText: 'Merchant (Optional)',
            hintText: 'Enter merchant name',
            prefixIcon: const Icon(Icons.store),
            suffixIcon: widget.merchantController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      widget.merchantController.clear();
                      widget.onMerchantChanged('');
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: theme.colorScheme.primary,
                width: 2,
              ),
            ),
          ),
          onChanged: widget.onMerchantChanged,
        ),
        const SizedBox(height: 16),

        // Notes Input
        TextFormField(
          controller: widget.notesController,
          focusNode: _notesFocusNode,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'Notes (Optional)',
            hintText: 'Add any additional notes',
            prefixIcon: const Icon(Icons.note),
            suffixIcon: widget.notesController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      widget.notesController.clear();
                      widget.onNotesChanged('');
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: theme.colorScheme.primary,
                width: 2,
              ),
            ),
            alignLabelWithHint: true,
          ),
          onChanged: widget.onNotesChanged,
        ),
      ],
    );
  }
}
