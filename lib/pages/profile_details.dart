
import 'package:flutter/material.dart';

import '../utility/AppColors.dart';
import '../utility/AppStrings.dart';
import '../utility/helper.dart';
import '../utility/pref_service.dart';


class ProfileDetails extends StatefulWidget {
  const ProfileDetails({super.key});

  @override
  State<ProfileDetails> createState() => _ProfileDetailsState();
}

class _ProfileDetailsState extends State<ProfileDetails> {
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  String userName = "";
  String userEmail = "";
  String userPhone = "";
  String gender = AppStrings.male;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    userName = PrefService.getString(AppStrings.userName) ?? "";
    userEmail = PrefService.getString(AppStrings.userEmail) ?? "";
    userPhone = PrefService.getString(AppStrings.userPhone) ?? "";
    gender = PrefService.getString(AppStrings.gender) ?? AppStrings.male;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(child: Scaffold(
      backgroundColor: AppColors.screenBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          AppStrings.profileDetails,
          style: TextStyle(
              fontSize: 14, color: Colors.black87, fontWeight: FontWeight.bold),
        ),

      ),
      body: SafeArea(
        child: Container(
          margin: EdgeInsets.all(15),
          height: 180,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, // 🔥 IMPORTANT
              children: [
                Row(
                  children: [
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: SizedBox(
                          height: 30,
                          width: 30,
                          child: Image.asset(
                            gender.toLowerCase() == "female"
                                ? "assets/porter/woman.png"
                                : "assets/porter/man.png",
                            fit: BoxFit.contain,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.personalDetails,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Padding(
                              padding: EdgeInsets.all(8),
                              child: InkWell(
                                onTap: (){
                                  editProfileBottomSheet(context);
                                },
                                child: Text(
                                  AppStrings.edit_,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blueAccent,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                          )
                        ],
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 5),
                Divider(),
                const SizedBox(height: 5),
                Text(
                  userName.toString(),
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  userEmail.toString(),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 30,
                  width: 100,
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Center(
                    child: Text(
                      userPhone.toString(),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ), onWillPop: () async {
      Navigator.pop(context, true); // result send
      return false;
    },);
  }
  void editProfileBottomSheet(BuildContext context) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context){
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom, // 👈 KEY LINE
            ),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(25),
                ),
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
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

                      /// Title
                      const Text(
                        AppStrings.edit_profile,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 16),

                      /// First + Last Name
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: firstNameController,
                              decoration: InputDecoration(
                                hintText: userName,

                                filled: true,
                                fillColor: Color(0xFFF1F4F9),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: lastNameController,
                              decoration: InputDecoration(
                                hintText: AppStrings.lastName,
                                filled: true,
                                fillColor: Color(0xFFF1F4F9),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      /// Mobile (disabled)
                      TextField(
                        enabled: false,
                        decoration: InputDecoration(
                          hintText: userPhone,
                          filled: true,
                          fillColor: Color(0xFFE9EEF5),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          AppStrings.cannotChanged,
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),

                      const SizedBox(height: 12),

                      /// Email
                      TextField(
                        controller: emailController,
                        decoration: InputDecoration(
                          hintText: userEmail,
                          filled: true,
                          fillColor: Color(0xFFF1F4F9),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10,),
                      const Row(
                        children: [
                          Text(
                            AppStrings.gender,
                            style: TextStyle(
                              color: AppColors.black,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                      Row(
                        children: [
                          Radio<String>(
                            value: AppStrings.male,
                            groupValue: gender,
                            onChanged: (value) {
                              setState(() {
                                gender = value!;
                              });
                            },
                          ),
                          Text(AppStrings.male),

                          Radio<String>(
                            value: AppStrings.female,
                            groupValue: gender,
                            onChanged: (value) {
                              setState(() {
                                gender = value!;
                              });
                            },
                          ),
                          Text(AppStrings.female),
                        ],
                      ),
                      const SizedBox(height: 20),


                      /// Confirm Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            PrefService.setString(AppStrings.userName, firstNameController.text.toString()+" "+lastNameController.text.toString());
                            PrefService.setString(AppStrings.userEmail, emailController.text.toString());
                            PrefService.setString(AppStrings.firstName, firstNameController.text.toString());
                            PrefService.setString(AppStrings.lastName, lastNameController.text.toString());
                            PrefService.setString(AppStrings.gender, gender);
                            Helper.successToast(AppStrings.detailsUpdate);
                            Navigator.pop(context);
                            setState(() {
                              userName = PrefService.getString(AppStrings.userName).toString();
                              userEmail = PrefService.getString(AppStrings.userEmail).toString();
                            });

                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            AppStrings.confirm,
                            style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),
                    ],
                  ),
                ),
                // child: Column(
                //   children: [
                //     /// 🔹 DRAG HANDLE
                //     Container(
                //       width: 40,
                //       height: 5,
                //       decoration: BoxDecoration(
                //         color: Colors.grey.shade300,
                //         borderRadius: BorderRadius.circular(10),
                //       ),
                //     ),
                //     const SizedBox(height: 15),
                //
                //   ],
                // ),
              ),
            ),
          );
        }
    );
  }
}


