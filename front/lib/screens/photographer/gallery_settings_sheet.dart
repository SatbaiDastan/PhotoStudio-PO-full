import 'package:flutter/material.dart';
import '../../models/gallery_model.dart';
import '../../services/gallery_service.dart';

class GallerySettingsSheet extends StatefulWidget {
  final GalleryModel gallery;
  final Function(GalleryModel) onUpdated;

  const GallerySettingsSheet({
    Key? key,
    required this.gallery,
    required this.onUpdated,
  }) : super(key: key);

  @override
  State<GallerySettingsSheet> createState() => _GallerySettingsSheetState();
}

class _GallerySettingsSheetState extends State<GallerySettingsSheet> {
  final _galleryService = GalleryService();
  bool _isLoading = false;

  late String _desktopStyle;
  late String _mobileStyle;
  late String _photoSpacing;
  late String _typography;
  late String _colorScheme;
  late String _titleSize;
  late String _desktopLayout;
  late String _mobileLayout;
  late String _menuIconsStyle;

  @override
  void initState() {
    super.initState();
    _desktopStyle = widget.gallery.coverStyleDesktop;
    _mobileStyle = widget.gallery.coverStyleMobile;
    _photoSpacing = widget.gallery.photoSpacing;
    _typography = widget.gallery.typography;
    _colorScheme = widget.gallery.colorScheme;
    _titleSize = widget.gallery.titleSize;
    _desktopLayout = widget.gallery.desktopLayout;
    _mobileLayout = widget.gallery.mobileLayout;
    _menuIconsStyle = widget.gallery.menuIconsStyle;
  }

