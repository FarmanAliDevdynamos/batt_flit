import 'package:flutter/material.dart';
import '../../../core/constants/color_manager.dart';
import '../../../models/faq_item_model.dart';
import '../../../widgets/custom_appbar.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {

  int _selectedTabIndex = 0;

  final List<FaqItem> _allFaqItems = [
    FaqItem(
      question: 'Что делать, если я хочу вернуть аккумулятор после истечения максимального срока аренды?',
      answer: '',
      category: 'Об аренде',
    ),
    FaqItem(
      question: 'Как вернуть батарею?',
      answer:
      'Просто вставьте его в пустой слот на любой станции battfilt до дележа и подождите, пока приложение отобразит отчет об аренде. Если этого не произошло, обратитесь в техподдержку.',
      category: 'Об аренде',
    ),
    FaqItem(
      question: 'Как мне оплатить аренду?',
      answer: '',
      category: 'Об оплате',
    ),
    FaqItem(
      question: 'Какая тарификация у Battfilt?',
      answer: '',
      category: 'О приложении',
    ),
    FaqItem(
      question: 'Как сообщить о неисправности зарядного устройства?',
      answer: '',
      category: 'О приложении',
    ),
    FaqItem(
      question: 'Что делать, если я не могу вынуть аккумулятор из станции?',
      answer: '',
      category: 'Об аренде',
    ),
  ];


  late List<FaqItem> _filteredFaqItems;

  @override
  void initState() {
    super.initState();
    _filteredFaqItems = _filterFaqItems();
  }

  List<FaqItem> _filterFaqItems() {
    if (_selectedTabIndex == 0) return _allFaqItems;
    final categories = ['О приложении', 'Об аренде', 'Об оплате'];
    return _allFaqItems
        .where((item) => item.category == categories[_selectedTabIndex - 1])
        .toList();
  }

  @override
  Widget build(BuildContext context) {

    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return CustomAppBarWithDrawer(
      title: Text(
        'Частые вопросы',
        style: TextStyle(
          color: Colors.white,
          fontSize: screenWidth * 0.05,
          fontWeight: FontWeight.w600,
        ),
      ),

      leading: IconButton(
        icon: Icon(
          Icons.arrow_back,
          color: Colors.white,
          size: screenWidth * 0.06,
        ),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
        color: Colors.black,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenHeight * 0.01,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    _buildTabButton('Все', 0),
                    SizedBox(width: screenWidth * 0.02),
                    _buildTabButton('О приложении', 1),
                    SizedBox(width: screenWidth * 0.02),
                    _buildTabButton('Об аренде', 2),
                    SizedBox(width: screenWidth * 0.02),
                    _buildTabButton('Об он.', 3),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: screenHeight * 0.01,
                ),
                itemCount: _filteredFaqItems.length,
                itemBuilder: (context, index) {
                  final faq = _filteredFaqItems[index];
                  return FaqItemWidget(
                    faq: faq,
                    screenWidth: screenWidth,
                    screenHeight: screenHeight,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.03,
        vertical: screenHeight * 0.0075,
      ),
      decoration: BoxDecoration(
        color: _selectedTabIndex == index ? ColorManager.semiPrimaryOne : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _selectedTabIndex == index ? Colors.transparent : Colors.grey.withOpacity(0.3),
          width: 1.0,
        ),
      ),
      child: TextButton(
        onPressed: () {
          setState(() {
            _selectedTabIndex = index;
            _filteredFaqItems = _filterFaqItems();
          });
        },
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          title,
          style: TextStyle(
            color: _selectedTabIndex == index ? Colors.black : Colors.grey,
            fontSize: screenWidth * 0.035, // Responsive font size
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class FaqItemWidget extends StatefulWidget {
  final FaqItem faq;
  final double screenWidth;
  final double screenHeight;

  const FaqItemWidget({
    super.key,
    required this.faq,
    required this.screenWidth,
    required this.screenHeight,
  });

  @override
  State<FaqItemWidget> createState() => _FaqItemWidgetState();
}

class _FaqItemWidgetState extends State<FaqItemWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ExpansionTile(
          title: Padding(
            padding: EdgeInsets.symmetric(
              vertical: widget.screenHeight * 0.015,
              horizontal: widget.screenWidth * 0.04,
            ),
            child: Text(
              widget.faq.question,
              style: TextStyle(
                color: Colors.white,
                fontSize: widget.screenWidth * 0.04,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          trailing: Icon(
            _isExpanded ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded,
            color: Colors.grey,
            size: widget.screenWidth * 0.1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          onExpansionChanged: (bool expanded) {
            setState(() {
              _isExpanded = expanded;
            });
          },
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: widget.screenHeight * 0.015,
                horizontal: widget.screenWidth * 0.04,
              ),
              child: Text(
                widget.faq.answer.isNotEmpty
                    ? widget.faq.answer
                    : 'Ответ на этот вопрос пока отсутствует.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: widget.screenWidth * 0.035,
                ),
              ),
            ),
          ],
        ),
        Divider(
          color: ColorManager.greyone,
          thickness: 0.3,
          height: 1,
        ),
      ],
    );
  }
}