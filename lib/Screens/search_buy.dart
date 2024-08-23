import 'package:flutter/material.dart';

class SearchBuy extends StatefulWidget {
  const SearchBuy({Key? key}) : super(key: key);

  @override
  State<SearchBuy> createState() => _SearchBuyState();
}

class _SearchBuyState extends State<SearchBuy> {
  bool _isSearching = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 40, left: 20, right: 20),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _isSearching = true;
                });
              },
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: 300),
                child: _isSearching
                    ? Container(
                  key: ValueKey(1),
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(color: Color(0xff73673d)),
                    // boxShadow: [
                    //   BoxShadow(
                    //     color: Colors.grey.withOpacity(0.5),
                    //     spreadRadius: 3,
                    //     blurRadius: 3,
                    //     offset: Offset(0, 1),
                    //   ),
                    // ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 20),
                          child: TextField(
                            autofocus: true,
                            decoration: InputDecoration(
                              hintText: "Search here",
                              hintStyle: TextStyle(
                                fontSize: 18,
                              ),
                              border: InputBorder.none,
                            ),
                            onSubmitted: (value) {
                              setState(() {
                                _isSearching = false;
                              });
                            },
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 20),
                        child: Icon(
                          Icons.mic,
                          color: Color(0xff73673d),
                        ),
                      ),
                    ],
                  ),
                )
                    : Container(
                  key: ValueKey(0),
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 3,
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset("assets/book.png"),
                          SizedBox(width: 10),
                          Text(
                            "Search here",
                            style: TextStyle(
                                color: Colors.grey[500], fontSize: 18),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 20),
                        child: Icon(
                          Icons.mic,
                          color: Color(0xff73673d),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Padding(
          //   padding: const EdgeInsets.only(top: 20, right: 10, left: 10),
          //   child: Divider(
          //     thickness: 2,
          //     color: Colors.grey,
          //   ),
          // ),
          Expanded(
            child: Center(
              child: Image.asset("assets/research.png",height: MediaQuery.of(context).size.height * 0.12,color: Colors.grey[600],)
            ),
          ),
        ],
      ),
    );
  }
}
