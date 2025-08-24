import 'package:flutter/material.dart';

class StationCard extends StatelessWidget {
  final String name;
  final String address;
  final String time;
  final int availableBatteries;
  final int returnSlots;
  final int walkingMinutes;
  final String imageUrl;
  final VoidCallback onMapTap;

  const StationCard({
    super.key,
    required this.name,
    required this.address,
    required this.time,
    required this.availableBatteries,
    required this.returnSlots,
    required this.walkingMinutes,
    required this.imageUrl,
    required this.onMapTap,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    final truncatedName = name.length > 10 ? '${name.substring(0, 10)}...' : name;
    final truncatedAddress = address.length > 18 ? '${address.substring(0, 18)}...' : address;

    return Container(
      width: screenWidth * 0.69,
      decoration: BoxDecoration(
        color: const Color(0x33FFFFFF),
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
      ),
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.02),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Station Image
            Row(
              children: [
                Container(
                  height: screenHeight * 0.08,
                  width: screenWidth * 0.17,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                    color: Colors.grey,
                  ),
                  child: _buildImage(context),
                ),
                SizedBox(width: screenWidth * 0.02),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      truncatedName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: screenWidth * 0.04,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      truncatedAddress,
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: screenWidth * 0.035,
                      ),
                    ),
                    Text(
                      time,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: screenWidth * 0.0325,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.011),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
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
                                fontSize: screenWidth * 0.035,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Взять',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: screenWidth * 0.035,
                          ),
                        ),
                      ],
                    ),
                    Column(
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
                                fontSize: screenWidth * 0.035,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Сдать',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: screenWidth * 0.035,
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
                                fontSize: screenWidth * 0.035,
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
                                  fontWeight: FontWeight.bold,
                                  fontSize: screenWidth * 0.035,
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward,
                                color: Colors.yellow,
                                size: screenWidth * 0.039,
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
          ],
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (imageUrl.isEmpty || imageUrl == 'null') {
      return Center(
        child: Icon(
          Icons.image_not_supported,
          color: Colors.white,
          size: screenWidth * 0.06,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(screenWidth * 0.03),
      child: imageUrl.startsWith('http')
          ? Image.network(
        imageUrl,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Icon(
              Icons.error,
              color: Colors.white,
              size: screenWidth * 0.06,
            ),
          );
        },
      )
          : Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Icon(
              Icons.error,
              color: Colors.white,
              size: screenWidth * 0.06,
            ),
          );
        },
      ),
    );
  }
}