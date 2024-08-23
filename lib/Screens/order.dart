import 'package:flutter/material.dart';

class MyOrdersPage extends StatefulWidget {
  @override
  _MyOrdersPageState createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  final List<OrderItem> orders = [
    OrderItem(
      imageUrl:
          'https://via.placeholder.com/50', // Replace with actual image URL
      title: 'Flutter Development for Beginners',
      author: 'John Doe',
      publisher: 'Tech Books Publishing',
      status: 'Completed',
    ),
    OrderItem(
      imageUrl:
          'https://via.placeholder.com/50', // Replace with actual image URL
      title: 'Advanced Dart Programming',
      author: 'Jane Smith',
      publisher: 'Code Master Publishing',
      status: 'Completed',
    ),
    OrderItem(
      imageUrl:
          'https://via.placeholder.com/50', // Replace with actual image URL
      title: 'Mobile App Design Best Practices',
      author: 'Michael Lee',
      publisher: 'Design Press',
      status: 'Pending',
    ),
    OrderItem(
      imageUrl:
          'https://via.placeholder.com/50', // Replace with actual image URL
      title: 'Effective UI/UX Strategies',
      author: 'Anna Johnson',
      publisher: 'Creative Minds Publishing',
      status: 'Completed',
    ),
    OrderItem(
      imageUrl:
          'https://via.placeholder.com/50', // Replace with actual image URL
      title: 'Understanding Databases',
      author: 'Chris Brown',
      publisher: 'DataWorks Publishing',
      status: 'Pending',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xff73673d),
        leading: IconButton(
          icon: Icon(Icons.arrow_back,color: Colors.white,),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'My Orders',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'Metropolis',
            color: Colors.white,
            fontSize: 24,
          ),
        ),
      ),

      body: ListView.builder(
        itemCount: orders.length,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey))),
            child: ListTile(
              leading: Image.network(orders[index].imageUrl),
              title: Text(orders[index].title,style: TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Metropolis',),),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Author: ${orders[index].author}'),
                  Text('Publisher: ${orders[index].publisher}'),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        color: orders[index].status == 'Completed'
                            ? Colors.green
                            : Colors.red,
                        size: 10,
                      ),
                      SizedBox(width: 8),
                      Text(orders[index].status),
                    ],
                  ),
                ],
              ),
              trailing: Icon(Icons.arrow_forward_ios),
            ),
          );
        },
      ),
    );
  }
}

class OrderItem {
  final String imageUrl;
  final String title;
  final String author;
  final String publisher;
  final String status;

  OrderItem({
    required this.imageUrl,
    required this.title,
    required this.author,
    required this.publisher,
    required this.status,
  });
}
