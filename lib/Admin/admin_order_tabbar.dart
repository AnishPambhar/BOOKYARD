import 'package:book_yard/Admin/admin_handover.dart';
import 'package:book_yard/Admin/admin_order_pending.dart';
import 'package:book_yard/Admin/payment.dart';
import 'package:flutter/material.dart';

import 'admin_cancel.dart';

class OrderManagement extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4, // Number of tabs
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xff73673d), // AppBar background color
          title: Text(
            'Order Management',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'Metropolis',
            ),
          ),
          bottom: TabBar(
            indicatorColor: Colors.white, // White underline for active tab
            labelColor: Colors.white, // Active tab text color
            unselectedLabelColor: Colors
                .white70, // Inactive tab text color with a bit of transparency
            labelStyle: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Metropolis',
            ), // Style for active tab text
            unselectedLabelStyle: TextStyle(
              fontSize: 14,
              fontFamily: 'Metropolis',
            ), // Style for inactive tab text
            tabs: [
              Tab(text: 'Pending Orders'),
              Tab(text: 'HandOver Orders'),
              Tab(text: 'Payment Orders'),
              Tab(text: 'Canceled Orders'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            AdminPendingOrdersPage(),
            AdminHandover(),
            Payment(),
            AdminCancel(),
          ],
        ),
      ),
    );
  }
}