  Future<void> _saveSettings() async {
    setState(() => _isLoading = true);
    try {
      final updatedGallery = await _galleryService.updateGallery(
        widget.gallery.id,
        coverStyleDesktop: _desktopStyle,
        coverStyleMobile: _mobileStyle,
        photoSpacing: _photoSpacing,
        typography: _typography,
        colorScheme: _colorScheme,
        titleSize: _titleSize,
        desktopLayout: _desktopLayout,
        mobileLayout: _mobileLayout,
        menuIconsStyle: _menuIconsStyle,
      );

      widget.onUpdated(updatedGallery);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ошибка при сохранении настроек')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 16,
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Дизайн и обложка',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLivePreview(),
                  const SizedBox(height: 14),
                  _buildSection(
                      'Отображение на компьютере',
                      [
                        _OptionItem('horizontal', 'Горизонтальное',
                            Icons.crop_landscape),
                        _OptionItem(
                            'vertical', 'Вертикальное', Icons.crop_portrait),
                        _OptionItem('none', 'Без фотографии',
                            Icons.hide_image_outlined),
                      ],
                      _desktopStyle,
                      (v) => setState(() => _desktopStyle = v)),
                  _buildSection(
                      'Отображение на телефоне',
                      [
                        _OptionItem('horizontal', 'Горизонтальное',
                            Icons.crop_landscape),
                        _OptionItem(
                            'vertical', 'Вертикальное', Icons.crop_portrait),
                        _OptionItem('none', 'Без фотографии',
                            Icons.hide_image_outlined),
                      ],
                      _mobileStyle,
                      (v) => setState(() => _mobileStyle = v)),
                  _buildSection(
                      'Заголовок на обложке',
                      [
                        _OptionItem('small', 'Маленький', Icons.text_decrease),
                        _OptionItem('medium', 'Средний', Icons.text_fields),
                        _OptionItem('large', 'Большой', Icons.text_increase),
                      ],
                      _titleSize,
                      (v) => setState(() => _titleSize = v)),
                  _buildSection(
                      'Раскладка фотографий на компьютере',
                      [
                        _OptionItem('rows', 'Ряды', Icons.view_agenda_outlined),
                        _OptionItem(
                            'columns', 'Колонки', Icons.view_column_outlined),
                      ],
                      _desktopLayout,
                      (v) => setState(() => _desktopLayout = v)),
                  _buildSection(
                      'Раскладка фотографий на телефоне',
                      [
                        _OptionItem('rows', 'Ряды', Icons.view_agenda_outlined),
                        _OptionItem(
                            'columns', 'Колонки', Icons.view_column_outlined),
                      ],
                      _mobileLayout,
                      (v) => setState(() => _mobileLayout = v)),
                  _buildSection(
                      'Отступы между фото',
                      [
                        _OptionItem('small', 'Маленькие', Icons.grid_on),
                        _OptionItem(
                            'medium', 'Средние', Icons.grid_view_outlined),
                        _OptionItem(
                            'large', 'Большие', Icons.space_dashboard_outlined),
                      ],
                      _photoSpacing,
                      (v) => setState(() => _photoSpacing = v)),
                  _buildSection(
                      'Иконки в меню',
                      [
                        _OptionItem('with_labels', 'С описанием',
                            Icons.textsms_outlined),
                        _OptionItem('no_labels', 'Без описания',
                            Icons.hide_source_outlined),
                      ],
                      _menuIconsStyle,
                      (v) => setState(() => _menuIconsStyle = v)),
                  _buildSection(
                      'Цветовая схема',
                      [
                        _OptionItem(
                            'light', 'Светлая', Icons.light_mode_outlined),
                        _OptionItem('dark', 'Темная', Icons.dark_mode_outlined),
                      ],
                      _colorScheme,
                      (v) => setState(() => _colorScheme = v)),
                  _buildSection(
                      'Шрифт',
                      [
                        _OptionItem('elegante', 'Элегантный',
                            Icons.auto_awesome_outlined),
                        _OptionItem('universal', 'Универсальный',
                            Icons.font_download_outlined),
                        _OptionItem('modern', 'Модерн', Icons.bolt_outlined),
                        _OptionItem(
                            'classic', 'Классика', Icons.history_edu_outlined),
                      ],
                      _typography,
                      (v) => setState(() => _typography = v)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _isLoading ? null : _saveSettings,
              child: _isLoading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Сохранить',
                      style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLivePreview() {
    final isDark = _colorScheme == 'dark';
    final bg = isDark ? const Color(0xFF0F1115) : const Color(0xFFF9FAFB);
    final surface = isDark ? const Color(0xFF1B2230) : Colors.white;
    final text = isDark ? const Color(0xFFF4F6FA) : const Color(0xFF111827);
    final muted = isDark ? const Color(0xFF9BA4B3) : const Color(0xFF6B7280);
    final titleSize = _titleSize == 'small'
        ? 14.0
        : _titleSize == 'large'
            ? 20.0
            : 17.0;
    final spacing = _photoSpacing == 'small'
        ? 4.0
        : _photoSpacing == 'large'
            ? 10.0
            : 7.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Live preview',
              style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
          const SizedBox(height: 8),
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                if (_desktopStyle != 'none')
                  Container(
                    height: _desktopStyle == 'vertical' ? 52 : 34,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFB3B3B3), Color(0xFF7D7D7D)],
                      ),
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(10)),
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        Text('Название галереи',
                            style: TextStyle(
                                fontSize: titleSize,
                                color: text,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.folder_open_outlined,
                                size: 12, color: muted),
                            if (_menuIconsStyle == 'with_labels') ...[
                              const SizedBox(width: 3),
                              Text('Проект',
                                  style: TextStyle(fontSize: 10, color: muted)),
                            ],
                            const SizedBox(width: 8),
                            Icon(Icons.favorite_border, size: 12, color: muted),
                            if (_menuIconsStyle == 'with_labels') ...[
                              const SizedBox(width: 3),
                              Text('Избранное',
                                  style: TextStyle(fontSize: 10, color: muted)),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                  child:
                                      Container(color: Colors.grey.shade300)),
                              SizedBox(width: spacing),
                              Expanded(
                                  child:
                                      Container(color: Colors.grey.shade400)),
                              if (_desktopLayout == 'columns') ...[
                                SizedBox(width: spacing),
                                Expanded(
                                    child:
                                        Container(color: Colors.grey.shade300)),
                              ]
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    String title,
    List<_OptionItem> items,
    String groupValue,
    void Function(String) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items
                .map(
                  (item) => _buildOptionCard(
                    value: item.value,
                    label: item.label,
                    icon: item.icon,
                    isSelected: groupValue == item.value,
                    onTap: () => onChanged(item.value),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard({
    required String value,
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 118,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF2296F3)
                  : const Color(0xFFE5E7EB),
              width: isSelected ? 1.6 : 1,
            ),
            color: isSelected ? const Color(0xFFF5FAFF) : Colors.white,
          ),
          child: Column(
            children: [
              Icon(icon,
                  size: 18,
                  color: isSelected
                      ? const Color(0xFF2296F3)
                      : const Color(0xFF9CA3AF)),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: isSelected
                      ? const Color(0xFF2296F3)
                      : const Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionItem {
  final String value;
  final String label;
  final IconData icon;

  _OptionItem(this.value, this.label, this.icon);
}
