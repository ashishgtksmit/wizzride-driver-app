import 'dart:math';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wizzridedriverapp/Models/Wall_post.dart';
import 'package:wizzridedriverapp/globals/globals.dart' as globals;

import '../Models/Image_Box.dart';

class buildWallWidget extends StatefulWidget {
  Stream? postListStream;
   buildWallWidget({
     this.postListStream,
     super.key});

  @override
  State<buildWallWidget> createState() => _buildWallWidgetState();
}

class _buildWallWidgetState extends State<buildWallWidget> {
  List postList = [];
  bool loadingWall = false;

  int minCommentsShow = 1;

  final _commentController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    loadWallData();
    super.initState();
  }


  List<String> tempPostIDList = [];



  loadWallData() async {
    setState(() {
      loadingWall = true;
    });

    final prefs = await SharedPreferences.getInstance();
    tempPostIDList = [];

    // final postsRef = FirebaseDatabase.instance.ref("WallPosts").orderByChild("createdAt");

    // await Firebase.initializeApp(); // safe (even if already initialized)

    await widget.postListStream!.listen((value) async {

      tempPostIDList = [];

      print("postList :}");

      final data = value.snapshot.value;

      postList = [];

      if (data != null) {
        Map posts = data as Map;
        print("postList : ${posts.length}");


        posts.forEach((key, value) {
          print("THISSSSSS------> ::; ${key} - ${value}");
          WallPost post = WallPost();
          post.postId = value["post_id"];

          post.authorName = value["author_name"];
          post.authorPic = value["author_pic"];
          post.content = value["content"];
          post.createdAt = value["created_at"];

          if (value["post_pic"] == null) {
            post.postPicsList = [];
          }
          else {
            post.postPicsList = [];
            Map pics = value["post_pic"] as Map;
            pics.forEach((key, value) {
              Pic _pic = Pic();
              _pic.url = value;
              post.postPicsList?.add(_pic);
            });
          }

          if (value["postLikes"] == null) {
            post.likesList = [];
          }
          else {
            post.likesList = [];
            Map likes = value["postLikes"] as Map;
            likes.forEach((key, value) {
              PostLike _like = PostLike();
              _like.personContact = key;
              post.likesList?.add(_like);
            });
          }

          if (value["postComments"] == null) {
            post.commentsList = [];
          }
          else {
            post.commentsList = [];

            Map commentList1 = value["postComments"] as Map;

            commentList1.forEach((key, value) {
              print("triggered:: ${value}");

              PostComment postComment = PostComment();
              postComment.authorContact = value["authorId"];

              postComment.authorName = value["authorName"];
              postComment.authorPic = value["authorPic"];
              postComment.commentId = value["commentId"];
              postComment.createdAt = value["createdAt"];
              postComment.text = value["text"];

              post.commentsList?.add(postComment);
            });
          }

          postList.add(post);

          tempPostIDList.add(post.postId!);

        });

        print("sssss --- This");


        postList.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        tempPostIDList.sort((a, b) => a.compareTo(b));
        await prefs.setStringList("postIdList", tempPostIDList);

        setState(() {
          loadingWall = false;
        });

      }
      else {
        setState(() {
          loadingWall = false;
        });
      }


    });
  }

  TextStyle fetchTextStyle(color, fontWeight) {
    return GoogleFonts.quicksand(
      color: color,
      fontWeight: fontWeight,
    );
  }

  toggleLike(postID) async {


    final phone = globals.userProfile!["phone"].toString().trim();

    await FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: "https://wizzdriber-default-rtdb.asia-southeast1.firebasedatabase.app",
    ).ref().child("wallPosts/$postID/postLikes").child(phone).once().then((DatabaseEvent event) async {
      print("uou : ${event.snapshot.value}");
      if (event.snapshot.value == null) {
        await FirebaseDatabase.instanceFor(
          app: Firebase.app(),
          databaseURL: "https://wizzdriber-default-rtdb.asia-southeast1.firebasedatabase.app",
        ).ref().child("wallPosts/$postID/postLikes").child(phone).set(true);
      }
      else {
        await FirebaseDatabase.instanceFor(
          app: Firebase.app(),
          databaseURL: "https://wizzdriber-default-rtdb.asia-southeast1.firebasedatabase.app",
        ).ref().child("wallPosts/$postID/postLikes").child(phone).remove();
      }
    });
  }




  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Container(
        color: Colors.white,
        child: (loadingWall == true)
            ? LoadingAnimationWidget.fourRotatingDots(color: Colors.grey[900]!, size: 60)
            : (postList.isEmpty)
                ? Center(
                    child: Text(
                      "No posts yet.",
                      textScaler: TextScaler.linear(1.2),
                      style: fetchTextStyle(Colors.grey[900], FontWeight.w600),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    itemBuilder: (context, index) {

                      final likesList = postList[index].likesList;
                      final currentUserPhone = globals.userProfile?["phone"];

                      final isYouLiked = likesList.any(
                            (like) => like.personContact == currentUserPhone,
                      );

                      final totalLikes = likesList.length;

                      Widget likeText;

                      if (totalLikes == 0) {
                        likeText = SizedBox.shrink();
                      } else if (isYouLiked) {
                        if (totalLikes == 1) {
                          likeText = Text(
                            "You like this",
                            textScaler: TextScaler.linear(0.85),
                            style: fetchTextStyle(Colors.blue[900], FontWeight.w500),
                          );
                        } else {
                          likeText = Text(
                            "You and ${totalLikes - 1} ${totalLikes - 1 == 1 ? "person" : "others"} like this",
                            textScaler: TextScaler.linear(0.85),
                            style: fetchTextStyle(Colors.blue[900], FontWeight.w500),
                          );
                        }
                      }
                      else {
                        likeText = Text(
                          "$totalLikes ${totalLikes == 1 ? "person" : "people"} like${totalLikes == 1 ? "s" : ""} this",
                          textScaler: TextScaler.linear(0.85),
                          style: fetchTextStyle(Colors.blue[900], FontWeight.w500),
                        );
                      }


                      print(postList[index].commentsList.length);

                      postList[index].commentsList.sort(
                            (a, b) => (b.createdAt as int).compareTo(a.createdAt as int),
                      );

                      return Container(
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(width: 1, color: Colors.grey[200]!), boxShadow: [
                          BoxShadow(
                            blurRadius: 3,
                            color: Colors.grey[300]!,
                            offset: Offset(0, -1),
                          ),
                        ]),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 15),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  spacing: 10,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        spacing: 10,
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(30),
                                              color: Colors.pink[100],
                                            ),
                                            clipBehavior: Clip.hardEdge,
                                            child: Image.network(
                                              postList[index].authorPic,
                                              fit: BoxFit.cover,
                                              alignment: Alignment.topCenter,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              postList[index].authorName,
                                              textScaler: TextScaler.linear(1),
                                              overflow: TextOverflow.ellipsis,
                                              style: fetchTextStyle(Colors.grey[700], FontWeight.w700),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      spacing: 5,
                                      children: [
                                        Text(
                                          "Posted :",
                                          textScaler: TextScaler.linear(0.7),
                                          style: fetchTextStyle(Colors.grey[700], FontWeight.w600),
                                        ),
                                        Text(
                                          DateFormat('dd MMM, yy hh:mm a').format(
                                            DateTime.fromMillisecondsSinceEpoch(
                                              postList[index].createdAt,
                                            ),
                                          ),
                                          textScaler: TextScaler.linear(0.75),
                                          style: fetchTextStyle(Colors.grey[900], FontWeight.w700),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: 15,
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  postList[index].content,
                                  textScaler: TextScaler.linear(0.9),
                                  // overflow: (postList[index].postPicsList.isNotEmpty) ? TextOverflow.ellipsis :TextOverflow.visible,
                                  // maxLines: (postList[index].postPicsList.isNotEmpty) ? 2 : null,
                                  style: fetchTextStyle(Colors.grey[700], FontWeight.w600),
                                ),
                              ),
                              (postList[index].postPicsList.isNotEmpty) ?
                                  Padding(
                                    padding: const EdgeInsets.only(top: 20),
                                    child: SizedBox(
                                      height: 150,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                          itemBuilder: (context2, index2) {
                                            return MaterialButton(
                                              onPressed: () {
                                                showDialog(context: context, builder: (context) => ImageBox(url: postList[index].postPicsList[index2].url,));
                                              },
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              padding: EdgeInsets.zero,
                                              clipBehavior: Clip.hardEdge,
                                              child: Image.network(
                                                  postList[index].postPicsList[index2].url,
                                                fit: BoxFit.cover,
                                              ),
                                            );
                                          },
                                          separatorBuilder: (context, index) {
                                            return SizedBox(width: 5,);
                                          },
                                          itemCount: postList[index].postPicsList.length
                                      ),
                                    ),
                                  )
                              : SizedBox.shrink(),
                              SizedBox(
                                height: 15,
                              ),
                              Row(
                                spacing: 10,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    spacing: 0,
                                    children: [
                                      MaterialButton(
                                          onPressed: () async {
                                            SharedPreferences prefs = await SharedPreferences.getInstance();
                                            print("temp : ${prefs.getStringList("postIdList")}");
                                            toggleLike(postList[index].postId);
                                          },
                                          height: 30,
                                          minWidth: 30,
                                          padding: EdgeInsets.zero,
                                          color: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(50),
                                          ),
                                          child: Icon(
                                            (isYouLiked) ?Icons.thumb_up : Icons.thumb_up_alt_outlined,
                                            size: 15,
                                            color: Colors.blue[900],
                                          )),
                                      likeText,
                                    ],
                                  ),
                                  (postList[index].commentsList.isNotEmpty)
                                      ? Text(
                                          postList[index].commentsList.length.toString() + " Comment" + ((postList[index].commentsList.length > 1) ? "s" : ""),
                                          textScaler: TextScaler.linear(0.8),
                                          overflow: TextOverflow.visible,
                                          style: fetchTextStyle(Colors.blue[900], FontWeight.w600),
                                        )
                                      : Text(
                                          "No Comments",
                                          textScaler: TextScaler.linear(0.8),
                                          overflow: TextOverflow.visible,
                                          style: fetchTextStyle(Colors.blue[900], FontWeight.w600),
                                        ),
                                ],
                              ),
                              (postList[index].commentsList.length > 0)
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 20),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Comments :",
                                            textScaler: TextScaler.linear(0.8),
                                            overflow: TextOverflow.visible,
                                            style: fetchTextStyle(Colors.grey[900], FontWeight.w600),
                                          ),
                                          SizedBox(
                                            height: 15,
                                          ),
                                          Container(
                                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [
                                              BoxShadow(
                                                blurRadius: 10,
                                                color: Colors.grey[200]!,
                                                offset: Offset(0, 1),
                                              ),
                                            ]),
                                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              spacing: 10,
                                              children: [
                                                Padding(
                                                  padding: const EdgeInsets.only(top: 4),
                                                  child: Container(
                                                    width: 35,
                                                    height: 35,
                                                    decoration: BoxDecoration(
                                                      borderRadius: BorderRadius.circular(30),
                                                      color: Colors.pink[100],
                                                    ),
                                                    clipBehavior: Clip.hardEdge,
                                                    child: Image.network(
                                                      postList[index].commentsList[0].authorPic,
                                                      fit: BoxFit.cover,
                                                      alignment: Alignment.topCenter,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    spacing: 5,
                                                    children: [
                                                      Row(
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              postList[index].commentsList[0].authorName.toString(),
                                                              textScaler: TextScaler.linear(1),
                                                              overflow: TextOverflow.ellipsis,
                                                              style: fetchTextStyle(Colors.grey[700], FontWeight.w700),
                                                            ),
                                                          ),
                                                          Text(
                                                            "Updated : " + DateFormat("dd MMM, yyyy").format(DateTime.fromMillisecondsSinceEpoch(postList[index].commentsList[0].createdAt)),
                                                            textScaler: TextScaler.linear(0.75),
                                                            overflow: TextOverflow.ellipsis,
                                                            style: fetchTextStyle(Colors.grey[700], FontWeight.w600),
                                                          ),
                                                        ],
                                                      ),
                                                      Text(
                                                        postList[index].commentsList[0].text,
                                                        textScaler: TextScaler.linear(0.9),
                                                        overflow: TextOverflow.visible,
                                                        style: fetchTextStyle(Colors.grey[700], FontWeight.w500),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                        ],
                                      ),
                                    )
                                  : SizedBox.shrink(),
                              (postList[index].commentsList.isNotEmpty)
                              ? AnimatedSize(
                                duration: Duration(milliseconds: 300),
                                child: ListView.separated(
                                  physics: NeverScrollableScrollPhysics(),
                                  padding: (min<int>(minCommentsShow, postList[index].commentsList.length,) - 1 > 0)
                                      ? EdgeInsets.only(top: 5, bottom: 10)
                                      : EdgeInsets.zero,
                                  shrinkWrap: true,
                                  itemBuilder: (context1, index1) {
                                    return Container(
                                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [
                                        BoxShadow(
                                          blurRadius: 10,
                                          color: Colors.grey[200]!,
                                          offset: Offset(0, 1),
                                        ),
                                      ]),
                                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        spacing: 10,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(top: 4),
                                            child: Container(
                                              width: 35,
                                              height: 35,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(30),
                                                color: Colors.pink[100],
                                              ),
                                              clipBehavior: Clip.hardEdge,
                                              child: Image.network(
                                                postList[index].commentsList[index1 + 1].authorPic,
                                                fit: BoxFit.cover,
                                                alignment: Alignment.topCenter,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              spacing: 5,
                                              children: [
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text(
                                                      postList[index].commentsList[index1 + 1].authorName,
                                                      textScaler: TextScaler.linear(1),
                                                      overflow: TextOverflow.ellipsis,
                                                      style: fetchTextStyle(Colors.grey[700], FontWeight.w700),
                                                    ),
                                                    Text(
                                                      "Updated : " + DateFormat("dd MMM, yyyy").format(DateTime.fromMillisecondsSinceEpoch(postList[index].commentsList[index1 + 1].createdAt)),
                                                      // "Updated : " + DateTime.fromMillisecondsSinceEpoch(postList[index].commentsList[index1 + 1].createdAt).toString(),
                                                      textScaler: TextScaler.linear(0.75),
                                                      overflow: TextOverflow.ellipsis,
                                                      style: fetchTextStyle(Colors.grey[700], FontWeight.w600),
                                                    ),
                                                  ],
                                                ),
                                                Text(
                                                  postList[index].commentsList[index1 + 1].text,
                                                  textScaler: TextScaler.linear(0.9),
                                                  overflow: TextOverflow.visible,
                                                  style: fetchTextStyle(Colors.grey[700], FontWeight.w500),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  separatorBuilder: (context, index) {
                                    return SizedBox(
                                      height: 5,
                                    );
                                  },
                                  itemCount: min<int>(
                                        minCommentsShow,
                                        postList[index].commentsList.length,
                                      ) -
                                      1,
                                ),
                              )
                              : SizedBox.shrink(),
                              (minCommentsShow < postList[index].commentsList.length)
                                  ? Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        MaterialButton(
                                          onPressed: () {
                                            setState(() {
                                              minCommentsShow = postList[index].commentsList.length;
                                            });
                                          },
                                          height: 25,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 20,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                            // side: BorderSide(width: 1, color: Colors.grey[200]!),
                                          ),
                                          child: Text(
                                            "Load more Comments",
                                            //"${minCommentsShow} ${postList[index].commentsList.length}",
                                            textScaler: TextScaler.linear(0.75),
                                            overflow: TextOverflow.visible,
                                            style: fetchTextStyle(Colors.blue[900], FontWeight.w500),
                                          ),
                                        ),
                                      ],
                                    )
                                  : SizedBox.shrink(),

                              Container(
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: [
                                  // BoxShadow(
                                  //   blurRadius: 10,
                                  //   color: Colors.grey[200]!,
                                  //   offset: Offset(0, 1),
                                  // ),
                                ]),
                                padding: EdgeInsets.symmetric(vertical: 5),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  spacing: 5,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Container(
                                        width: 35,
                                        height: 35,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(30),
                                          color: Colors.pink[100],
                                        ),
                                        clipBehavior: Clip.hardEdge,
                                        child: Image.network(
                                          globals.userProfile?["picture"]["data"]["url"],
                                          fit: BoxFit.cover,
                                          alignment: Alignment.topCenter,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 8),
                                        child: TextFormField(
                                          controller: _commentController,
                                          minLines: 1,          // starts with 1 line
                                          maxLines: null,       // 👈 allows infinite growth
                                          textCapitalization: TextCapitalization.sentences,
                                          autocorrect: false,
                                          spellCheckConfiguration: SpellCheckConfiguration.disabled(),
                                          style: GoogleFonts.quicksand(
                                            fontSize: 12,
                                            color: Colors.grey[900],
                                            fontWeight: FontWeight.w500,
                                          ),
                                          decoration: InputDecoration(
                                            contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                                            border: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(12), // 👈 radius here
                                              borderSide: BorderSide.none
                                            ),
                                            isDense: true,
                                            filled: true,
                                            fillColor: Colors.grey[100],
                                            hintText: "Your Comment",
                                            hintStyle: GoogleFonts.quicksand(
                                              fontSize: 12,
                                              color: Colors.grey[400],
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          onChanged: (value) {
                                            setState(() {
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 50,
                                      child: MaterialButton(
                                          onPressed: () {
                                            if (_commentController.text.isNotEmpty) {
                                              updateComment(postList[index].postId);
                                            }
                                          },
                                        padding: EdgeInsets.zero,
                                        minWidth: 20,
                                        height: 30,
                                        elevation: (_commentController.text.isNotEmpty) ? 4 : 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                          color: (_commentController.text.isNotEmpty) ? Colors.blue[900] : Colors.blue[100],
                                        child: Text("Post",
                                          textScaler: TextScaler.linear(0.75),
                                          overflow: TextOverflow.visible,
                                          style: fetchTextStyle(Colors.white, FontWeight.w500),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (context, index) {
                      return SizedBox(
                        height: 20,
                      );
                    },
                    itemCount: postList.length),
      ),
    );
  }



  updateComment(postID) async {

    await FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: "https://wizzdriber-default-rtdb.asia-southeast1.firebasedatabase.app",
    ).ref().child("wallPosts/$postID/postComments").once().then((DatabaseEvent event) async {

      if (event.snapshot.value == null) {
        print("Ready");
        Map commentToBeInserted = {
          "authorPic": globals.userProfile?["picture"]["data"]["url"],
          "authorName": globals.userProfile?["name"],
          "text": _commentController.text.trim(),
          "commentId": "comment_${NumberFormat("000").format(1)}",
          "authorId": globals.userProfile?["phone"],
          "createdAt": DateTime.now().millisecondsSinceEpoch,
        };
        await FirebaseDatabase.instanceFor(
          app: Firebase.app(),
          databaseURL: "https://wizzdriber-default-rtdb.asia-southeast1.firebasedatabase.app",
        )
            .ref()
            .child("wallPosts/$postID/postComments").child("comment_${NumberFormat("000").format(1)}")
            .set(commentToBeInserted);

        setState(() {
          _commentController.text = "";
        });
      }
      else {
        Map commentsList = event.snapshot.value as Map;
        Map commentToBeInserted = {
          "authorPic": globals.userProfile?["picture"]["data"]["url"],
          "authorName": globals.userProfile?["name"],
          "text": _commentController.text.trim(),
          "commentId": "comment_${NumberFormat("000").format(commentsList.length + 1)}",
          "authorId": globals.userProfile?["phone"],
          "createdAt": DateTime.now().millisecondsSinceEpoch,
        };
        await FirebaseDatabase.instanceFor(
          app: Firebase.app(),
          databaseURL: "https://wizzdriber-default-rtdb.asia-southeast1.firebasedatabase.app",
        )
            .ref()
            .child("wallPosts/$postID/postComments").child("comment_${NumberFormat("000").format(commentsList.length + 1)}")
            .set(commentToBeInserted);


        setState(() {
          minCommentsShow = commentsList.length + 1;
          _commentController.text = "";
        });

      }
    });

  }

}
