import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naval_longexam1/constants.dart';
import 'package:naval_longexam1/models/post.dart';
import 'package:naval_longexam1/models/user.dart';
import 'package:naval_longexam1/services/post_service.dart';
import 'package:naval_longexam1/services/user_service.dart';
import 'package:naval_longexam1/widgets/custom_text.dart';

import 'detail_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();
  final PostService _postService = PostService();

  User? _user;
  List<Post> _userPosts = [];
  bool _isLoadingUser = true;
  bool _isLoadingPosts = true;

  @override
  void initState() {
    super.initState();
    _loadProfileAndPosts();
  }

  Future<void> _loadProfileAndPosts() async {
    final user = await _userService.getSavedUser();

    if (!mounted) return;

    setState(() {
      _user = user;
      _isLoadingUser = false;
    });

    if (user != null) {
      final posts = await _postService.getPostsByUserId(user.id);
      if (!mounted) return;
      setState(() {
        _userPosts = posts;
        _isLoadingPosts = false;
      });
    } else {
      if (!mounted) return;
      setState(() => _isLoadingPosts = false);
    }
  }

  /* ================== PHOTO GRID ================== */
  Widget _buildPhotosGrid(BuildContext context) {
    // Dynamic DummyJSON image URLs replacing local asset paths
    final photos = [
      'https://cdn.dummyjson.com/products/images/beauty/Essence%20Mascara%20Lash%20Princess/1.png',
      'https://cdn.dummyjson.com/products/images/beauty/Eyeshadow%20Palette%20with%20Mirror/1.png',
      'https://cdn.dummyjson.com/products/images/beauty/Powder%20Canister/1.png',
      'https://cdn.dummyjson.com/products/images/beauty/Red%20Lipstick/1.png',
      'https://cdn.dummyjson.com/products/images/fragrances/Calvin%20Klein%20CK%20One/1.png',
      'https://cdn.dummyjson.com/products/images/fragrances/Chanel%20Coco%20Mademoiselle/1.png',
      'https://cdn.dummyjson.com/products/images/fragrances/Dior%20J\'adore/1.png',
      'https://cdn.dummyjson.com/products/images/fragrances/Dolce%20Shine%20Eau%20de%20Parfum/1.png',
      'https://cdn.dummyjson.com/products/images/fragrances/Gucci%20Bloom%20Eau%20de%20Puffume/1.png',
    ];

    return GridView.builder(
      padding: EdgeInsets.all(8.w),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: photos.length,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PhotoDetailScreen(imageUrl: photos[index]),
              ),
            );
          },
          child: CachedNetworkImage(
            imageUrl: photos[index],
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.grey[200],
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2, color: YEL_PINK),
              ),
            ),
            errorWidget: (_, __, ___) => Container(
              color: Colors.grey[300],
              child: const Icon(Icons.broken_image),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_isLoadingUser) {
      return const Center(child: CircularProgressIndicator());
    }

    final user = _user ??
        User(
          id: 1,
          username: 'annemariel',
          email: 'anne.naval@x.dummyjson.com',
          firstName: 'Anne Mariel',
          lastName: 'Naval',
          gender: 'female',
          image: 'https://dummyjson.com/icon/annemariel/128',
          accessToken: null,
          refreshToken: null,
        );

    final String displayName = user.fullName.isNotEmpty ? user.fullName : 'Anne Mariel Naval';
    const String coverImageUrl = 'https://cdn.dummyjson.com/products/images/beauty/Eyeshadow%20Palette%20with%20Mirror/1.png';

    return DefaultTabController(
      length: 3,
      child: Container(
        color: theme.scaffoldBackgroundColor,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /* ================== COVER & AVATAR HEADER ================== */
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 180.h,
                    width: double.infinity,
                    color: Colors.grey[300],
                    child: CachedNetworkImage(
                      imageUrl: coverImageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: Colors.grey[300]),
                      errorWidget: (context, url, error) => Container(color: Colors.grey[400]),
                    ),
                  ),
                  Positioned(
                    bottom: -45.h,
                    left: 20.w,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircleAvatar(
                          radius: 45.r,
                          backgroundColor: theme.scaffoldBackgroundColor,
                          child: CircleAvatar(
                            radius: 42.r,
                            backgroundColor: YEL_PINK,
                            backgroundImage: user.image.isNotEmpty ? CachedNetworkImageProvider(user.image) : null,
                            child: user.image.isEmpty
                                ? CustomText(
                                    text: displayName.isNotEmpty ? displayName[0].toUpperCase() : '?',
                                    color: Colors.white,
                                    fontSize: 24.sp,
                                    fontWeight: FontWeight.bold,
                                  )
                                : null,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            radius: 14.r,
                            backgroundColor: isDark ? Colors.grey[700] : Colors.grey[300],
                            child: Icon(
                              Icons.camera_alt,
                              size: 15.sp,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 50.h),

              /* ================== USER NAME & STATS ================== */
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: displayName,
                      fontWeight: FontWeight.bold,
                      fontSize: 20.sp,
                      color: theme.textTheme.bodyLarge?.color,
                    ),
                    SizedBox(height: 2.h),
                    CustomText(
                      text: '@${user.username}',
                      fontSize: 13.sp,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        CustomText(
                          text: '1M',
                          fontSize: 14.sp,
                          color: theme.textTheme.bodyLarge?.color,
                          fontWeight: FontWeight.bold,
                        ),
                        SizedBox(width: 4.w),
                        CustomText(
                          text: 'followers',
                          fontSize: 14.sp,
                          color: Colors.grey,
                        ),
                        SizedBox(width: 8.w),
                        Icon(
                          Icons.circle,
                          size: 4.sp,
                          color: Colors.grey,
                        ),
                        SizedBox(width: 8.w),
                        CustomText(
                          text: '1',
                          fontSize: 14.sp,
                          color: theme.textTheme.bodyLarge?.color,
                          fontWeight: FontWeight.bold,
                        ),
                        SizedBox(width: 4.w),
                        CustomText(
                          text: 'following',
                          fontSize: 14.sp,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 12.h),

              /* ================== TAB BAR ================== */
              TabBar(
                indicatorColor: YEL_PINK,
                tabs: [
                  Tab(
                    child: CustomText(
                      text: 'Posts',
                      fontSize: 14.sp,
                      color: theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                  Tab(
                    child: CustomText(
                      text: 'About',
                      fontSize: 14.sp,
                      color: theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                  Tab(
                    child: CustomText(
                      text: 'Photos',
                      fontSize: 14.sp,
                      color: theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                ],
              ),

              /* ================== TAB BAR VIEW ================== */
              SizedBox(
                height: 1200.h,
                child: TabBarView(
                  children: [
                    // Posts Tab
                    _isLoadingPosts
                        ? const Center(child: CircularProgressIndicator())
                        : _userPosts.isEmpty
                            ? ListView(
                                padding: EdgeInsets.all(12.w),
                                children: [
                                  ProfilePostCard(
                                    userName: displayName,
                                    timeAgo: 'Just now',
                                    userImage: user.image,
                                    post: Post.fromJson({
                                      'id': 1,
                                      'title': 'Hello',
                                      'body': 'Hellow everyone',
                                      'reactions': {'likes': 0, 'dislikes': 0},
                                      'views': 0,
                                      'userId': user.id,
                                    }),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                padding: EdgeInsets.all(12.w),
                                itemCount: _userPosts.length,
                                itemBuilder: (context, index) {
                                  final post = _userPosts[index];
                                  return ProfilePostCard(
                                    userName: displayName,
                                    timeAgo: 'Posted recently',
                                    userImage: user.image,
                                    post: post,
                                  );
                                },
                              ),

                    // About Tab
                    Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: 'User Information',
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: theme.textTheme.bodyLarge?.color,
                          ),
                          SizedBox(height: 12.h),
                          ListTile(
                            leading: const Icon(Icons.email, color: YEL_PINK),
                            title: const Text('Email'),
                            subtitle: Text(user.email),
                          ),
                          ListTile(
                            leading: const Icon(Icons.person, color: YEL_PINK),
                            title: const Text('Gender'),
                            subtitle: Text(user.gender),
                          ),
                          ListTile(
                            leading: const Icon(Icons.badge, color: YEL_PINK),
                            title: const Text('User ID'),
                            subtitle: Text('#${user.id}'),
                          ),
                        ],
                      ),
                    ),

                    // Photos Tab
                    _buildPhotosGrid(context),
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

/* ================== STATEFUL PROFILE POST CARD ================== */
class ProfilePostCard extends StatefulWidget {
  final String userName;
  final String timeAgo;
  final String userImage;
  final Post post;

  const ProfilePostCard({
    super.key,
    required this.userName,
    required this.timeAgo,
    required this.userImage,
    required this.post,
  });

  @override
  State<ProfilePostCard> createState() => _ProfilePostCardState();
}

class _ProfilePostCardState extends State<ProfilePostCard> {
  late int _likesCount;
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _likesCount = widget.post.likes;
  }

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
      _likesCount += _isLiked ? 1 : -1;
    });
  }

  void _navigateToDetail() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(
          postId: widget.post.id,
          userId: widget.post.userId,
          userName: widget.userName,
          postContent: widget.post.body,
          date: widget.timeAgo,
          numOfLikes: _likesCount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      color: theme.cardColor,
      margin: EdgeInsets.only(bottom: 12.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Post Header
          Padding(
            padding: EdgeInsets.all(12.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20.r,
                      backgroundColor: YEL_PINK,
                      backgroundImage: widget.userImage.isNotEmpty
                          ? CachedNetworkImageProvider(widget.userImage)
                          : null,
                      child: widget.userImage.isEmpty
                          ? CustomText(
                              text: widget.userName.isNotEmpty
                                  ? widget.userName[0].toUpperCase()
                                  : '?',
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
                          text: widget.userName,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                        Row(
                          children: [
                            CustomText(
                              text: widget.timeAgo,
                              fontSize: 12.sp,
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                            SizedBox(width: 5.w),
                            Icon(
                              Icons.public,
                              size: 12.sp,
                              color: Colors.grey,
                            ),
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
          // Post Content
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: CustomText(
              text: widget.post.body,
              fontSize: 14.sp,
              color: theme.textTheme.bodyMedium?.color,
            ),
          ),
          SizedBox(height: 12.h),
          // Post Actions Stats Bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Row(
              children: [
                Icon(
                  Icons.thumb_up,
                  size: 16.sp,
                  color: YEL_PINK,
                ),
                SizedBox(width: 5.w),
                CustomText(
                  text: '$_likesCount',
                  fontSize: 12.sp,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ],
            ),
          ),
          Divider(height: 20.h),
          // Action Buttons Bar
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
                        _isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                        size: 20.sp,
                        color: _isLiked ? YEL_PINK : Colors.grey[700],
                      ),
                      SizedBox(width: 5.w),
                      CustomText(
                        text: '$_likesCount',
                        fontSize: 13.sp,
                        color: _isLiked ? YEL_PINK : Colors.grey[700],
                        fontWeight: _isLiked ? FontWeight.bold : FontWeight.normal,
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: _navigateToDetail,
                  child: Row(
                    children: [
                      Icon(Icons.comment_outlined, size: 20.sp, color: Colors.grey[700]),
                      SizedBox(width: 5.w),
                      CustomText(
                        text: 'Comment',
                        fontSize: 13.sp,
                        color: Colors.grey[700],
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () {},
                  child: Row(
                    children: [
                      Icon(Icons.share_outlined, size: 20.sp, color: Colors.grey[700]),
                      SizedBox(width: 5.w),
                      CustomText(
                        text: 'Share',
                        fontSize: 13.sp,
                        color: Colors.grey[700],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          Divider(height: 1.h),
          // Comment Bar Input Prompt
          Padding(
            padding: EdgeInsets.all(12.w),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16.r,
                  backgroundColor:YEL_PINK,
                  child: CustomText(
                    text: widget.userName.isNotEmpty ? widget.userName[0].toUpperCase() : '?',
                    color: Colors.white,
                    fontSize: 11.sp,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: GestureDetector(
                    onTap: _navigateToDetail,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.grey[200],
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: CustomText(
                        text: 'Write a comment...',
                        fontSize: 13.sp,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              left: 12.w,
              bottom: 8.h,
            ),
            child: TextButton(
              onPressed: _navigateToDetail,
              child: CustomText(
                text: 'View comments',
                fontSize: 13.sp,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ================== PHOTO VIEW ================== */
class PhotoDetailScreen extends StatelessWidget {
  final String imageUrl;
  const PhotoDetailScreen({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.contain,
          placeholder: (context, url) => const CircularProgressIndicator(color: Colors.white),
          errorWidget: (_, __, ___) => const Icon(
            Icons.broken_image,
            color: Colors.white,
            size: 50,
          ),
        ),
      ),
    );
  }
}