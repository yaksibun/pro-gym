import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/features/members/domain/entities/member.dart';
import 'package:pro_gym/features/members/presentation/qr_share/member_qr_image.dart';

void main() {
  testWidgets('the shared QR card is a 720×960 PNG', (tester) async {
    const member = Member(id: 'm1', fullName: 'Jasur Karimov', phone: '998901234567', code: 'PG-0A1B2C3D4E');

    final png = (await tester.runAsync(() => renderMemberQrPng(member)))!;

    expect(png.sublist(0, 8), [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A], reason: 'PNG signature');
    final header = ByteData.sublistView(png, 16, 24);
    expect(header.getUint32(0), 720);
    expect(header.getUint32(4), 960);
  });
}
