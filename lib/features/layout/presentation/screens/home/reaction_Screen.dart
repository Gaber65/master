import 'package:flutter/material.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/core/themes/text_style.dart';

class FackModel {
  final String name;
  final Widget image;
  final String reaction;
  FackModel({
    required this.name,
    required this.image,
    required this.reaction,
  });
}

List<FackModel> users = [
  FackModel(
    name: 'Madmoud Khairy',
    image: CircleAvatar(
      backgroundColor: Colors.white,
      radius: 25,
      child: CircleAvatar(
        backgroundColor: Colors.grey[300],
        radius: 20,
        child: const Icon(
          Icons.person,
          color: Colors.white,
        ),
      ),
    ),
    reaction: '😄',
  ),
  FackModel(
    name: 'Ahmed Omar',
    image: CircleAvatar(
      backgroundColor: Colors.white,
      radius: 25,
      child: CircleAvatar(
        backgroundColor: Colors.grey[300],
        radius: 20,
        child: const Icon(
          Icons.person,
          color: Colors.white,
        ),
      ),
    ),
    reaction: '😔',
  ),
  FackModel(
    name: 'Gaber fares',
    image: CircleAvatar(
      backgroundColor: Colors.white,
      radius: 25,
      child: CircleAvatar(
        backgroundColor: Colors.grey[300],
        radius: 20,
        child: const Icon(
          Icons.person,
          color: Colors.white,
        ),
      ),
    ),
    reaction: '😄',
  ),
  FackModel(
    name: 'Mohammed Emad',
    image: CircleAvatar(
      backgroundColor: Colors.white,
      radius: 25,
      child: CircleAvatar(
        backgroundColor: Colors.grey[300],
        radius: 20,
        child: const Icon(
          Icons.person,
          color: Colors.white,
        ),
      ),
    ),
    reaction: '😄',
  ),
];

class ReactionScreen extends StatelessWidget {
  const ReactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        // backgroundColor: (CacheHelper.getData('isDark')) == true
        //     ? Colors.white
        //     : ColorManager.black_87,
        appBar: AppBar(
          bottom: TabBar(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
            indicatorPadding: const EdgeInsets.symmetric(horizontal: 20),
            tabs: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'All ',
                    style: line1.copyWith(
                        fontFamily: 'regular',
                        color: ColorManager.faceBookIndicator),
                  ),
                  //count
                  Text(
                    '4',
                    style: line1.copyWith(
                        fontSize: 14,
                        fontFamily: 'regular',
                        color: ColorManager.faceBookIndicator),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    '😄',
                    style: TextStyle(fontSize: 20),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3.0),
                    child: Text(
                      ' 3',
                      style: line1.copyWith(
                          fontSize: 14,
                          fontFamily: 'regular',
                          color: ColorManager.black_87),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    '😔',
                    style: TextStyle(fontSize: 20),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3.0),
                    child: Text(
                      ' 2',
                      style: line1.copyWith(
                          fontSize: 14,
                          fontFamily: 'regular',
                          color: ColorManager.black_87),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView.builder(
              itemCount: users.length,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemBuilder: (context, index) {
                return ReactionMember(
                  image: users[index].image,
                  name: users[index].name,
                  reaction: users[index].reaction,
                );
              },
            ),
            ListView.builder(
              itemCount: users.length - 1,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemBuilder: (context, index) {
                return ReactionMember(
                  image: users[index].image,
                  name: users[index].name,
                  reaction: users[index].reaction,
                );
              },
            ),
            ListView.builder(
              itemCount: users.length - 2,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemBuilder: (context, index) {
                return ReactionMember(
                  image: users[index].image,
                  name: users[index].name,
                  reaction: users[index].reaction,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ReactionMember extends StatelessWidget {
  final String name;
  final Widget image;
  final String reaction;
  const ReactionMember({
    super.key,
    required this.name,
    required this.image,
    required this.reaction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        //user image with reaction
        Stack(
          children: [
            image,
            Positioned(
              right: 0,
              bottom: 0,
              child: Text(
                reaction,
                style: line4.copyWith(fontSize: 15),
              ),
            ),
          ],
        ),
        const SizedBox(width: 10),
        Text(
          name,
          style: title1.copyWith(
              color: (CacheHelper.getData('isDark')) == true
                  ? ColorManager.sWhite
                  : ColorManager.sBlack),
        )
      ],
    );
  }
}
