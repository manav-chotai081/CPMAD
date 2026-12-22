import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/admin_state.dart';
import '../../services/cloudinary_service.dart';
import '../../services/shop_state.dart';

class AdminProductsPage extends StatelessWidget {
  const AdminProductsPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  Widget _buildImageUploader({
    required BuildContext context,
    required TextEditingController imageUrlCtrl,
    required bool uploading,
    required String? uploadError,
    required void Function(bool, [String?]) setUploadState,
    required VoidCallback refreshDialog,
  }) {
    final currentUrl = imageUrlCtrl.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: imageUrlCtrl,
          decoration: const InputDecoration(
            labelText: 'Product Image URL (Cloudinary)',
            hintText: 'Upload or paste https://...',
          ),
          onChanged: (_) => refreshDialog(),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: uploading
              ? null
              : () async {
                  setUploadState(true, null);
                  try {
                    final picked = await ImagePicker().pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 85,
                    );
                    if (picked == null) {
                      setUploadState(false, null);
                      return;
                    }
                    final url = await CloudinaryService.uploadProductImage(
                      picked,
                    );
                    imageUrlCtrl.text = url;
                    setUploadState(false, null);
                    refreshDialog();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Image uploaded to Cloudinary'),
                        backgroundColor: navyBlue,
                      ),
                    );
                  } catch (e) {
                    setUploadState(false, 'Upload failed: $e');
                  }
                },
          icon: uploading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.cloud_upload_outlined),
          label: Text(
            uploading ? 'Uploading to Cloudinary...' : 'Upload Image',
          ),
        ),
        if (uploadError != null && uploadError.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            uploadError,
            style: TextStyle(color: Colors.red.shade700, fontSize: 12),
          ),
        ],
        if (currentUrl.isNotEmpty) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              currentUrl,
              height: 90,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ],
      ],
    );
  }

  void _showAddProductDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final skuCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: '20');
    final descCtrl = TextEditingController();
    final imageUrlCtrl = TextEditingController();
    final categories = appCategories.value.isNotEmpty
        ? appCategories.value
        : const ['Wires & Cables', 'Switches', 'Lighting'];
    String category = categories.first;
    bool saving = false;
    bool uploading = false;
    String? uploadError;

    showDialog(
      context: context,
      builder: (dlgCtx) => StatefulBuilder(
        builder: (dlgCtx, setDlgState) => AlertDialog(
          title: const Text(
            'Add Product',
            style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Product Name *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Product name is required'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: skuCtrl,
                    decoration: const InputDecoration(labelText: 'SKU *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'SKU is required'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  ValueListenableBuilder<List<String>>(
                    valueListenable: appCategories,
                    builder: (context, cats, _) {
                      final list = cats.isNotEmpty
                          ? cats
                          : const ['Wires & Cables', 'Switches', 'Lighting'];
                      final selectedCat = list.contains(category)
                          ? category
                          : list.first;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedCat,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Category *',
                              ),
                              items: list
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setDlgState(() => category = v);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 6),
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: IconButton(
                              tooltip: 'Add Category',
                              icon: const Icon(
                                Icons.add_circle_outline,
                                color: navyBlue,
                              ),
                              onPressed: () async {
                                final catCtrl = TextEditingController();
                                final added = await showDialog<String>(
                                  context: dlgCtx,
                                  builder: (catDlgCtx) => AlertDialog(
                                    title: const Text('Add New Category'),
                                    content: TextField(
                                      controller: catCtrl,
                                      autofocus: true,
                                      decoration: const InputDecoration(
                                        labelText: 'Category Name *',
                                        hintText: 'e.g., Smart Home',
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(catDlgCtx),
                                        child: const Text('Cancel'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () async {
                                          final name = catCtrl.text.trim();
                                          if (name.isEmpty) return;
                                          final err = await addAppCategory(
                                            name,
                                          );
                                          if (!context.mounted ||
                                              !catDlgCtx.mounted) {
                                            return;
                                          }
                                          if (err != null) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(err),
                                                backgroundColor:
                                                    Colors.red.shade700,
                                              ),
                                            );
                                            return;
                                          }
                                          Navigator.pop(catDlgCtx, name);
                                        },
                                        child: const Text('Add'),
                                      ),
                                    ],
                                  ),
                                );
                                if (added != null && added.isNotEmpty) {
                                  setDlgState(() => category = added);
                                }
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price (₹) *'),
                    validator: (v) {
                      final parsed = int.tryParse((v ?? '').trim());
                      if (parsed == null || parsed <= 0) {
                        return 'Enter a valid price greater than 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: stockCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Initial Stock *'),
                    validator: (v) {
                      final parsed = int.tryParse((v ?? '').trim());
                      if (parsed == null || parsed < 0) {
                        return 'Enter a valid non-negative stock';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration:
                        const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 10),
                  _buildImageUploader(
                    context: context,
                    imageUrlCtrl: imageUrlCtrl,
                    uploading: uploading,
                    uploadError: uploadError,
                    setUploadState: (v, [err]) => setDlgState(() {
                      uploading = v;
                      uploadError = err;
                    }),
                    refreshDialog: () => setDlgState(() {}),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dlgCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () {
                      if (!formKey.currentState!.validate()) return;
                      setDlgState(() => saving = true);
                      final priceVal = int.parse(priceCtrl.text.trim());
                      final stockVal = int.parse(stockCtrl.text.trim());
                      final imgUrl = imageUrlCtrl.text.trim();
                      final p = Product(
                        id: 'prod_${DateTime.now().millisecondsSinceEpoch}',
                        title: titleCtrl.text.trim(),
                        category: category,
                        sku: skuCtrl.text.trim(),
                        imageUrl: imgUrl,
                        images: imgUrl.isNotEmpty ? [imgUrl] : const [],
                        rating: 4.5,
                        reviews: '0',
                        boughtText: 'New arrival',
                        price: '₹$priceVal',
                        mrp: '₹$priceVal',
                        discount: '0%',
                        deliveryText: 'FREE delivery Tomorrow',
                        description: descCtrl.text.trim().isEmpty
                            ? 'Added via Jalaram Admin Panel.'
                            : descCtrl.text.trim(),
                        stockQty: stockVal,
                      );
                      final error = adminSaveProduct(p);
                      if (!context.mounted) return;
                      if (error != null) {
                        setDlgState(() => saving = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(error),
                            backgroundColor: Colors.red.shade700,
                          ),
                        );
                        return;
                      }
                      Navigator.pop(dlgCtx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Product saved successfully'),
                          backgroundColor: navyBlue,
                        ),
                      );
                    },
              child: Text(saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProductDialog(BuildContext context, Product product) {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController(text: product.title);
    final skuCtrl = TextEditingController(text: product.sku);
    final priceCtrl = TextEditingController(
      text: product.numericPrice.toString(),
    );
    final stockCtrl = TextEditingController(text: product.stockQty.toString());
    final imageUrlCtrl = TextEditingController(text: product.imageUrl);
    bool uploading = false;
    String? uploadError;
    showDialog(
      context: context,
      builder: (dlgCtx) => StatefulBuilder(
        builder: (dlgCtx, setDlgState) => AlertDialog(
          title: const Text('Edit Product', style: TextStyle(color: navyBlue)),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Product Name *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Product name is required'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: skuCtrl,
                    decoration: const InputDecoration(labelText: 'SKU *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'SKU is required'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price (₹) *'),
                    validator: (v) {
                      final parsed = int.tryParse((v ?? '').trim());
                      if (parsed == null || parsed <= 0) {
                        return 'Enter a valid price > 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: stockCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Stock *'),
                    validator: (v) {
                      final parsed = int.tryParse((v ?? '').trim());
                      if (parsed == null || parsed < 0) {
                        return 'Enter a non-negative stock';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  _buildImageUploader(
                    context: context,
                    imageUrlCtrl: imageUrlCtrl,
                    uploading: uploading,
                    uploadError: uploadError,
                    setUploadState: (v, [err]) => setDlgState(() {
                      uploading = v;
                      uploadError = err;
                    }),
                    refreshDialog: () => setDlgState(() {}),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dlgCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final imgUrl = imageUrlCtrl.text.trim();
                final updated = product.copyWith(
                  title: titleCtrl.text.trim(),
                  sku: skuCtrl.text.trim(),
                  imageUrl: imgUrl,
                  images: imgUrl.isNotEmpty ? [imgUrl] : const [],
                  price: '₹${int.parse(priceCtrl.text.trim())}',
                  mrp: product.mrp,
                  stockQty: int.parse(stockCtrl.text.trim()),
                );
                final error = adminSaveProduct(updated);
                if (error != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(error),
                      backgroundColor: Colors.red.shade700,
                    ),
                  );
                  return;
                }
                Navigator.pop(dlgCtx);
              },
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Products',
                  style: TextStyle(
                    color: navyBlue,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('Manage catalogue pricing and stock levels.'),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddProductDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Product'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ValueListenableBuilder<List<Product>>(
            valueListenable: catalogProducts,
            builder: (context, products, _) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
                ),
                child: ListView.separated(
                  itemCount: products.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    color: navyBlue.withValues(alpha: 0.1),
                  ),
                  itemBuilder: (context, index) {
                    final p = products[index];
                    final actions = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit',
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: navyBlue,
                          ),
                          onPressed: () => _showEditProductDialog(context, p),
                        ),
                        IconButton(
                          tooltip: 'Decrease stock',
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            color: navyBlue,
                          ),
                          onPressed: () => adminAdjustStock(
                            productId: p.id,
                            delta: -1,
                            reason: 'Admin adjustment',
                          ),
                        ),
                        IconButton(
                          tooltip: 'Increase stock',
                          icon: const Icon(
                            Icons.add_circle_outline,
                            color: navyBlue,
                          ),
                          onPressed: () => adminAdjustStock(
                            productId: p.id,
                            delta: 5,
                            reason: 'Restock +5',
                          ),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'archive') {
                              adminArchiveProduct(
                                p.id,
                                archived: !p.archived,
                              );
                            } else if (value == 'delete') {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text('Delete Product'),
                                  content: const Text(
                                    'Delete this product permanently?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                final error = await adminDeleteProduct(p.id);
                                if (context.mounted && error != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(error)),
                                  );
                                }
                              }
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'archive',
                              child: Text(p.archived ? 'Restore' : 'Archive'),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                          ],
                        ),
                      ],
                    );

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final isNarrow = constraints.maxWidth < 520;
                        final details = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.title,
                              style: const TextStyle(
                                color: navyBlue,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'SKU: ${p.sku} • ${p.category} • ${p.price} • Stock: ${p.stockQty}',
                              style: TextStyle(
                                color: navyBlue.withValues(alpha: 0.72),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        );
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: isNarrow
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    details,
                                    const SizedBox(height: 6),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: actions,
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    Expanded(child: details),
                                    const SizedBox(width: 12),
                                    actions,
                                  ],
                                ),
                        );
                      },
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
