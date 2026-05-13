import 'package:flutter/material.dart';

class HelpSupport extends StatefulWidget {
  const HelpSupport({super.key});

  @override
  State<HelpSupport> createState() => _HelpSupportState();
}

class _HelpSupportState extends State<HelpSupport> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F4F9),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Stack(
                children: [
                  Container(
                    height: 180,
                    decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.3)
                    ),
                    child: Image.asset(
                      "assets/porter/help_img.png",
                      fit: BoxFit.fill,
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(50)
                        ),
                        child: InkWell(
                          onTap: (){
                            Navigator.of(context).pop();
                          },
                          child: Center(
                            child: Icon(Icons.arrow_back, color: Colors.black,),
                          ),
                        )
                    ),
                  ),

                ],
              ),
              SizedBox(height: 20,),
              buildSupportTile(
                icon: Icons.person,
                title: "Update my account Details",
                subtitle: "Check & update account related info",
                onTap: () {},
              ),
              buildSupportTile(
                icon: Icons.money,
                title: "Know more about the pricing",
                subtitle: "Get Details about fare, invoices, etc",
                onTap: () {},
              ),
              buildSupportTile(
                icon: Icons.wallet_outlined,
                title: "Learn more about my wallet",
                subtitle: "Get wallet & payment mode related info",
                onTap: () {},
              ),
              buildSupportTile(
                icon: Icons.shopping_cart,
                title: "Learn about CourierWala services",
                subtitle: "Understand services by offered by CourierWala",
                onTap: () {},
              ),
              buildSupportTile(
                icon: Icons.privacy_tip,
                title: "Understand safety procedures",
                subtitle: "Know more about safety & insurance",
                onTap: () {},
              ),

            ],
          ),
        ))
    );
  }

  Widget buildSupportTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Row(
              children: [
                /// Icon
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 20, color: Colors.black87),
                ),

                const SizedBox(width: 15),

                /// Title + Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),

                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                /// Trailing
                trailing ??
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: Colors.grey,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget _buildCard(List<Widget> children) {
  //   return Container(
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(14),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black.withOpacity(0.04),
  //           blurRadius: 10,
  //           offset: Offset(0, 4),
  //         ),
  //       ],
  //     ),
  //     child: Column(children: children),
  //   );
  // }
  //
  // Widget _buildTile({
  //   required IconData icon,
  //   required String title,
  //   Widget? trailing,
  //   required VoidCallback onTap,
  // }) {
  //   return Material(
  //     color: Colors.transparent,
  //     child: InkWell(
  //       borderRadius: BorderRadius.circular(14),
  //       onTap: onTap,
  //       child: Padding(
  //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
  //         child: Row(
  //           children: [
  //             /// Icon
  //             Container(
  //               height: 40,
  //               width: 40,
  //               decoration: BoxDecoration(
  //                 color: Colors.blue.withOpacity(0.1),
  //                 borderRadius: BorderRadius.circular(10),
  //               ),
  //               child: Icon(icon, size: 20, color: Colors.black87),
  //             ),
  //
  //             const SizedBox(width: 15),
  //
  //             /// Title
  //             Expanded(
  //               child: Text(
  //                 title,
  //                 style: const TextStyle(
  //                   fontSize: 15,
  //                   fontWeight: FontWeight.w500,
  //                   color: Colors.black87,
  //                 ),
  //               ),
  //             ),
  //
  //             /// Trailing
  //             trailing ??
  //                 const Icon(
  //                   Icons.arrow_forward_ios_rounded,
  //                   size: 16,
  //                   color: Colors.grey,
  //                 ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }
}
