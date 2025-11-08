import 'package:flutter/material.dart';

extension Navigation on BuildContext {
  Future<dynamic> pussNamed(String routeName , {Object? argument}){
    return Navigator.of(this).pushNamed(routeName, arguments: argument);
  }
  Future<dynamic> pushReplacementNamed(String routeName , {Object? argument}){
    return Navigator.of(this).pushReplacementNamed(routeName, arguments: argument);
  }
  Future<dynamic> pushNamedAndRemoveUntil(String routeName , {Object? argument}){
    return Navigator.of(this).pushNamedAndRemoveUntil(routeName, (route) => false, arguments: argument);
  }
  void pop(){
    return Navigator.of(this).pop();
  }
}