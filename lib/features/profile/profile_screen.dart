import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/color_manager.dart';
import '../../core/constants/assets_manager.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_textfield.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_bottom_sheet.dart';
import '../auth/bloc/singup_bloc.dart';
import '../auth/bloc/singup_event.dart';
import '../auth/bloc/singup_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _surnameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _localSearchController = TextEditingController();
  String _searchQuery = '';

  DateTime? _selectedDate;
  File? _profileImage;

  String _selectedCountryCode = '1';
  String _selectedFlag = ImageAssets.countryLogo;

  @override
  void initState() {
    super.initState();
    _phoneController.text = '';
    context.read<SignupBloc>().add(FetchPhoneNumberData());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _surnameController.dispose();
    _dobController.dispose();
    _genderController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _localSearchController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  void _selectGender(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2E2E2E),
        title: Text(
          'Выберите пол',
          style: TextStyle(
            color: Colors.white,
            fontSize: MediaQuery.of(context).size.width * 0.045,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                'Мужской',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: MediaQuery.of(context).size.width * 0.04,
                ),
              ),
              onTap: () {
                setState(() {
                  _genderController.text = 'Мужской';
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text(
                'Женский',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: MediaQuery.of(context).size.width * 0.04,
                ),
              ),
              onTap: () {
                setState(() {
                  _genderController.text = 'Женский';
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCountryPicker() {
    showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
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
                            suffixIcon: Icons.mic_sharp,
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value.toLowerCase();
                              });
                            },
                            controller: _localSearchController,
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
                      controller: scrollController,
                      child: BlocBuilder<SignupBloc, SignupState>(
                        builder: (context, state) {
                          if (state is PhoneNumberDataLoaded) {
                            final countries = state.phoneNumberData.data?.allCountry ?? [];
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
                            return Column(
                              children: filteredCountries.asMap().entries.map((entry) {
                                final country = entry.value;
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedCountryCode = '+${country.code ?? '1'}';
                                        _selectedFlag = country.image != null ? 'https://battflit.com/${country.image}' : ImageAssets.countryLogo;
                                      });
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
                          }
                          return const Center(child: CircularProgressIndicator());
                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return CustomAppBarWithDrawer(
      title: Text(
        'Профиль',
        style: TextStyle(
          color: Colors.white,
          fontSize: screenWidth * 0.05,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: screenWidth * 0.04),
          child: GestureDetector(
            onTap: () {
              showCustomBottomSheet(
                context: context,
                title: 'Выйти уверены, что хотите выйти из учетной записи?',
                message: 'Вы не сможете заряжать свои устройства, пока не войдете снова в систему.',
                warningImagePath: ImageAssets.errorLogo,
                actions: [
                  CustomBottomSheetAction(
                    title: 'Отмена',
                    onTap: () {
                      debugPrint('Cancel tapped');
                    },
                    backgroundColor: const Color(0xFF2E2E2E),
                  ),
                  CustomBottomSheetAction(
                    textColor: const Color(0xFFFFF155),
                    title: 'Выйти из аккаунта',
                    onTap: () {
                      debugPrint('Logout confirmed');
                    },
                    backgroundColor: const Color(0x33FFF155),
                  ),
                ],
              );
            },
            child: Text(
              'Выйти',
              style: TextStyle(
                color: ColorManager.secondary,
                fontSize: screenWidth * 0.04,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.04,
            vertical: screenHeight * 0.0225,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    CircleAvatar(
                      radius: screenWidth * 0.225,
                      backgroundColor: const Color(0xFF2C2C2E),
                      backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                      child: _profileImage == null
                          ? Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF3C3C3E),
                            width: 2,
                          ),
                        ),
                      )
                          : null,
                    ),
                    Positioned(
                      bottom: -screenHeight * 0.0125,
                      child: GestureDetector(
                        onTap: () async {
                          final ImagePicker _picker = ImagePicker();
                          final XFile? image = await _picker.pickImage(
                            source: ImageSource.gallery,
                          );
                          if (image != null) {
                            setState(() {
                              _profileImage = File(image.path);
                            });
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.04,
                            vertical: screenHeight * 0.01,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF3C3C3E),
                              width: 2,
                            ),
                          ),
                          child: Text(
                            'Добавить фото профиля',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: screenWidth * 0.035,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.04),
              Text(
                'ИНФОРМАЦИЯ О ВАС',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: screenWidth * 0.045,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Row(
                children: [
                  Expanded(
                    child: CustomTextFormField(
                      hintText: 'Имя',
                      controller: _nameController,
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Expanded(
                    child: CustomTextFormField(
                      hintText: 'Фамилия',
                      controller: _surnameController,
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.02),
              CustomTextFormField(
                hintText: 'Дата рождения',
                controller: _dobController,
                suffixWidget: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Выбрать',
                      style: TextStyle(
                        color: ColorManager.whiteone,
                        fontSize: screenWidth * 0.035,
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.0125),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: ColorManager.whiteone,
                      size: screenWidth * 0.04,
                    ),
                  ],
                ),
                onSuffixIconPressed: () {
                  _selectDate(context);
                },
              ),
              SizedBox(height: screenHeight * 0.02),
              CustomTextFormField(
                hintText: 'Секс',
                controller: _genderController,
                suffixWidget: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Выбрать',
                      style: TextStyle(
                        color: ColorManager.whiteone,
                        fontSize: screenWidth * 0.035,
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.0125),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: ColorManager.whiteone,
                      size: screenWidth * 0.04,
                    ),
                  ],
                ),
                onSuffixIconPressed: () {
                  _selectGender(context);
                },
              ),
              SizedBox(height: screenHeight * 0.04),
              // Contact Information Section
              Text(
                'КОНТАКТНАЯ ИНФОРМАЦИЯ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: screenWidth * 0.045,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Row(
                children: [
                  GestureDetector(
                    onTap: _showCountryPicker,
                    child: Container(
                      height: screenHeight * 0.0725,
                      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                      decoration: BoxDecoration(
                        color: ColorManager.semiSecondaryOne,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _selectedFlag.startsWith('http')
                              ? Image.network(
                            _selectedFlag,
                            width: screenWidth * 0.06,
                            height: screenWidth * 0.06,
                            errorBuilder: (context, error, stackTrace) => const Icon(Icons.error, color: Colors.white),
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
                              fontSize: screenWidth * 0.0475,
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.0125),
                          Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.white,
                            size: screenWidth * 0.06,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Expanded(
                    child: CustomTextFormField(
                      hintText: 'Ваш номер телефона',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.02),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextFormField(
                    hintText: 'Адрес электронной почты',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Row(
                    children: [
                      Icon(
                        Icons.info,
                        color: ColorManager.greyone,
                        size: screenWidth * 0.04,
                      ),
                      SizedBox(width: screenWidth * 0.0075),
                      Text(
                        'Мы не рассылаем спам! Только четкие и новые',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: screenWidth * 0.03,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.04),
              AppButton(
                text: 'Удалить аккаунт',
                buttonColor: Colors.red,
                textColor: Colors.white,
                onTap: () {
                  showCustomBottomSheet(
                    context: context,
                    title: 'Выйти уверены, что хотите удалить свой аккаунт?',
                    message: 'Это действие невозможно отменить. При удалении личных данных аккаунта все баллы будут удалены.',
                    warningImagePath: ImageAssets.alertLogo,
                    actions: [
                      CustomBottomSheetAction(
                        title: 'Отмена',
                        onTap: () {
                          debugPrint('Cancel tapped');
                        },
                        textColor: Colors.white,
                        backgroundColor: const Color(0xFF2E2E2E),
                      ),
                      CustomBottomSheetAction(
                        title: 'Удалить аккаунт',
                        onTap: () {
                          debugPrint('Delete account confirmed');
                        },
                        textColor: Colors.black,
                        backgroundColor: ColorManager.red,
                      ),
                    ],
                  );
                },
              ),
              SizedBox(height: screenHeight * 0.02),
            ],
          ),
        ),
      ),
    );
  }
}