
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:new_courierwala_partner/utility/AppColors.dart';
import 'package:new_courierwala_partner/utility/AppStrings.dart';
import 'package:new_courierwala_partner/utility/pref_service.dart';




class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController phoneController = TextEditingController();
  bool isEnabled = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Color(0xFFEAF4FF),
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    phoneController.addListener(() {
      if (phoneController.text.length == 10) {
        setState(() {
          isEnabled = true;
        });
      } else {
        setState(() {
          isEnabled = false;
        });
      }
    });
  }
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        child: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: Stack(
            children: [


              Column(
                children: [
                  // 🔵 TOP SECTION
                  Expanded(
                    flex: 6,
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFEAF4FF), Color(0xFFD6EBFF)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Image.asset(
                        "assets/login_bg1.png",
                        fit: BoxFit.cover, // ✅ correct place
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                  ),

                  // ⚪ BOTTOM SECTION
                  Expanded(
                    flex: 3,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // TITLE + LANGUAGE
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppStrings.letStart,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Row(
                                children: [
                                  Icon(Icons.language, size: 18),
                                  SizedBox(width: 5),
                                  Text(AppStrings.eng),
                                ],
                              )
                            ],
                          ),

                          const SizedBox(height: 10),

                          const Text(
                            AppStrings.accessServiceValidNumber,
                            style: TextStyle(color: Colors.grey),
                          ),

                          const SizedBox(height: 25),

                          // PHONE INPUT
                          Row(
                            children: [

                              // COUNTRY CODE
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                height: 55,
                                decoration: BoxDecoration(
                                  color: AppColors.countryCodeBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Row(
                                  children: [
                                    Text("🇮🇳"),
                                    SizedBox(width: 8),
                                    Text("+91",style: TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.bold),),
                                    Icon(Icons.arrow_drop_down),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 10),

                              // NUMBER FIELD
                              Expanded(
                                child: TextField(
                                  controller: phoneController,
                                  keyboardType: TextInputType.phone,
                                  maxLength: 10,
                                  style: TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold),
                                  decoration: InputDecoration(
                                    counterText: "",
                                    hintText: AppStrings.enterNumber,
                                    filled: true,
                                    fillColor: const Color(0xFFF1F3F6),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 15),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const Spacer(),

                          // 🔘 BUTTON
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                isEnabled ? const Color(0xFF2962FF) : Color(0xFF769aff),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: isEnabled
                                  ? () {
                                PrefService.setString(AppStrings.userPhone, phoneController.text);
                                final phone = PrefService.getString(AppStrings.userPhone) ?? "";
                                debugPrint("UserPhone number:.. $phone");
                                Navigator.pushReplacementNamed(context, '/dashboard');
                              }
                                  : null, // 👈 disables button
                              child: const Text("Continue", style: TextStyle(color: Colors.white),),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Align(
              //   alignment: Alignment(0, 0.4),
              //   child:  Center(child: Text('Deriver App', style: TextStyle(fontSize: 22, color: AppColors.white, fontWeight: FontWeight.w600),)),
              // )

              Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 180), // 👈 move down
                  child: Text('Deriver App', style: TextStyle(fontSize: 22, color: AppColors.white, fontWeight: FontWeight.w600),),
                ),
              )
            ],
          )
        ),
      ),
    );

  }


}
