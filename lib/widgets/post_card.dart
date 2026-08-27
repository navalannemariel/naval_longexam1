import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naval_longexam1/constants.dart';
import 'package:naval_longexam1/widgets/custom_text.dart';

class NewsFeedCard extends StatefulWidget {
  final int postId;
  final int userId;
  final String profileName;
  final String profileImage;
  final String postDate;
  final String postContent;
  final int numOfLikes;
  final String imagePath;
  final VoidCallback? onTap;

  const NewsFeedCard({
    super.key,
    required this.postId,
    required this.userId,
    required this.profileName,
    this.profileImage = '',
    required this.postDate,
    required this.postContent,
    required this.numOfLikes,
    required this.imagePath,
    this.onTap,
  });

  @override
  State<NewsFeedCard> createState() => _NewsFeedCardState();
}

class _NewsFeedCardState extends State<NewsFeedCard> {
  late int likesCount;
  bool isLiked = false;

  @override
  void initState() {
    super.initState();
    likesCount = widget.numOfLikes;
  }

  void _toggleLike() {
    setState(() {
      isLiked = !isLiked;
      likesCount += isLiked ? 1 : -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      color: theme.cardColor,
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 0,
      child: InkWell(
        onTap: widget.onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER ROW
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20.r,
                          backgroundColor: YEL_PINK,
                          backgroundImage: widget.profileImage.isNotEmpty
                              ? NetworkImage(widget.profileImage)
                              : null,
                          child: widget.profileImage.isEmpty
                              ? CustomText(
                                  text: widget.profileName.isNotEmpty
                                      ? widget.profileName[0].toUpperCase()
                                      : 'U',
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                )
                              : null,
                        ),
                        SizedBox(width: 10.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: widget.profileName,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: theme.textTheme.bodyLarge?.color,
                            ),
                            Row(
                              children: [
                                CustomText(
                                  text: widget.postDate,
                                  fontSize: 11.sp,
                                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                                ),
                                SizedBox(width: 4.w),
                                Icon(Icons.public, size: 11.sp, color: Colors.grey),
                              ],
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
              ),

              SizedBox(height: 6.h),

              // POST CONTENT
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: CustomText(
                  text: widget.postContent,
                  fontSize: 13.sp,
                  color: theme.textTheme.bodyMedium?.color,
                ),
              ),

              SizedBox(height: 8.h),

              // DUMMYJSON NETWORK IMAGE (WRAPPED WITH GESTURE DETECTOR FOR TAP LOGIC)
              if (widget.imagePath.isNotEmpty) ...[
                GestureDetector(
                  onTap: widget.onTap,
                  child: Image.network(
                    widget.imagePath,
                    height: 180.h,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 150.h,
                      color: isDark ? Colors.grey[800] : Colors.grey[200],
                      child: const Center(child: Icon(Icons.broken_image)),
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
              ],

              // LIKES STATS BAR
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 8.r,
                      backgroundColor: Colors.blue,
                      child: Icon(Icons.thumb_up, size: 9.sp, color: Colors.white),
                    ),
                    SizedBox(width: 6.w),
                    CustomText(
                      text: '$likesCount',
                      fontSize: 11.sp,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ],
                ),
              ),

              Divider(height: 16.h),

              // ACTION BUTTONS
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    InkWell(
                      onTap: _toggleLike,
                      child: Row(
                        children: [
                          Icon(
                            isLiked ? Icons.thumb_up : Icons.thumb_up_alt_outlined,
                            size: 18.sp,
                            color: isLiked ? YEL_PINK : Colors.grey[600],
                          ),
                          SizedBox(width: 6.w),
                          CustomText(
                            text: 'Like',
                            fontSize: 12.sp,
                            color: isLiked ? YEL_PINK : Colors.grey[600],
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: widget.onTap,
                      child: Row(
                        children: [
                          Icon(Icons.comment_outlined, size: 18.sp, color: Colors.grey[600]),
                          SizedBox(width: 6.w),
                          CustomText(
                            text: 'Comment',
                            fontSize: 12.sp,
                            color: Colors.grey[600],
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {},
                      child: Row(
                        children: [
                          Icon(Icons.share_outlined, size: 18.sp, color: Colors.grey[600]),
                          SizedBox(width: 6.w),
                          CustomText(
                            text: 'Share',
                            fontSize: 12.sp,
                            color: Colors.grey[600],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CarouselPostCard extends StatelessWidget {
  final String author;
  final String date;
  final String description;
  final String title;
  final String imagePath;
  final VoidCallback? onTap;

  const CarouselPostCard({
    super.key,
    required this.author,
    required this.date,
    required this.description,
    required this.title,
    required this.imagePath,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 6.w),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 14.r,
                      backgroundColor: YEL_PINK,
                      child: Icon(Icons.campaign, color: Colors.white, size: 14.sp),
                    ),
                    SizedBox(width: 8.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: author,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                        CustomText(
                          text: date,
                          fontSize: 10.sp,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ],
                ),
                Icon(Icons.more_horiz, color: Colors.grey, size: 18.sp),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: CustomText(
              text: description,
              fontSize: 11.sp,
              color: theme.textTheme.bodyMedium?.color,
            ),
          ),
          SizedBox(height: 6.h),
          GestureDetector(
            onTap: onTap,
            child: ClipRRect(
              child: Image.network(
                imagePath,
                height: 110.h,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 110.h,
                  color: Colors.grey[300],
                  child: const Icon(Icons.broken_image),
                ),
              ),
            ),
          ),
          SizedBox(height: 4.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        text: 'MORE DETAILS',
                        fontSize: 9.sp,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                      CustomText(
                        text: title,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: theme.textTheme.bodyLarge?.color,
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: onTap,
                  child: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F3238),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      Icons.arrow_forward,
                      color: Colors.white,
                      size: 14.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}