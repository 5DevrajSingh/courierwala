import 'package:flutter/material.dart';

class TermCondition extends StatefulWidget {
  const TermCondition({super.key});

  @override
  State<TermCondition> createState() => _TermConditionState();
}

class _TermConditionState extends State<TermCondition> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F4F9),

      /// 🔹 AppBar
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          "Terms & Conditions",
          style: TextStyle(
            fontSize: 16,
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),

      /// 🔹 Body
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              )
            ],
          ),

          /// 🔹 List Items
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              /// 🔹 Terms & Conditions
              _buildTile(
                context,
                title: "Terms & Conditions",
                icon: Icons.description_outlined,
                onTap: () {
                  // TODO: Navigate to Terms Page
                },
              ),

              _divider(),

              /// 🔹 Privacy Policy
              _buildTile(
                context,
                title: "Privacy Policy",
                icon: Icons.privacy_tip_outlined,
                onTap: () {
                  // TODO: Navigate to Privacy Page
                },
              ),

              _divider(),

              /// 🔹 About Us (Extra premium feel)
              _buildTile(
                context,
                title: "About Us",
                icon: Icons.info_outline,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔹 Reusable Tile Widget
  Widget _buildTile(
      BuildContext context, {
        required String title,
        required IconData icon,
        required VoidCallback onTap,
      }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              /// Leading Icon
              Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.blue, size: 20),
              ),

              const SizedBox(width: 12),

              /// Title
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ),

              /// Arrow
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔹 Divider
  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.only(left: 60),
      child: Divider(
        height: 1,
        color: Colors.grey.shade300,
      ),
    );
  }
}
