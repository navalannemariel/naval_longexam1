import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../widgets/custom_info.dart' as notif;
import 'detail_screen.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final List<Map<String, dynamic>> notifications = [
    {
      'name': 'eggie',
      'post': 'Commented on your post.',
      'description': '5 minutes ago',
      'postContent': 'New semester, new beginnings! Ready to learn Flutter.',
      'date': 'October 11',
      'numOfLikes': 160,
      'imageUrl': 'assets/images/post1.jpg',
      'profileImageUrl': '',
    },
    {
      'name': 'teddy',
      'post': 'Liked your photo.',
      'description': 'Just now',
      'postContent': 'Holiday season with National University!',
      'date': 'December 2',
      'numOfLikes': 450,
      'imageUrl': 'assets/images/post2.jpg',
      'profileImageUrl': '',
    },
    {
      'name': 'spike',
      'post': 'Invited you to a group.',
      'description': 'Check out the new project.',
      'postContent': 'Good luck to everyone taking the exam tomorrow!',
      'date': 'Just Now',
      'numOfLikes': 25,
      'imageUrl': '',
      'profileImageUrl': '',
    },
    {
      'name': 'BFF',
      'post': 'Mentioned you in a post.',
      'description': 'Anne Mariel Naval, review this now! (1 hour ago)',
      'postContent': 'Reminder: Please be on time.',
      'date': '1 hour ago',
      'numOfLikes': 12,
      'imageUrl': '',
      'profileImageUrl': '',
    },
    {
      'name': 'Some friend',
      'post': 'Shared your post.',
      'description': 'Shared with 10 friends.',
      'postContent': 'Check out this amazing content!',
      'date': '2 hours ago',
      'numOfLikes': 35,
      'imageUrl': 'assets/images/post3.png',
      'profileImageUrl': '',
    },
    {
      'name': 'CNN',
      'post': 'Posted a new update.',
      'description': 'Corrupt in the city. (3 hours ago)',
      'postContent': 'Breaking news about recent developments.',
      'date': '3 hours ago',
      'numOfLikes': 890,
      'imageUrl': '',
      'profileImageUrl': '',
    },
    {
      'name': 'Mobile Gamer',
      'post': 'Sent a friend request.',
      'description': '2 days ago',
      'postContent': 'Let\'s play together soon!',
      'date': '2 days ago',
      'numOfLikes': 5,
      'imageUrl': '',
      'profileImageUrl': '',
    },
    {
      'name': 'National University',
      'post': 'Posted a new event.',
      'description': 'See upcoming orientation.',
      'postContent': 'Congratulations to all graduates! We are so proud of you.',
      'date': 'Yesterday',
      'numOfLikes': 890,
      'imageUrl': 'assets/images/post2.jpg',
      'profileImageUrl': '',
    },
    {
      'name': 'New Tropa',
      'post': 'Started following you.',
      'description': 'Welcome them back!',
      'postContent': 'Excited to connect with you!',
      'date': '3 days ago',
      'numOfLikes': 8,
      'imageUrl': '',
      'profileImageUrl': '',
    },
    {
      'name': 'SJBPS',
      'post': 'Wrote on your timeline.',
      'description': 'Happy Birthday wishes! (Yesterday)',
      'postContent': 'Wishing you all the best on your special day!',
      'date': 'Yesterday',
      'numOfLikes': 45,
      'imageUrl': '',
      'profileImageUrl': '',
    },
  ];

  void _navigateToDetail(Map<String, dynamic> notification) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(
          userName: notification['name'] ?? '',
          postContent: notification['postContent'] ?? '',
          date: notification['date'] ?? '',
          numOfLikes: notification['numOfLikes'] ?? 0,
          imageUrl: notification['imageUrl'] ?? '',
          profileImageUrl: notification['profileImageUrl'] ?? '',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: theme.scaffoldBackgroundColor,
      width: ScreenUtil().screenWidth,
      child: ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[index];
          return Column(
            children: [
              notif.CustomInformation(
                name: notification['name']!,
                post: notification['post']!,
                description: notification['description']!,
                onTap: () => _navigateToDetail(notification),
              ),
              Divider(
                height: 1,
                thickness: 0.5,
                color: theme.dividerColor,
              ),
            ],
          );
        },
      ),
    );
  }
}