import 'dart:math';

class EPData {
  final double efficiency; // ηн
  final double cosPhi;      // cos φ
  final double voltage;     // Uн, кВ
  final double quantity;    // n, шт
  final double power;       // Рн, кВт
  final double utilizationFactor; // Кв
  final double tgPhi;       // tgφ

  EPData({
    required this.efficiency,
    required this.cosPhi,
    required this.voltage,
    required this.quantity,
    required this.power,
    required this.utilizationFactor,
    required this.tgPhi,
  });
}

class LoadResults {
  // Розрахункові струми для кожного ЕП
  final String ip1, ip2, ip3, ip4, ip5, ip6, ip7, ip8, ip9, ip10;

  // ШР1 (ЕП 1-8)
  final String kv;
  final String ne;
  final String pp;
  final String qp;
  final String sp;
  final String ipShr;

  // Крупні ЕП (ЕП 9-10)
  final String kv2;
  final String ne2;
  final String pp2;
  final String qp2;
  final String sp2;
  final String ipShr2;

  // Цех в цілому
  final String kvAll;
  final String neAll;
  final String ppAll;
  final String qpAll;
  final String spAll;
  final String ipShrAll;

  LoadResults({
    required this.ip1,
    required this.ip2,
    required this.ip3,
    required this.ip4,
    required this.ip5,
    required this.ip6,
    required this.ip7,
    required this.ip8,
    required this.ip9,
    required this.ip10,
    required this.kv,
    required this.ne,
    required this.pp,
    required this.qp,
    required this.sp,
    required this.ipShr,
    required this.kv2,
    required this.ne2,
    required this.pp2,
    required this.qp2,
    required this.sp2,
    required this.ipShr2,
    required this.kvAll,
    required this.neAll,
    required this.ppAll,
    required this.qpAll,
    required this.spAll,
    required this.ipShrAll,
  });
}

class LoadCalculator {
  static const double kp = 1.25;      // Коефіцієнт розрахункового навантаження для ШР1
  static const double kpAll = 0.7;     // Коефіцієнт розрахункового навантаження для цеху

