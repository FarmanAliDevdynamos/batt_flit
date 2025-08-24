
import 'package:flutter/material.dart';
import '../../../core/constants/color_manager.dart';
import '../../../widgets/custom_appbar.dart';

class ServiceAgreement extends StatelessWidget {
  const ServiceAgreement({super.key});

  @override
  Widget build(BuildContext context) {

    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return CustomAppBarWithDrawer(
      leading: Icon(
        Icons.arrow_back,
        color: ColorManager.whiteone,
        size: screenWidth * 0.06,
      ),
      onLeadingPressed: () {
        Navigator.pop(context);
      },
      title: Text(
        'Сервисное соглашение',
        style: TextStyle(
          color: Colors.white,
          fontSize: screenWidth * 0.05,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: Container(
        color: Colors.black,
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: screenHeight * 0.025,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(
              'Мы рады представить нашу новую реферальную программу, которая вознаграждает вас за распространение информации о наших услугах. Вот условия участия в нашей реферальной программе:',
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.035,
                height: 1.5,
              ),
            ),
            SizedBox(height: screenHeight * 0.025),
            Text(
              'Право на участие: Реферальная программа открыта для всех существующих клиентов, совершивших у нас хотя бы одну покупку. Новые клиенты, зарегистрировавшиеся по реферальной ссылке, также имеют право на участие.',
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.035,
                height: 1.5,
              ),
            ),
            SizedBox(height: screenHeight * 0.025),
            Text(
              'Реферальная ссылка: каждый клиент получит уникальную реферальную ссылку, которой можно будет поделиться с друзьями, семьей или всеми, кто интересуется нашими продуктами или услугами. Эта ссылка будет отслеживать рекомендации, сделанные клиентом.',
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.035,
                height: 1.5,
              ),
            ),
            SizedBox(height: screenHeight * 0.025),
            Text(
              'Вознаграждение за рефералов: за каждого успешного реферала будут вознаграждены как реферер, так и новый клиент. Конкретные детали вознаграждения будут изложены в рекламной акции реферальной программы. Вознаграждения могут включать скидки, кредиты в магазине или другие преимущества.',
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.035,
                height: 1.5,
              ),
            ),
            SizedBox(height: screenHeight * 0.025),
            Text(
              'Успешный реферал: Реферал считается успешным, когда новый клиент совершает соответствующую покупку, используя реферальную ссылку, предоставленную реферером. Покупка должна соответствовать любым указанным требованиям, таким как минимальная стоимость заказа или продолжительность подписки.',
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.035,
                height: 1.5,
              ),
            ),
            SizedBox(height: screenHeight * 0.025),
            Text(
              'Погашение: Реферальные вознаграждения обычно можно погасить на нашем веб-сайте или через назначенные нами каналы. Подробные инструкции о том, как получить вознаграждение, будут переданы рефереру и новому клиенту.',
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.035,
                height: 1.5,
              ),
            ),
            SizedBox(height: screenHeight * 0.025),
            Text(
              'Ограничения и ограничения: Реферальная программа может иметь определенные ограничения или ограничения. Они могут включать максимальное количество рефералов на одного клиента, ограниченные по времени рекламные акции или другие условия, определенные компанией. Любые такие ограничения будут четко указаны в условиях реферальной программы.',
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.035,
                height: 1.5,
              ),
            ),
            SizedBox(height: screenHeight * 0.025),
            Text(
              'Политика добросовестного использования. Мы призываем всех участников придерживаться честных и этических практик при продвижении нашей реферальной программы. Рассылка спама, вводящая в заблуждение информация или любая другая форма нечестного поведения может привести к дисквалификации из программы.',
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.035,
                height: 1.5,
              ),
            ),
            SizedBox(height: screenHeight * 0.025),
            Text(
              'Мы надеемся, что наша реферальная программа покажется вам привлекательной, и призываем вас поделиться ею со своей сетью контактов. Благодарим вас за вашу постоянную поддержку и с нетерпением ждем возможности вознаградить вас за ваши рекомендации.',
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.035,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}