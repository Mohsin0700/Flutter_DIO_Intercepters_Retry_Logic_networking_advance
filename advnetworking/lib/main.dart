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
    setState(() => _isLoading = true);

    const int maxTries = 3;
    int attempt = 0;

    while (attempt < maxTries) {
      attempt++;
      print('Trying Attempt: $attempt');

      try {
        final response = await _dio.get(url);

        // parse response
        if (response.data is String) {
          tasks = jsonDecode(response.data) as List<dynamic>;
        } else if (response.data is List) {
          tasks = List<dynamic>.from(response.data);
        } else if (response.data is Map) {
          tasks = [response.data];
        } else {
          tasks = [];
        }

        // success — reset loading and return
        setState(() => _isLoading = false);
        return tasks;
      } catch (e) {
        print('Attempt $attempt failed: $e');
        // if we still have more attempts left, wait (exponential backoff)
        if (attempt < maxTries) {
          final delaySeconds = 1 * attempt; // 1s, 2s, ...
          await Future.delayed(Duration(seconds: delaySeconds));
          continue; // next attempt
        } else {
          // no attempts left -> break and return empty list below
          print('All $maxTries attempts failed.');
        }
      }
    }

    // loop finished without success -> ensure loading reset and return empty list
    setState(() => _isLoading = false);
    return [];
  }

  Future<bool> postData() async {
    _isLoading = true;
    setState(() {});
    try {
      final res = await _dio.post(url, data: {'task': taskController.text});
      final sc = res.statusCode ?? 0;
      if (sc >= 200 && sc < 300) {
        _isLoading = false;
        setState(() {});

        taskController.clear();
        _successDialog(message: 'Task added successfully');
        await getData();
        return true;
      }
    } on DioException catch (e) {
      print('Failed to add task ::::::::::::::::: $e');
      setState(() {});
      return false;
    } finally {
      _isLoading = false;
      setState(() {});
    }
    return false;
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
                  onPressed: _isLoading
                      ? null
                      : () async {
                          final ok = await postData();
                          if (ok == true) Navigator.pop(context);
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
    _dio.interceptors.clear();

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final full = options.uri.toString();
          print('REQUEST => $full');
          return handler.next(options);
        },
        onError: (DioException error, handler) {
          print(
            'ERROR[${error.response?.statusCode}] => PATH: ${error.requestOptions.path}',
          );
          return handler.next(error);
        },
        onResponse: (response, handler) {
          print(
            'RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}',
          );
          return handler.next(response);
        },
      ),
    );
  }

  @override
  void dispose() {
    taskController.dispose();
    super.dispose();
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
