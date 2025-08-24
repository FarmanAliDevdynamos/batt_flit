import 'package:flutter/material.dart';


class StationMainCard extends StatelessWidget {
  final String name;
  final String address;
  final String time;
  final int availableBatteries;
  final int returnSlots;
  final int walkingMinutes;
  final String imageUrl;
  final String? wallpaper;
  final double latitude;
  final double longitude;
  final VoidCallback onMapTap;

  const StationMainCard({
    super.key,
    required this.name,
    required this.address,
    required this.time,
    required this.availableBatteries,
    required this.returnSlots,
    required this.walkingMinutes,
    required this.imageUrl,
    this.wallpaper,
    required this.latitude,
    required this.longitude,
    required this.onMapTap,
  });

  String _truncateName(String name) {
    final screenWidth = MediaQueryData.fromView(WidgetsBinding.instance.window).size.width;
    if (name.length > 50) {
      return '${name.substring(0, 30)}...';
    }
    return name;
  }

  String _truncateAddress(String address) {
    final screenWidth = MediaQueryData.fromView(WidgetsBinding.instance.window).size.width;
    if (address.length > 50) {
      return '${address.substring(0, 50 )}...';
    }
    return address;
  }

  bool _isNetworkUrl(String url) {
    return url.startsWith('http://') || url.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.15,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(screenWidth * 0.04),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.023),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: screenWidth * 0.25,
              height: screenHeight * 0.13,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                color: Colors.transparent,
              ),
              child: _isNetworkUrl(imageUrl)
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(child: Icon(Icons.error, color: Colors.white));
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
              )
                  : ClipRRect(
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                child: Image.asset(
                  imageUrl,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(child: Icon(Icons.error, color: Colors.white));
                  },
                ),
              ),
            ),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _truncateName(name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.035,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.005),
                      Text(
                        _truncateAddress(address),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: screenWidth * 0.03,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.005),
                      Text(
                        time,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.03,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.arrow_upward,
                                color: Colors.grey[400],
                                size: screenWidth * 0.04,
                              ),
                              Text(
                                ' $availableBatteries шт.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: screenWidth * 0.03,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Взять',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: screenWidth * 0.028,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.arrow_downward,
                                color: Colors.grey[400],
                                size: screenWidth * 0.04,
                              ),
                              Text(
                                ' $returnSlots шт.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: screenWidth * 0.03,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Сдать',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: screenWidth * 0.028,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.directions_walk,
                                color: Colors.grey[400],
                                size: screenWidth * 0.04,
                              ),
                              Text(
                                ' $walkingMinutes мин.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: screenWidth * 0.03,
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: onMapTap,
                            child: Row(
                              children: [
                                Text(
                                  'На карте ',
                                  style: TextStyle(
                                    color: Colors.yellow,
                                    fontWeight: FontWeight.w700,
                                    fontSize: screenWidth * 0.035,
                                  ),
                                ), 
                                Icon(
                                  Icons.arrow_forward,
                                  color: Colors.yellow,
                                  size: screenWidth * 0.037,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}