import 'package:flutter/material.dart';

import '../utility/AppStrings.dart';
import '../utility/helper.dart';
import '../utility/pref_service.dart';


class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  String  userName = "";
  String  userEmail = "";
  String  userPhone = "";
  String gender = "";
  @override
  void initState() {
    super.initState();

    loadUserData();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Color(0xFFf1f4f9),
        body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(10),
                child: Stack(
                  children: [
                    Column(
                      children: [
                        Container(
                          height: 140,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Stack(
                            children: [
                              /// 🔹 TOP RIGHT VIEW BUTTON
                              Positioned(
                                top: 10,
                                right: 10,
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: ()async {
                                      final result = await Navigator.pushNamed(context, '/profileDetails');

                                      if (result == true) {
                                        loadUserData(); // data reload
                                      }
                                      // Navigator.push(
                                      //   context,
                                      //   MaterialPageRoute(
                                      //     builder: (context) => ProfileDetails(),
                                      //   ),
                                      // );
                                    },
                                    child: const Padding(
                                      padding:  EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 6),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: const [
                                          Text(
                                            AppStrings.view,
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.blueAccent,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          SizedBox(width: 5),
                                          Icon(Icons.arrow_forward_ios_rounded,
                                              size: 14, color: Colors.blueAccent),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              /// 🔹 CENTER CONTENT
                              Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      userName.toString(),
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          userEmail.toString(),
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.grey,
                                          ),
                                        ),

                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Container(
                                      width: 100,
                                      height: 35,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                            color: Colors.blueAccent, width: 1.5),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.verified,
                                              size: 18, color: Colors.blueAccent),
                                          SizedBox(width: 5),
                                          Text(
                                            AppStrings.verify,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.blueAccent,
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
                        Column(
                          children: [
                            const SizedBox(height: 15),

                            /// 🔹 CARD 2
                            _buildCard([
                              _buildTile(
                                icon: Icons.card_giftcard,
                                title: AppStrings.referFriends,
                                trailing: _buildButton(AppStrings.invite, Icons.share),
                                onTap: () {},
                              ),
                            ]),

                            const SizedBox(height: 15),

                            /// 🔹 CARD 3
                            _buildCard([
                              _buildTile(
                                icon: Icons.help_outline,
                                title: AppStrings.helpSupport,
                                onTap: () {
                                  Navigator.pushNamed(context, '/helpSupport');
                                  // Navigator.push(
                                  //   context,
                                  //   MaterialPageRoute(builder: (_) => HelpSupport()),
                                  // );
                                },
                              ),
                              // _divider(),
                              // _buildTile(
                              //   icon: Icons.language,
                              //   title: "Change Language",
                              //   onTap: () {},
                              // ),
                              _divider(),
                              _buildTile(
                                icon: Icons.description_outlined,
                                title: AppStrings.termCondition,
                                onTap: () {
                                  Navigator.pushNamed(context, '/termCondition');
                                  // Navigator.push(
                                  //   context,
                                  //   MaterialPageRoute(builder: (_) => TermCondition()),
                                  // );
                                },
                              ),
                              _divider(),
                              _buildTile(
                                icon: Icons.logout,
                                title: AppStrings.logout,
                                onTap: () {
                                  logoutBottomSheet(context);
                                },
                              ),
                            ]),
                          ],
                        )
                      ],
                    ),
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Container(
                        height: 50,
                        width: 50,
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: SizedBox(
                            height: 35,
                            width: 35,
                            child: Image.asset(
                              gender.toLowerCase() == AppStrings.female
                                  ? "assets/porter/woman.png"
                                  : "assets/porter/man.png",
                              fit: BoxFit.contain,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )));
  }

  /// bottom sheet Logout function
  void logoutBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// 🔹 DRAG HANDLE
              Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const SizedBox(height: 15),

              /// 🔹 TITLE
              const Align(
                alignment: Alignment.center,
                child: Column(
                  children: [
                    Icon(
                      Icons.notifications_on,
                      color: Colors.red,
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    Text(
                      AppStrings.logoutNow,
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    Text(
                      AppStrings.youAlwayslogback,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Container(
                        margin: EdgeInsets.all(5),
                        height: 40,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: Colors.blueAccent,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(10)),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Center(
                              child: Text(
                                AppStrings.cancel,
                                style: TextStyle(
                                    color: Colors.blueAccent,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500),
                              )),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: (){
                        Navigator.pop(context);
                        PrefService.clear();

                        Navigator.pushReplacementNamed(context, '/login');
                        Helper.showToast(AppStrings.logoutSuccess);
                      },
                      child: Container(
                        margin: EdgeInsets.all(5),
                        height: 40,
                        decoration: BoxDecoration(
                            color: Colors.blueAccent,
                            border: Border.all(
                              color: Colors.blueAccent,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(10)),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Center(
                              child: Text(
                                AppStrings.logout,
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500),
                              )),
                        ),
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        );
      },
    );
  }


  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    Widget? trailing,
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

              /// Title
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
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
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.only(left: 70),
      child: Divider(
        height: 1,
        color: Colors.grey.shade300,
      ),
    );
  }

  Widget _buildButton(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      height: 32,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blueAccent, width: 1.3),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.blueAccent),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.blueAccent,
            ),
          ),
        ],
      ),
    );
  }

  void loadUserData() {
    setState(() {
      userName = PrefService.getString(AppStrings.userName) ?? "";
      userEmail = PrefService.getString(AppStrings.userEmail) ?? "";
      userPhone = PrefService.getString(AppStrings.userPhone) ?? "";
      gender = PrefService.getString(AppStrings.gender) ?? AppStrings.male;
    });
  }
}
