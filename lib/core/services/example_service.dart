import 'package:injectable/injectable.dart';

@lazySingleton
class ExampleService {
  String getHello() => 'Hello Injectable!';
}
