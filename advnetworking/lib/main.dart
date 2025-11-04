// ignore_for_file: avoid_print

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: Homepage(key: Key('homepage')),
    );
  }
}

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  bool _isLoading = false;
  TextEditingController taskController = TextEditingController();
  final url = 'https://crudcrud.com/api/248de99dd76f423bb9875adbdf5c6b12/tasks';
  final Dio _dio = Dio();
  List<dynamic> tasks = [];

  Future<List<dynamic>> getData() async {
    _isLoading = true;
    setState(() {});
    try {
      final response = await _dio.get(url);

      // if data already a List, use it. If it's a String, decode.
      if (response.data is String) {
        tasks = jsonDecode(response.data) as List<dynamic>;
      } else if (response.data is List) {
        tasks = List<dynamic>.from(response.data);
      } else if (response.data is Map) {
        // sometimes API returns single object
        tasks = [response.data];
      } else {
        tasks = [];
      }

      _isLoading = false;
      setState(() {});
      return tasks;
    } catch (e, st) {
      _isLoading = false;
      print('Failed to fetch Data ::::::::::::::::: $e');
      print(st);
      setState(() {});
      return [];
    }
  }

  Future<void> postData() async {
    try {
      final res = await _dio.post(url, data: {'task': taskController.text});
      if (res.statusCode! >= 200 && res.statusCode! <= 300) {
        _isLoading = false;
        taskController.clear();
        _successDialog(message: 'Task added successfully');
      }
    } catch (e) {
      print('Failed to add task ::::::::::::::::: $e');
    }
  }

  _showAddTaskDialog() {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add Task'),
          actions: [
            TextField(autofocus: true, controller: taskController),
            SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    postData();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent,
                    foregroundColor: Colors.black,
                  ),
                  child: Text('Add'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('close'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  _successDialog({required String message}) {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Success'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        title: Text('Advance Networking'),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(
                    tasks[index]['title'] ?? tasks[index]['task'] ?? 'No Title',
                  ),
                );
              },
            ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          ElevatedButton(
            onPressed: () => _showAddTaskDialog(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.greenAccent,
            ),
            child: Text('Add Task'),
          ),
          ElevatedButton(
            onPressed: () => getData(),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent),
            child: Text('Get Data'),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