  static LoadResults calculate(List<EPData> data) {
    print('=== ДЕБАГ: РОЗРАХУНОК ЕЛЕКТРИЧНИХ НАВАНТАЖЕНЬ ===');

    // ========== РОЗРАХУНКОВІ СТРУМИ ==========
    List<double> currents = [];
    for (int i = 0; i < 10; i++) {
      double ip = (data[i].quantity * data[i].power) /
          (sqrt(3) * data[i].voltage * data[i].cosPhi * data[i].efficiency);
      currents.add(ip);
      print('Ip${i+1} = $ip A');
    }

    // ========== ШР1 (ЕП 1-8) ==========
    // Чисельник для Kv
    double kvNumerator = 0;
    double kvDenominator = 0;
    double nrNpUfRp = 0;

    for (int i = 0; i < 8; i++) {
      kvNumerator += data[i].quantity * data[i].power * data[i].utilizationFactor;
      kvDenominator += data[i].quantity * data[i].power;
      nrNpUfRp += data[i].quantity * data[i].power * data[i].utilizationFactor * data[i].tgPhi;
    }

    double kv = kvNumerator / kvDenominator;

    // Ефективна кількість ЕП
    double neNumerator = pow(kvDenominator, 2).toDouble();
    double neDenominator = 0;
    for (int i = 0; i < 8; i++) {
      neDenominator += data[i].quantity * pow(data[i].power, 2);
    }
    double ne = neNumerator / neDenominator;

    // Розрахункові навантаження
    double pp = kp * kvNumerator;
    double qp = kp * nrNpUfRp;
    double sp = sqrt(pow(pp, 2) + pow(qp, 2));
    double ipShr = pp / data[0].voltage; // Використовуємо напругу першого ЕП

    print('\nШР1:');
    print('Kv = $kv');
    print('Ne = $ne');
    print('Pp = $pp');
    print('Qp = $qp');
    print('Sp = $sp');
    print('Ip = $ipShr A');

    // ========== КРУПНІ ЕП (ЕП 9-10) ==========
    double kvNumerator2 = 0;
    double kvDenominator2 = 0;
    double nrNpUfRp2 = 0;

    for (int i = 8; i < 10; i++) {
      kvNumerator2 += data[i].quantity * data[i].power * data[i].utilizationFactor;
      kvDenominator2 += data[i].quantity * data[i].power;
      nrNpUfRp2 += data[i].quantity * data[i].power * data[i].utilizationFactor * data[i].tgPhi;
    }

    double kv2 = kvNumerator2 / kvDenominator2;

    double neNumerator2 = pow(kvDenominator2, 2).toDouble();
    double neDenominator2 = 0;
    for (int i = 8; i < 10; i++) {
      neDenominator2 += data[i].quantity * pow(data[i].power, 2);
    }
    double ne2 = neNumerator2 / neDenominator2;

    double pp2 = kp * kvNumerator2;
    double qp2 = kp * nrNpUfRp2;
    double sp2 = sqrt(pow(pp2, 2) + pow(qp2, 2));
    double ipShr2 = pp2 / data[8].voltage;

    print('\nКрупні ЕП:');
    print('Kv2 = $kv2');
    print('Ne2 = $ne2');
    print('Pp2 = $pp2');
    print('Qp2 = $qp2');
    print('Sp2 = $sp2');
    print('Ip2 = $ipShr2 A');

    // ========== ЦЕХ В ЦІЛОМУ ==========
    double kvAllNumerator = 0;
    double kvAllDenominator = 0;
    double nrNpUfRpAll = 0;

    // ШР1-3 (ЕП 1-8) * 3
    for (int i = 0; i < 8; i++) {
      kvAllNumerator += 3 * data[i].quantity * data[i].power * data[i].utilizationFactor;
      kvAllDenominator += 3 * data[i].quantity * data[i].power;
      nrNpUfRpAll += 3 * data[i].quantity * data[i].power * data[i].utilizationFactor * data[i].tgPhi;
    }

    // Крупні ЕП (ЕП 9-10)
    for (int i = 8; i < 10; i++) {
      kvAllNumerator += data[i].quantity * data[i].power * data[i].utilizationFactor;
      kvAllDenominator += data[i].quantity * data[i].power;
      nrNpUfRpAll += data[i].quantity * data[i].power * data[i].utilizationFactor * data[i].tgPhi;
    }

    double kvAll = kvAllNumerator / kvAllDenominator;

    // Ефективна кількість ЕП для цеху
    double neAllNumerator = 0;
    double neAllDenominator = 0;

    for (int i = 0; i < 8; i++) {
      neAllNumerator += 3 * data[i].quantity * data[i].power;
      neAllDenominator += 3 * data[i].quantity * pow(data[i].power, 2);
    }
    for (int i = 8; i < 10; i++) {
      neAllNumerator += data[i].quantity * data[i].power;
      neAllDenominator += data[i].quantity * pow(data[i].power, 2);
    }

    double neAll = pow(neAllNumerator, 2) / neAllDenominator;

    double ppAll = kpAll * kvAllNumerator;
    double qpAll = kpAll * nrNpUfRpAll;
    double spAll = sqrt(pow(ppAll, 2) + pow(qpAll, 2));
    double ipShrAll = ppAll / data[8].voltage; // Використовуємо напругу крупних ЕП

    print('\nЦех в цілому:');
    print('Kv_all = $kvAll');
    print('Ne_all = $neAll');
    print('Pp_all = $ppAll');
    print('Qp_all = $qpAll');
    print('Sp_all = $spAll');
    print('Ip_all = $ipShrAll A');
    print('=====================================\n');

    return LoadResults(
      ip1: currents[0].toStringAsFixed(2),
      ip2: currents[1].toStringAsFixed(2),
      ip3: currents[2].toStringAsFixed(2),
      ip4: currents[3].toStringAsFixed(2),
      ip5: currents[4].toStringAsFixed(2),
      ip6: currents[5].toStringAsFixed(2),
      ip7: currents[6].toStringAsFixed(2),
      ip8: currents[7].toStringAsFixed(2),
      ip9: currents[8].toStringAsFixed(2),
      ip10: currents[9].toStringAsFixed(2),

      kv: kv.toStringAsFixed(2),
      ne: ne.toStringAsFixed(2),
      pp: pp.toStringAsFixed(2),
      qp: qp.toStringAsFixed(2),
      sp: sp.toStringAsFixed(2),
      ipShr: ipShr.toStringAsFixed(2),

      kv2: kv2.toStringAsFixed(2),
      ne2: ne2.toStringAsFixed(2),
      pp2: pp2.toStringAsFixed(2),
      qp2: qp2.toStringAsFixed(2),
      sp2: sp2.toStringAsFixed(2),
      ipShr2: ipShr2.toStringAsFixed(2),

      kvAll: kvAll.toStringAsFixed(2),
      neAll: neAll.toStringAsFixed(2),
      ppAll: ppAll.toStringAsFixed(2),
      qpAll: qpAll.toStringAsFixed(2),
      spAll: spAll.toStringAsFixed(2),
      ipShrAll: ipShrAll.toStringAsFixed(2),
    );
  }
}