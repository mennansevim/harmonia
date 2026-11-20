import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/domain/turkish_suffix.dart';

void main() {
  test('note names take the right accusative ending', () {
    expect(turkishAccusative('Do'), "Do'yu");
    expect(turkishAccusative('Re'), "Re'yi");
    expect(turkishAccusative('Mi'), "Mi'yi");
    expect(turkishAccusative('Fa'), "Fa'yı");
    expect(turkishAccusative('Sol'), "Sol'u");
    expect(turkishAccusative('La'), "La'yı");
    expect(turkishAccusative('Si'), "Si'yi");
  });

  test('answer letters are read by their Turkish names', () {
    expect(turkishAccusative('A'), "A'yı");
    expect(turkishAccusative('B'), "B'yi");
    expect(turkishAccusative('C'), "C'yi");
    expect(turkishAccusative('D'), "D'yi");
    expect(turkishAccusative('E'), "E'yi");
    expect(turkishAccusative('G'), "G'yi");
  });

  test('names that do not end in a plain letter have no ending', () {
    expect(turkishAccusative('Do♯'), isNull);
    expect(turkishAccusative("Büyük 2'li"), isNull);
    expect(turkishAccusative('P5'), isNull);
    expect(turkishAccusative(''), isNull);
  });
}
