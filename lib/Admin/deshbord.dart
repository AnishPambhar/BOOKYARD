import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class Dashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Key Metrics',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xff73673d),
                fontFamily: 'Metropolis', // Use Metropolis font
              ),
            ),
            SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildMetricCard('Total Books Sold', '240'),
                  SizedBox(width: 10),
                  _buildMetricCard('Total Revenue', '\$12,000'),
                  SizedBox(width: 10),
                  _buildMetricCard('Pending Orders', '15'),
                ],
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Sales & Activity',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xff73673d),
                fontFamily: 'Metropolis',
              ),
            ),
            SizedBox(height: 10),
            Container(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 20,
                  barGroups: [
                    BarChartGroupData(
                      x: 1,
                      barRods: [
                        BarChartRodData(
                          toY: 8,
                          color: Color(0xff73673d),
                          width: 15,
                        )
                      ],
                    ),
                    BarChartGroupData(
                      x: 2,
                      barRods: [
                        BarChartRodData(
                          toY: 12,
                          color: Color(0xff73673d),
                          width: 15,
                        )
                      ],
                    ),
                    BarChartGroupData(
                      x: 3,
                      barRods: [
                        BarChartRodData(
                          toY: 5,
                          color: Color(0xff73673d),
                          width: 15,
                        )
                      ],
                    ),
                    BarChartGroupData(
                      x: 4,
                      barRods: [
                        BarChartRodData(
                          toY: 15,
                          color: Color(0xff73673d),
                          width: 15,
                        )
                      ],
                    ),
                  ],
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          switch (value.toInt()) {
                            case 1:
                              return Text('Mon', style: TextStyle(fontFamily: 'Metropolis'));
                            case 2:
                              return Text('Tue', style: TextStyle(fontFamily: 'Metropolis'));
                            case 3:
                              return Text('Wed', style: TextStyle(fontFamily: 'Metropolis'));
                            case 4:
                              return Text('Thu', style: TextStyle(fontFamily: 'Metropolis'));
                            default:
                              return Text('');
                          }
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: 5,
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: false,
                  ),
                  gridData: FlGridData(show: true),
                ),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Recent Activities',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xff73673d),
                fontFamily: 'Metropolis',
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: ListView(
                children: [
                  _buildRecentActivity('New book uploaded: "Flutter for Beginners"'),
                  _buildRecentActivity('Order #123 marked as Completed'),
                  _buildRecentActivity('User John Doe signed up'),
                  _buildRecentActivity('Book "Advanced Dart" sold'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String title, String value) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xff73673d),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'Metropolis',
            ),
          ),
          SizedBox(height: 5),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
              fontFamily: 'Metropolis',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity(String activity) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: Icon(Icons.notifications, color: Color(0xff73673d)),
        title: Text(activity, style: TextStyle(fontFamily: 'Metropolis')),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xff73673d)),
      ),
    );
  }
}
