// Your set number (my_set.txt), so every intern's practice limit differs.
import 'dart:io';

final mySet = int.tryParse(File('my_set.txt').existsSync() ? File('my_set.txt').readAsStringSync().trim() : '') ?? 1;
