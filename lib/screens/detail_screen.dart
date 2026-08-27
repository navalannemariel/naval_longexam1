import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naval_longexam1/constants.dart';
import 'package:naval_longexam1/models/comment.dart';
import 'package:naval_longexam1/services/comment_service.dart';
import 'package:naval_longexam1/widgets/custom_text.dart';

class DetailScreen extends StatefulWidget {
  final int postId;
  final int userId;
  final String userName;
  final String postContent;
  final String date;
  final int numOfLikes;
  final String imageUrl;
  final String profileImageUrl;

  const DetailScreen({
    super.key,
    this.postId = 1,
    this.userId = 1,
    required this.userName,
    required this.postContent,
    required this.date,
    required this.numOfLikes,
    this.imageUrl = '',
    this.profileImageUrl = '',
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final CommentService _commentService = CommentService();
  final TextEditingController _commentController = TextEditingController();

  List<Comment> _comments = [];
  bool _isLoadingComments = true;
  late int _likesCount;
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _likesCount = widget.numOfLikes;
    _fetchComments();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _fetchComments() async {
    try {
      final comments = await _commentService.getCommentsByPost(widget.postId);
      if (!mounted) return;
      setState(() {
        _comments = comments;
        _isLoadingComments = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingComments = false);
    }
  }

  Future<void> _addComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final newComment = await _commentService.addComment(
      widget.postId,
      widget.userId,
      text,
    );

    if (!mounted) return;

    setState(() {
      _comments.insert(
        0,
        newComment ??
            Comment(
              id: DateTime.now().millisecondsSinceEpoch,
              body: text,
              postId: widget.postId,
              userId: widget.userId,
              username: widget.userName,
            ),
      );
      _commentController.clear();
    });
  }

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
      _likesCount += _isLiked ? 1 : -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.scaffoldBackgroundColor,
        elevation: 1,
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : Colors.black,
        ),
        title: CustomText(
          text: widget.userName,
          color: isDark ? Colors.white : Colors.black,
          fontWeight: FontWeight.bold,
          fontSize: 18.sp,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // FEATURED TOP NETWORK IMAGE
                    if (widget.imageUrl.isNotEmpty)
                      Image.network(
                        widget.imageUrl,
                        height: 220.h,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 180.h,
                          color: isDark ? Colors.grey[800] : Colors.grey[200],
                          child: const Center(child: Icon(Icons.broken_image)),
                        ),
                      ),

                    Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // AUTHOR HEADER ROW
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20.r,
                                    backgroundColor: YEL_PINK,
                                    backgroundImage: widget.profileImageUrl.isNotEmpty
                                        ? NetworkImage(widget.profileImageUrl)
                                        : null,
                                    child: widget.profileImageUrl.isEmpty
                                        ? CustomText(
                                            text: widget.userName.isNotEmpty
                                                ? widget.userName[0].toUpperCase()
                                                : 'U',
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          )
                                        : null,
                                  ),
                                  SizedBox(width: 12.w),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text: widget.userName,
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.bold,
                                        color: theme.textTheme.bodyLarge?.color,
                                      ),
                                      CustomText(
                                        text: 'Post',
                                        fontSize: 12.sp,
                                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                                      ),
                                      CustomText(
                                        text: widget.date,
                                        fontSize: 12.sp,
                                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: const Icon(Icons.more_horiz),
                                onPressed: () {},
                              ),
                            ],
                          ),

                          SizedBox(height: 16.h),

                          // POST BODY TEXT
                          CustomText(
                            text: widget.postContent,
                            fontSize: 15.sp,
                            color: theme.textTheme.bodyMedium?.color,
                          ),

                          SizedBox(height: 16.h),

                          // LIKES STATS ROW
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 9.r,
                                backgroundColor: Colors.blue,
                                child: Icon(Icons.thumb_up, size: 10.sp, color: Colors.white),
                              ),
                              SizedBox(width: 6.w),
                              CustomText(
                                text: '$_likesCount',
                                fontSize: 13.sp,
                                color: isDark ? Colors.grey[400] : Colors.grey[600],
                              ),
                            ],
                          ),

                          const Divider(height: 24),

                          // INTERACTIVE ACTION BUTTONS
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              InkWell(
                                onTap: _toggleLike,
                                child: Row(
                                  children: [
                                    Icon(
                                      _isLiked ? Icons.thumb_up : Icons.thumb_up_alt_outlined,
                                      color: _isLiked ? YEL_PINK : Colors.purple[300],
                                      size: 18.sp,
                                    ),
                                    SizedBox(width: 6.w),
                                    CustomText(
                                      text: 'Like',
                                      color: _isLiked ? YEL_PINK : Colors.purple[300],
                                      fontSize: 13.sp,
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  Icon(Icons.comment_outlined, color: Colors.purple[300], size: 18.sp),
                                  SizedBox(width: 6.w),
                                  CustomText(
                                    text: 'Comment',
                                    color: Colors.purple[300],
                                    fontSize: 13.sp,
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Icon(Icons.share_outlined, color: Colors.purple[300], size: 18.sp),
                                  SizedBox(width: 6.w),
                                  CustomText(
                                    text: 'Share',
                                    color: Colors.purple[300],
                                    fontSize: 13.sp,
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const Divider(height: 24),

                          // COMMENTS LIST
                          CustomText(
                            text: "Comments",
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: theme.textTheme.bodyLarge?.color,
                          ),

                          SizedBox(height: 12.h),

                          if (_isLoadingComments)
                            const Center(child: CircularProgressIndicator())
                          else if (_comments.isEmpty)
                            CustomText(
                              text: "No comments yet.",
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                              fontSize: 12.sp,
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _comments.length,
                              separatorBuilder: (context, index) => const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final comment = _comments[index];
                                return ListTile(
                                  contentPadding: EdgeInsets.symmetric(vertical: 4.h),
                                  title: CustomText(
                                    text: comment.username,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.sp,
                                    color: theme.textTheme.bodyLarge?.color,
                                  ),
                                  subtitle: CustomText(
                                    text: comment.body,
                                    fontSize: 12.sp,
                                    color: theme.textTheme.bodyMedium?.color,
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // COMMENT INPUT BAR
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: theme.cardColor,
                border: Border(
                  top: BorderSide(
                    color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                      decoration: InputDecoration(
                        hintText: "Add a comment...",
                        hintStyle: TextStyle(
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: YEL_PINK),
                    onPressed: _addComment,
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