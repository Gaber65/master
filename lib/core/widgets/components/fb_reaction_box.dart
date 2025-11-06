import 'package:flutter/material.dart';
import 'package:flutter_animated_reaction/flutter_animated_reaction.dart';

class ReactionDataPets {
  static List<String> facebookReactionIconPng = [
    "assets/images/image/like_fill_cat.jpg",
    "assets/images/image/love_cat.jpg",
    "assets/images/image/haha_cat.jpg",
    "assets/images/image/wow_cat.jpg",
    "assets/images/image/sad_cat.jpg",
    "assets/images/image/angry_cat.jpg"
  ];
  static List<String> facebookReactionIconGIF = [
    "assets/images/likec.gif",
    "assets/images/lovec.gif",
    "assets/images/hahac.gif",
    "assets/images/wowc.gif",
    "assets/images/sadc.gif",
    "assets/images/angryc.gif"
  ];

  static List<String> facebookReactionName = [
    "like",
    "love",
    "haha",
    "wow",
    "sad",
    "angry"
  ];
}

class FbReactionDog extends StatefulWidget {
  const FbReactionDog({
    super.key,
  });

  @override
  State<FbReactionDog> createState() => _FbReactionDogState();
}

class _FbReactionDogState extends State<FbReactionDog> {
  int? index;
  String imagePath = 'assets/images/image/like_gap_cat.jpg';
  String imagePath2 = 'assets/images/image/like_fill_cat.jpg';
  String imagePath3 = 'assets/images/image/like_gap_cat.jpg';

  GlobalKey key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: key,
      onTap: () {
        setState(() {
          if (index == null) {
            if (imagePath == 'assets/images/image/like_gap_cat.jpg') {
              imagePath = imagePath2;
            } else {
              imagePath = imagePath3;
            }
          } else {
            index = null;
          }
        });
      },
      child: CircleAvatar(
        foregroundImage: AssetImage(
          index == null
              ? imagePath
              : ReactionDataPets.facebookReactionIconPng[index!],
        ),
        radius: 20,
      ),
      onLongPress: () {
        AnimatedFlutterReaction().showOverlay(
            reactions: ReactionDataPets.facebookReactionIconGIF,
            context: context,
            key: key,
            onReaction: (val) {
              setState(() {
                index = val;
              });
            });
      },
    );
  }
}


class FbReactionCat extends StatefulWidget {
  const FbReactionCat({
    super.key,
  });

  @override
  State<FbReactionCat> createState() => _FbReactionCatState();
}
class _FbReactionCatState extends State<FbReactionCat> {
  int? index;
  String imagePath = 'assets/images/image/like_gap_cat.jpg';
  String imagePath2 = 'assets/images/image/like_fill_cat.jpg';
  String imagePath3 = 'assets/images/image/like_gap_cat.jpg';

  GlobalKey key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: key,
      onTap: () {
        setState(() {
          if (index == null) {
            if (imagePath == 'assets/images/image/like_gap_cat.jpg') {
              imagePath = imagePath2;
            } else {
              imagePath = imagePath3;
            }
          } else {
            index = null;
          }
        });
      },
      child: CircleAvatar(
        foregroundImage: AssetImage(
          index == null
              ? imagePath
              : ReactionDataPets.facebookReactionIconPng[index!],
        ),
        radius: 20,
      ),
      onLongPress: () {
        AnimatedFlutterReaction().showOverlay(
            reactions: ReactionDataPets.facebookReactionIconPng,
            context: context,
            key: key,
            onReaction: (val) {
              setState(() {
                index = val;
              });
            });
      },
    );
  }
}


class FbReactionHuman extends StatefulWidget {
  const FbReactionHuman({
    super.key,
  });

  @override
  State<FbReactionHuman> createState() => _FbReactionHumanState();
}
class _FbReactionHumanState extends State<FbReactionHuman> {
  int? index;
  String imagePath = 'assets/images/image/like_gap_cat.jpg';
  String imagePath2 = 'assets/images/image/like_fill_cat.jpg';
  String imagePath3 = 'assets/images/image/like_gap_cat.jpg';

  GlobalKey key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: key,
      onTap: () {
        setState(() {
          if (index == null) {
            if (imagePath == 'assets/images/image/like_gap_cat.jpg') {
              imagePath = imagePath2;
            } else {
              imagePath = imagePath3;
            }
          } else {
            index = null;
          }
        });
      },
      child: CircleAvatar(
        foregroundImage: AssetImage(
          index == null
              ? imagePath
              : ReactionDataPets.facebookReactionIconPng[index!],
        ),
        radius: 20,
      ),
      onLongPress: () {
        AnimatedFlutterReaction().showOverlay(
            context: context,
            key: key,
            onReaction: (val) {
              setState(() {
                index = val;
              });
            });
      },
    );
  }
}


