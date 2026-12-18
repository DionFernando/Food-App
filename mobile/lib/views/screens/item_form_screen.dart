import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/validators.dart';
import '../../data/models/pantry_item.dart';
import '../../viewmodels/item_viewmodel.dart';

class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, this.item});

  final PantryItem? item;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _notesController;
  late final TextEditingController _expiryController;

  late String _category;
  late String _unit;
  late String _location;
  DateTime? _expiryDate;
  bool _saving = false;

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _nameController = TextEditingController(text: item?.name ?? '');
    _quantityController = TextEditingController(
      text: item == null
          ? '1'
          : (item.quantity == item.quantity.roundToDouble()
              ? item.quantity.toInt().toString()
              : item.quantity.toString()),
    );
    _notesController = TextEditingController(text: item?.notes ?? '');
    _category = item?.category ?? 'Other';
    _unit = item?.unit ?? 'pcs';
    _location = item?.location ?? 'Pantry';
    _expiryDate = item?.expiryDate;
    _expiryController = TextEditingController(
      text: _expiryDate == null ? '' : AppDateUtils.format(_expiryDate!),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _notesController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final firstDate = now.subtract(const Duration(days: 365));
    final lastDate = DateTime(now.year + 5);
    var initial = _expiryDate ?? now.add(const Duration(days: 7));
    if (initial.isBefore(firstDate)) initial = firstDate;
    if (initial.isAfter(lastDate)) initial = lastDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: 'Select expiry date',
    );
    if (picked != null) {
      setState(() {
        _expiryDate = picked;
        _expiryController.text = AppDateUtils.format(picked);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    final vm = context.read<ItemViewModel>();
    final name = _nameController.text.trim();
    final quantity = double.parse(_quantityController.text.trim());
    final notes = _notesController.text.trim();

    try {
      final PantryItem result;
      if (_isEdit) {
        result = await vm.updateItem(
          widget.item!.copyWith(
            name: name,
            category: _category,
            quantity: quantity,
            unit: _unit,
            location: _location,
            expiryDate: _expiryDate,
            notes: notes,
          ),
        );
      } else {
        result = await vm.addItem(
          name: name,
          category: _category,
          quantity: quantity,
          unit: _unit,
          location: _location,
          expiryDate: _expiryDate!,
          notes: notes,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.isPendingSync
                ? 'Saved on this device. It will sync when you are back online.'
                : (_isEdit ? 'Changes saved' : 'Item added'),
          ),
        ),
      );
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      if (e.type == ApiErrorType.conflict || e.type == ApiErrorType.notFound) {
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit item' : 'Add item')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Item name',
                  hintText: 'e.g. Fresh milk',
                  prefixIcon: Icon(Icons.shopping_basket_outlined),
                ),
                validator: Validators.name,
              ),
              const SizedBox(height: 16),
              DropdownMenu<String>(
                initialSelection: _category,
                label: const Text('Category'),
                leadingIcon: Icon(AppIcons.forCategory(_category)),
                expandedInsets: EdgeInsets.zero,
                requestFocusOnTap: false,
                onSelected: (v) {
                  if (v != null) setState(() => _category = v);
                },
                dropdownMenuEntries: AppConstants.categories
                    .map((c) => DropdownMenuEntry(
                          value: c,
                          label: c,
                          leadingIcon: Icon(AppIcons.forCategory(c)),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                        prefixIcon: Icon(Icons.scale_outlined),
                      ),
                      validator: Validators.quantity,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: DropdownMenu<String>(
                      initialSelection: _unit,
                      label: const Text('Unit'),
                      expandedInsets: EdgeInsets.zero,
                      requestFocusOnTap: false,
                      onSelected: (v) {
                        if (v != null) setState(() => _unit = v);
                      },
                      dropdownMenuEntries: AppConstants.units
                          .map((u) => DropdownMenuEntry(value: u, label: u))
                          .toList(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Stored in', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: AppConstants.locations
                    .map((l) => ButtonSegment(
                          value: l,
                          label: Text(l),
                          icon: Icon(AppIcons.forLocation(l)),
                        ))
                    .toList(),
                selected: {_location},
                onSelectionChanged: (s) => setState(() => _location = s.first),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _expiryController,
                readOnly: true,
                onTap: _pickExpiryDate,
                decoration: const InputDecoration(
                  labelText: 'Expiry date',
                  prefixIcon: Icon(Icons.event),
                  suffixIcon: Icon(Icons.arrow_drop_down),
                ),
                validator: (_) => _expiryDate == null ? 'Please choose an expiry date' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'e.g. Opened on Monday',
                  alignLabelWithHint: true,
                ),
                validator: Validators.notes,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(_isEdit ? 'Save changes' : 'Add item', style: const TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
