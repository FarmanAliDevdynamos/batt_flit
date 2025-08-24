import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart'; // Add this for MethodChannel
import '../../core/constants/color_manager.dart';
import '../../core/constants/assets_manager.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_textfield.dart';
import 'bloc/singup_bloc.dart';
import 'bloc/singup_event.dart';
import 'bloc/singup_state.dart';
import 'code_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _phoneController = TextEditingController();
  String _selectedCountryCode = '+7';
  String _selectedFlag = ImageAssets.countryLogo;
  String? _inviteCode;
  bool _isLoadingDialogShown = false;

  // Define the platform channel for invite code
  static const platform = MethodChannel('com.example.app/invite_code');

  @override
  void initState() {
    super.initState();
    context.read<SignupBloc>().add(FetchPhoneNumberData());
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _showCountryPicker() {
    showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(MediaQuery.of(context).size.width * 0.05)),
      ),
      builder: (context) {
        return _CountryPickerSheet(
          onCountrySelected: (code, flag) {
            setState(() {
              _selectedCountryCode = code;
              _selectedFlag = flag;
            });
          },
        );
      },
    );
  }

  void _showInviteCodeBottomSheet() async {
    try {
      // Call the native method to show the invite code input sheet
      final String? result = await platform.invokeMethod('showInviteCodeSheet');
      setState(() {
        _inviteCode = result?.isNotEmpty == true ? result : null;
      });
    } on PlatformException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error showing invite code sheet: ${e.message}')),
      );
    }
  }

  Future<void> _handleCallVerification() async {
    if (_phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a phone number')),
      );
      return;
    }

    context.read<SignupBloc>().add(SendPhoneNumberForCode(
      countryCode: _selectedCountryCode,
      phoneNumber: _phoneController.text,
      inviteCode: _inviteCode,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return BlocListener<SignupBloc, SignupState>(
      listener: (context, state) {
        if (state is SignupLoading && state.isSendingPhoneNumber) {
          setState(() {
            _isLoadingDialogShown = true;
          });
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const Center(child: CircularProgressIndicator()),
          );
        } else if (state is PhoneNumberSentSuccess) {
          if (_isLoadingDialogShown) {
            Navigator.pop(context);
            setState(() {
              _isLoadingDialogShown = false;
            });
          }
          if (state.numberCode.code == "0") {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CodeScreen(
                  phoneNumber: _selectedCountryCode + _phoneController.text,
                  confirmationNumber: state.numberCode.data?.confirmationNumber ?? '+7',
                ),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.numberCode.message ?? 'Failed to send code')),
            );
          }
        } else if (state is SignupError) {
          if (_isLoadingDialogShown) {
            Navigator.pop(context);
            setState(() {
              _isLoadingDialogShown = false;
            });
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Call Error: ${state.message}')),
          );
        }
      },
      child: Scaffold(
        backgroundColor: ColorManager.primaryone,
        appBar: AppBar(
          backgroundColor: ColorManager.primaryone,
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Center(
                        child: SizedBox(
                          width: screenWidth * 0.5,
                          child: SvgPicture.asset(
                            ImageAssets.mainLogo,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.05),
                      Text(
                        'Ваш телефон',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.06,
                          fontWeight: FontWeight.bold,
                          shadows: const [
                            BoxShadow(
                              color: Colors.black26,
                              offset: Offset(2, 2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      Text(
                        'Пожалуйста, подтвердите код страны и введите свой номер телефона',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: screenWidth * 0.035,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.04),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: _showCountryPicker,
                            child: Container(
                              height: screenHeight * 0.068,
                              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                              decoration: BoxDecoration(
                                color: ColorManager.semiSecondaryOne,
                                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  _selectedFlag.startsWith('http')
                                      ? Image.network(
                                    _selectedFlag,
                                    width: screenWidth * 0.06,
                                    height: screenWidth * 0.06,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(Icons.error, color: Colors.black);
                                    },
                                  )
                                      : SvgPicture.asset(
                                    _selectedFlag,
                                    width: screenWidth * 0.06,
                                  ),
                                  SizedBox(width: screenWidth * 0.02),
                                  Text(
                                    _selectedCountryCode,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: screenWidth * 0.045,
                                    ),
                                  ),
                                  SizedBox(width: screenWidth * 0.02),
                                  Icon(
                                    Icons.keyboard_arrow_down,
                                    color: Colors.white,
                                    size: screenWidth * 0.06,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.025),
                          Expanded(
                            child: CustomTextFormField(
                              hintText: 'Ваш номер телефона',
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _showInviteCodeBottomSheet,
                          child: Text(
                            'У меня есть код',
                            style: TextStyle(
                              color: ColorManager.secondary,
                              fontSize: screenWidth * 0.035,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Keep the button at the bottom without scrolling
                Padding(
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
                  child: AppButton(
                    text: 'Продолжить',
                    onTap: () async {
                      _handleCallVerification();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountryPickerSheet extends StatefulWidget {
  final void Function(String code, String flag) onCountrySelected;

  const _CountryPickerSheet({required this.onCountrySelected});

  @override
  _CountryPickerSheetState createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  final TextEditingController _localSearchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _localSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: ColorManager.primaryone,
            borderRadius: BorderRadius.vertical(top: Radius.circular(MediaQuery.of(context).size.width * 0.05)),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
                decoration: BoxDecoration(
                  color: ColorManager.glay,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(MediaQuery.of(context).size.width * 0.05)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: CustomTextFormField(
                        hintText: 'Поиск',
                        controller: _localSearchController,
                        suffixIcon: Icons.mic_sharp,
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value.toLowerCase();
                          });
                        },
                      ),
                    ),
                    SizedBox(width: MediaQuery.of(context).size.width * 0.025),
                    Text(
                      'Выбирать',
                      style: TextStyle(
                        color: ColorManager.semiPrimaryOne,
                        fontSize: MediaQuery.of(context).size.width * 0.04,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: Colors.grey, height: 1),
              Expanded(
                child: SingleChildScrollView(
                  child: BlocBuilder<SignupBloc, SignupState>(
                    bloc: BlocProvider.of<SignupBloc>(context),
                    builder: (context, state) {
                      if (state is SignupLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is SignupError) {
                        return Center(
                          child: Text(
                            'Error: ${state.message}',
                            style: const TextStyle(color: Colors.white),
                          ),
                        );
                      } else if (state is PhoneNumberDataLoaded) {
                        final countries = state.phoneNumberData.data?.allCountry ?? [];
                        if (countries.isEmpty) {
                          return const Center(
                            child: Text('No countries available', style: TextStyle(color: Colors.white)),
                          );
                        }
                        print('Number of countries: ${countries.length}');
                        final filteredCountries = _searchQuery.isEmpty
                            ? countries
                            : countries.where((country) {
                          final countryAbb = country.abb?.toLowerCase() ?? '';
                          return countryAbb.contains(_searchQuery);
                        }).toList();

                        if (filteredCountries.isEmpty) {
                          return const Center(
                            child: Text('No matching countries found', style: TextStyle(color: Colors.white)),
                          );
                        }

                        // Show all countries without limiting
                        return Column(
                          children: filteredCountries.asMap().entries.map((entry) {
                            final country = entry.value;
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: GestureDetector(
                                onTap: () {
                                  widget.onCountrySelected(
                                    '+${country.code ?? '7'}',
                                    'https://battflit.com/${country.image ?? ''}',
                                  );
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 9.0, horizontal: 8.0),
                                  child: Row(
                                    children: [
                                      country.image != null
                                          ? Image.network(
                                        'https://battflit.com/${country.image}',
                                        width: MediaQuery.of(context).size.width * 0.11,
                                        height: MediaQuery.of(context).size.width * 0.13,
                                        errorBuilder: (context, error, stackTrace) {
                                          return const Icon(Icons.error, color: Colors.white);
                                        },
                                      )
                                          : const Icon(Icons.flag, color: Colors.white),
                                      SizedBox(width: MediaQuery.of(context).size.width * 0.04),
                                      Expanded(
                                        child: Text(
                                          'Code: +${country.code ?? 'N/A'}',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: MediaQuery.of(context).size.width * 0.04,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        country.abb ?? 'N/A',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: MediaQuery.of(context).size.width * 0.04,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      } else {
                        return const Center(
                          child: Text('No data available', style: TextStyle(color: Colors.white)),
                        );
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}