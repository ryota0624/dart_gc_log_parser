import 'dart:io';

void main() {
  print('Start allocating memory...');
  List<List<int>> allocations = [];

  // 100回、大きなリストを生成してメモリを消費
  for (int i = 0; i < 100; i++) {
    allocations.add(List.filled(1000000, i));
    print('Allocated ${i + 1} MB');
    sleep(Duration(milliseconds: 100));
  }

  print('Clearing allocations...');
  allocations.clear();

  // 明示的にGCを促す（Dart VMでは明示的なGCはできないが、ヒントとして）
  print('Suggesting GC...');
  sleep(Duration(seconds: 2));

  print('Done. Check memory usage in your system monitor.');
}
