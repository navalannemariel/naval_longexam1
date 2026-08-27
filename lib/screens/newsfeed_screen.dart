import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naval_longexam1/models/post.dart';
import 'package:naval_longexam1/models/user.dart';
import 'package:naval_longexam1/screens/detail_screen.dart';
import 'package:naval_longexam1/services/post_service.dart';
import 'package:naval_longexam1/services/user_service.dart';

import '../widgets/post_card.dart';

class NewsFeedScreen extends StatefulWidget {
  const NewsFeedScreen({super.key});

  @override
  State<NewsFeedScreen> createState() => _NewsFeedScreenState();
}

class _NewsFeedScreenState extends State<NewsFeedScreen> {
  final PostService _postService = PostService();
  final UserService _userService = UserService();
  final ScrollController _scrollController = ScrollController();

  final List<Post> _posts = [];
  final Map<int, User> _userMap = {};

  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _skip = 0;
  final int _limit = 10;

  final List<Map<String, String>> _carouselItems = [
    {
      'author': 'Featured Promo',
      'date': 'Sponsored · Public',
      'description': 'Discover the latest mobile development trends and updates!',
      'title': 'EXPLORE FLUTTER',
      'image': 'https://dummyjson.com/image/360x180/004080/ffffff?text=Flutter+Promo',
    },
    {
      'author': 'Campus Highlights',
      'date': 'Featured · Public',
      'description': 'Stay connected with upcoming student events and activities.',
      'title': 'STUDENT NEWS',
      'image': 'https://dummyjson.com/image/360x180/008080/ffffff?text=Student+News',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        _hasMore) {
      _loadMorePosts();
    }
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _skip = 0;
      _posts.clear();
    });

    try {
      final posts = await _postService.getPosts(limit: _limit, skip: _skip);
      await _fetchUsersForPosts(posts);

      if (!mounted) return;
      setState(() {
        _posts.addAll(posts);
        _isLoading = false;
        _skip += _limit;
        if (posts.length < _limit) {
          _hasMore = false;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMorePosts() async {
    setState(() => _isLoadingMore = true);

    try {
      final newPosts = await _postService.getPosts(limit: _limit, skip: _skip);
      await _fetchUsersForPosts(newPosts);

      if (!mounted) return;
      setState(() {
        _posts.addAll(newPosts);
        _isLoadingMore = false;
        _skip += _limit;
        if (newPosts.length < _limit) {
          _hasMore = false;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _fetchUsersForPosts(List<Post> posts) async {
    for (var post in posts) {
      if (!_userMap.containsKey(post.userId)) {
        final user = await _userService.getUserById(post.userId);
        if (user != null) {
          _userMap[post.userId] = user;
        }
      }
    }
  }

  void _navigateToDetail({
    required int postId,
    required int userId,
    required String userName,
    required String content,
    required String date,
    required int likes,
    required String imagePath,
    required String profileImage,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(
          postId: postId,
          userId: userId,
          userName: userName,
          postContent: content,
          date: date,
          numOfLikes: likes,
          imageUrl: imagePath,
          profileImageUrl: profileImage,
        ),
      ),
    );
  }

  Widget _buildCarouselSection(ThemeData theme) {
    final PageController carouselController = PageController(viewportFraction: 0.88);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
          child: Text(
            'Advertisement/Promotion',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: theme.textTheme.bodyLarge?.color,
            ),
          ),
        ),
        SizedBox(
          height: 240.h,
          child: PageView.builder(
            controller: carouselController,
            itemCount: _carouselItems.length,
            itemBuilder: (context, index) {
              final item = _carouselItems[index];
              return CarouselPostCard(
                author: item['author']!,
                date: item['date']!,
                description: item['description']!,
                title: item['title']!,
                imagePath: item['image']!,
                onTap: () {
                  _navigateToDetail(
                    postId: 990 + index,
                    userId: 1,
                    userName: item['author']!,
                    content: item['description']!,
                    date: item['date']!,
                    likes: 120,
                    imagePath: item['image']!,
                    profileImage: '',
                  );
                },
              );
            },
          ),
        ),
        SizedBox(height: 12.h),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadInitialData,
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.symmetric(vertical: 8.h),
        itemCount: _posts.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _posts.length) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: const Center(child: CircularProgressIndicator()),
            );
          }

          final post = _posts[index];
          final dummyUser = _userMap[post.userId];
          final authorName = (dummyUser != null && dummyUser.fullName.isNotEmpty)
              ? dummyUser.fullName
              : 'User #${post.userId}';
          final profileImage = dummyUser?.image ?? '';

          // DummyJSON image generated per post ID
          final postImageUrl = 'https://dummyjson.com/image/400x200/004080/ffffff?text=Post+${post.id}';

          final isPromoTurn = (index == 0) || (index % 5 == 0);

          return Column(
            children: [
              if (isPromoTurn) _buildCarouselSection(theme),
              NewsFeedCard(
                postId: post.id,
                userId: post.userId,
                profileName: authorName,
                profileImage: profileImage,
                postDate: 'October 11 · Public',
                postContent: post.body,
                numOfLikes: post.likes,
                imagePath: postImageUrl,
                onTap: () {
                  _navigateToDetail(
                    postId: post.id,
                    userId: post.userId,
                    userName: authorName,
                    content: post.body,
                    date: 'October 11',
                    likes: post.likes,
                    imagePath: postImageUrl,
                    profileImage: profileImage,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}