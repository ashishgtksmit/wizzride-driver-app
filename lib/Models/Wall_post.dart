class WallPost
{
  String? postId;
  List? postPicsList;
  String? authorName;
  String? authorPic;
  String? content;
  int? createdAt;
  List? commentsList;
  List? likesList;


  WallPost({
    this.postId,
    this.postPicsList,
    this.authorName,
    this.authorPic,
    this.content,
    this.createdAt,
    this.commentsList,
    this.likesList,
  });
}


class Pic
{
  String? url;

  Pic({
    this.url,
  });
}


class PostLike
{
  String? personContact;

  PostLike({
    this.personContact,
  });
}

class PostComment
{
  String? commentId;
  String? authorContact;
  String? authorName;
  String? authorPic;
  int? createdAt;
  String? text;

  PostComment({
    this.commentId,
    this.authorContact,
    this.authorName,
    this.authorPic,
    this.createdAt,
    this.text,
  });
}