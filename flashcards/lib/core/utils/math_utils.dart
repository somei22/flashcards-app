/// part / total * 100; если total == 0, результат 0.
double percentage(int part, int total) => total == 0 ? 0 : part / total * 100;
