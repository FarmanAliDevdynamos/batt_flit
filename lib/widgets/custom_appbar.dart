
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../features/about/about_app.dart';
import '../../features/payment/payment_home_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/support/support_screen.dart';
import '../core/constants/assets_manager.dart';
import 'app_drawer.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final Widget? leading;
  final Widget? title;
  final List<Widget>? actions;
  final Color appBarBackgroundColor;
  final Color? leadingIconColor;
  final double elevation;
  final bool centerTitle;
  final VoidCallback? onLeadingPressed;
  final bool automaticallyImplyLeading;
  final double? leadingWidth;
  final double? toolbarHeight;
  final PreferredSizeWidget? bottom;
  final ShapeBorder? shape;
  final bool? primary;
  final bool? excludeHeaderSemantics;
  final double? titleSpacing;
  final double? toolbarOpacity;
  final double? bottomOpacity;

  const CustomAppBar({
    super.key,
    this.scaffoldKey,
    this.leading,
    this.title,
    this.actions,
    this.appBarBackgroundColor = Colors.black,
    this.leadingIconColor = Colors.white,
    this.elevation = 0,
    this.centerTitle = true,
    this.onLeadingPressed,
    this.automaticallyImplyLeading = true,
    this.leadingWidth,
    this.toolbarHeight,
    this.bottom,
    this.shape,
    this.primary = true,
    this.excludeHeaderSemantics,
    this.titleSpacing,
    this.toolbarOpacity = 1.0,
    this.bottomOpacity = 1.0,
  });

  factory CustomAppBar.withLogo({
    GlobalKey<ScaffoldState>? scaffoldKey,
    List<Widget>? actions,
    Color appBarBackgroundColor = Colors.black,
    double elevation = 0,
  }) {
    return CustomAppBar(
      scaffoldKey: scaffoldKey,
      title: SvgPicture.asset(
        ImageAssets.mainLogo,
        height: 20,
      ),
      actions: actions,
      appBarBackgroundColor: appBarBackgroundColor,
      elevation: elevation,
    );
  }

  factory CustomAppBar.withTitle({
    required String title,
    GlobalKey<ScaffoldState>? scaffoldKey,
    List<Widget>? actions,
    Color appBarBackgroundColor = Colors.black,
    double elevation = 0,
    TextStyle? titleStyle,
  }) {
    return CustomAppBar(
      scaffoldKey: scaffoldKey,
      title: Text(
        title,
        style: titleStyle ?? const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: actions,
      appBarBackgroundColor: appBarBackgroundColor,
      elevation: elevation,
    );
  }

  factory CustomAppBar.withCustomLeading({
    required Widget leading,
    required VoidCallback onLeadingPressed,
    Widget? title,
    List<Widget>? actions,
    Color appBarBackgroundColor = Colors.black,
    double elevation = 0,
  }) {
    return CustomAppBar(
      leading: leading,
      onLeadingPressed: onLeadingPressed,
      title: title,
      actions: actions,
      appBarBackgroundColor: appBarBackgroundColor,
      elevation: elevation,
      automaticallyImplyLeading: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: appBarBackgroundColor,
      elevation: elevation,
      leading: leading != null
          ? InkWell(
        onTap: onLeadingPressed,
        child: leading,
      )
          : (automaticallyImplyLeading
          ? IconButton(
        icon: Icon(Icons.arrow_back, color: leadingIconColor),
        onPressed: onLeadingPressed ?? () {
          if (scaffoldKey?.currentState != null) {
            scaffoldKey!.currentState!.openDrawer();
          } else {
            Navigator.maybePop(context);
          }
        },
      )
          : null),
      title: title,
      centerTitle: centerTitle,
      actions: actions,
      leadingWidth: leadingWidth,
      toolbarHeight: toolbarHeight,
      bottom: bottom,
      shape: shape,
      titleSpacing: titleSpacing,
      toolbarOpacity: toolbarOpacity!,
      bottomOpacity: bottomOpacity!,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight ?? kToolbarHeight + (bottom?.preferredSize.height ?? 0.0));
}

class CustomAppBarWithDrawer extends StatefulWidget {
  final Widget? title;
  final List<Widget>? actions;
  final Color appBarBackgroundColor;
  final Color scaffoldBackgroundColor;
  final double elevation;
  final bool centerTitle;
  final Widget body;
  final Widget? leading;
  final VoidCallback? onLeadingPressed;

  const CustomAppBarWithDrawer({
    super.key,
    this.title,
    this.actions,
    this.appBarBackgroundColor = Colors.black,
    this.scaffoldBackgroundColor = Colors.black,
    this.elevation = 0,
    this.centerTitle = true,
    required this.body,
    this.leading,
    this.onLeadingPressed,
  });

  @override
  State<CustomAppBarWithDrawer> createState() => _CustomAppBarWithDrawerState();
}

class _CustomAppBarWithDrawerState extends State<CustomAppBarWithDrawer> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: widget.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        scaffoldKey: _scaffoldKey,
        leading: widget.leading ?? const Icon(Icons.menu, color: Colors.white),
        onLeadingPressed: widget.onLeadingPressed ?? () {
          _scaffoldKey.currentState?.openDrawer();
        },
        title: widget.title,
        actions: widget.actions,
        appBarBackgroundColor: widget.appBarBackgroundColor,
        elevation: widget.elevation,
        centerTitle: widget.centerTitle,
      ),
      drawer: AppDrawer(
        userName: 'Максим Батфлитов',
        phoneNumber: '+7 914 968 9178',
        profileImagePath: 'assets/images/profile_placeholder.jpg',
        onProfileTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProfileScreen())),
        onPaymentMethodTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PaymentHomeScreen())),
        onRentalHistoryTap: () => debugPrint('Navigate to Rental History'),
        onSupportTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => SupportScreen())),
        onAboutAppTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AboutApp())),
        onSettingsTap: () => debugPrint('Navigate to Settings'),
        onPartnerTap: () => debugPrint('Navigate to Partner'),
      ),
      body: widget.body,
    );
  }
}