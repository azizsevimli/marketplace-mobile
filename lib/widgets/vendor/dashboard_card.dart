import 'package:flutter/material.dart';

class VendorDashboardCard extends StatelessWidget {
  final String title;
  final String titleValue;
  final List<({String title, String value})> list;
  final String? buttonTitle;
  final VoidCallback? onPressed;

  const VendorDashboardCard({
    super.key,
    required this.title,
    required this.titleValue,
    required this.list,
    this.buttonTitle,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: _buildTitleRow(title, titleValue),
        subtitle: Column(
          spacing: 8.0,
          children: [
            const Divider(),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              itemCount: list.length,
              itemBuilder: (context, index) {
                return _buildSubtitleRow(list[index].title, list[index].value);
              },
              separatorBuilder: (context, index) => const SizedBox(height: 8.0),
            ),
            if (buttonTitle != null && onPressed != null)
              _buildButtonRow(onPressed!, buttonTitle!),
          ],
        ),
      ),
    );
  }

  Row _buildTitleRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
      ],
    );
  }

  Row _buildSubtitleRow(String subtitle, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(subtitle), Text(value)],
    );
  }

  Row _buildButtonRow(VoidCallback onPressed, String buttonTitle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [TextButton(onPressed: onPressed, child: Text(buttonTitle))],
    );
  }
}
