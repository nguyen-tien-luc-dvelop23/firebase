import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu_item.dart';

class DataSeeder {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> seedMenuData() async {
    try {
      print("🔄 Bắt đầu tạo dữ liệu món ăn...");

      // Danh sách 20 món ăn Việt Nam thật với hình ảnh thật
      List<Map<String, dynamic>> menuItems = [
        // --- MÓN CHÍNH ---
        {
          'itemId': 'item_01',
          'name': 'Phở Bò Tái Nạm Hà Nội',
          'description': 'Phở bò truyền thống với nước dùng xương hầm 24h, kèm thịt bò tái và nạm mềm. Món ăn đặc trưng của Hà Nội.',
          'price': 65000.0,
          'imageUrl': 'https://cdn.tgdd.vn/Files/2020/03/09/1249514/cach-nau-pho-bo-tai-nam-ngon-chuan-vi-tai-nha-202206031410456234.jpg',
          'category': 'Món chính',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': false,
          'ingredients': ['Bánh phở', 'Thịt bò tái', 'Thịt bò nạm', 'Hành lá', 'Nước dùng xương', 'Rau thơm'],
          'preparationTime': 20,
          'rating': 4.8,
        },
        {
          'itemId': 'item_02',
          'name': 'Bún Chả Hà Nội Đặc Biệt',
          'description': 'Thịt nướng than hoa thơm lừng, ăn kèm bún tươi và nước mắm chua ngọt đặc trưng. Món ăn nổi tiếng của Hà Nội.',
          'price': 60000.0,
          'imageUrl': 'https://cdn.tgdd.vn/Files/2017/03/21/963404/cach-lam-bun-cha-ha-noi-ngon-dam-da-dung-chuan-202206031405020164.jpg',
          'category': 'Món chính',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': false,
          'ingredients': ['Bún', 'Thịt lợn nướng', 'Nước mắm pha', 'Hành tỏi', 'Rau sống'],
          'preparationTime': 25,
          'rating': 4.7,
        },
        {
          'itemId': 'item_03',
          'name': 'Cơm Tấm Sườn Bì Chả',
          'description': 'Sườn cốt lết nướng, bì heo trộn thính và chả trứng hấp, ăn cùng cơm tấm dẻo. Món ăn đặc trưng miền Nam.',
          'price': 75000.0,
          'imageUrl': 'https://daotaobepvangg.com/wp-content/uploads/2020/09/com-tam-suon-bi-cha-chuan-vi-sai-gon.jpg',
          'category': 'Món chính',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': false,
          'ingredients': ['Gạo tấm', 'Sườn heo', 'Bì thính', 'Chả trứng', 'Đồ chua'],
          'preparationTime': 30,
          'rating': 4.6,
        },
        {
          'itemId': 'item_04',
          'name': 'Bún Bò Huế Cố Đô',
          'description': 'Nước dùng đậm đà vị mắm ruốc, thơm mùi sả, kèm thịt bắp bò và giò heo. Món ăn đặc trưng của Huế.',
          'price': 70000.0,
          'imageUrl': 'https://cdn.tgdd.vn/Files/2020/05/22/1257457/cach-nau-bun-bo-hue-ngon-chuan-vi-tai-nha-cho-me-dam-dang-202206031505299444.jpg',
          'category': 'Món chính',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': true,
          'ingredients': ['Bún sợi to', 'Bắp bò', 'Mắm ruốc', 'Sả ớt', 'Rau sống'],
          'preparationTime': 35,
          'rating': 4.9,
        },
        {
          'itemId': 'item_05',
          'name': 'Mì Quảng Tôm Thịt',
          'description': 'Món mì đặc trưng của Quảng Nam với nước dùng sền sệt, ăn kèm bánh tráng nướng. Hương vị đậm đà.',
          'price': 55000.0,
          'imageUrl': 'https://vcdn-dulich.vnecdn.net/2022/09/16/Mi-Quang-7828-1663319086.jpg',
          'category': 'Món chính',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': false,
          'ingredients': ['Mì Quảng', 'Tôm', 'Thịt lợn', 'Lạc rang', 'Rau sống'],
          'preparationTime': 25,
          'rating': 4.5,
        },
        {
          'itemId': 'item_06',
          'name': 'Bún Riêu Cua Đồng',
          'description': 'Riêu cua thật 100%, nước dùng thanh ngọt từ cà chua, kèm đậu phụ và chả lụa. Món ăn thanh mát.',
          'price': 50000.0,
          'imageUrl': 'https://cdn.tgdd.vn/Files/2020/06/15/1263057/cach-nau-bun-rieu-cua-ngon-chuan-vi-tai-nha-don-gian-va-hap-dan-202206031422003714.jpg',
          'category': 'Món chính',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': false,
          'ingredients': ['Bún', 'Cua đồng', 'Cà chua', 'Đậu phụ', 'Chả lụa'],
          'preparationTime': 30,
          'rating': 4.4,
        },
        {
          'itemId': 'item_07',
          'name': 'Hủ Tiếu Nam Vang Thập Cẩm',
          'description': 'Món hủ tiếu đa dạng nhân: tôm, gan, trứng cút và thịt bằm, nước dùng xương trong vắt.',
          'price': 65000.0,
          'imageUrl': 'https://cdn.tgdd.vn/Files/2021/08/11/1374521/hu-tieu-nam-vang-ngon-bat-tan-voi-cach-nau-cua-nguoi-hoa-tai-gia-202206031543301389.jpg',
          'category': 'Món chính',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': false,
          'ingredients': ['Hủ tiếu', 'Tôm', 'Gan heo', 'Trứng cút', 'Thịt bằm'],
          'preparationTime': 20,
          'rating': 4.6,
        },
        {
          'itemId': 'item_08',
          'name': 'Bò Kho Bánh Mì Đặc Biệt',
          'description': 'Bò hầm mềm trong nước sốt sánh mịn thơm mùi hồi và quế, ăn kèm bánh mì nóng giòn.',
          'price': 70000.0,
          'imageUrl': 'https://cdn.tgdd.vn/Files/2020/04/16/1249514/bi-quyet-nau-bo-kho-ngon-nhu-ngoai-hang-bang-goi-gia-vi-bo-kho-202206031411516541.jpg',
          'category': 'Món chính',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': true,
          'ingredients': ['Bò nạm', 'Cà rốt', 'Bánh mì', 'Gia vị bò kho', 'Hành tây'],
          'preparationTime': 45,
          'rating': 4.7,
        },
        {
          'itemId': 'item_09',
          'name': 'Gỏi Cuốn Tôm Thịt (4 Cuốn)',
          'description': 'Món ăn thanh mát với tôm, thịt luộc, rau thơm cuộn trong bánh tráng, chấm tương lạc.',
          'price': 40000.0,
          'imageUrl': 'https://vcdn-dulich.vnecdn.net/2022/09/14/Goi-cuon-4841-1663154086.jpg',
          'category': 'Khai vị',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': false,
          'ingredients': ['Tôm', 'Thịt lợn', 'Rau thơm', 'Bánh tráng', 'Bún'],
          'preparationTime': 15,
          'rating': 4.5,
        },
        {
          'itemId': 'item_10',
          'name': 'Chả Giò Sài Gòn Giòn Rụm',
          'description': 'Nhân thịt, mộc nhĩ, miến trộn đều, chiên vàng giòn rụm trong lớp vỏ bánh tráng.',
          'price': 45000.0,
          'imageUrl': 'https://cdn.tgdd.vn/Files/2019/12/30/1229094/cach-lam-cha-gio-sai-gon-vang-uom-gion-rum-ngon-kho-cuong-202206031448243166.jpg',
          'category': 'Khai vị',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': false,
          'ingredients': ['Thịt băm', 'Mộc nhĩ', 'Miến', 'Bánh tráng', 'Rau sống'],
          'preparationTime': 20,
          'rating': 4.6,
        },
        {
          'itemId': 'item_11',
          'name': 'Bánh Mì Hội An Thập Cẩm',
          'description': 'Bánh mì giòn rụm với nhân Pate gan, xá xíu, chả lụa và nước sốt bí truyền.',
          'price': 35000.0,
          'imageUrl': 'https://image.vtc.vn/resize/th/upload/2023/11/04/banh-mi-phuong-08311242.jpg',
          'category': 'Ăn nhẹ',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': true,
          'ingredients': ['Bánh mì', 'Pate', 'Xá xíu', 'Chả lụa', 'Sốt bơ'],
          'preparationTime': 10,
          'rating': 4.8,
        },
        {
          'itemId': 'item_12',
          'name': 'Bánh Xèo Nam Bộ Khổng Lồ',
          'description': 'Vỏ bánh vàng giòn tan, nhân tôm thịt và giá đỗ, ăn kèm rổ rau rừng phong phú.',
          'price': 85000.0,
          'imageUrl': 'https://cdn.tgdd.vn/Files/2018/12/12/1137452/cach-lam-banh-xeo-mien-tay-gion-ngon-it-dau-mo-202206031558237198.jpg',
          'category': 'Món chính',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': false,
          'ingredients': ['Bột gạo', 'Tôm', 'Thịt', 'Rau sống', 'Nước mắm'],
          'preparationTime': 25,
          'rating': 4.7,
        },
        {
          'itemId': 'item_13',
          'name': 'Bánh Khọt Vũng Tàu (8 Cái)',
          'description': 'Những chiếc bánh nhỏ giòn tan với nhân tôm tươi và mỡ hành thơm ngậy.',
          'price': 55000.0,
          'imageUrl': 'https://cdn.tgdd.vn/Files/2021/04/16/1343847/cach-lam-banh-khot-vung-tau-gion-rum-thom-ngon-chuan-vi-tai-nha-202206031548171052.jpg',
          'category': 'Khai vị',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': false,
          'ingredients': ['Bột gạo', 'Tôm', 'Mỡ hành', 'Nước mắm', 'Rau sống'],
          'preparationTime': 20,
          'rating': 4.5,
        },
        {
          'itemId': 'item_14',
          'name': 'Bánh Cuốn Nóng Hành Phi',
          'description': 'Lớp vỏ mỏng mịn, nhân thịt băm mộc nhĩ thơm lừng hành phi thủ công.',
          'price': 40000.0,
          'imageUrl': 'https://vcdn1-dulich.vnecdn.net/2022/09/16/Banh-cuon-2975-1663319086.jpg',
          'category': 'Ăn nhẹ',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': false,
          'ingredients': ['Bột gạo', 'Thịt băm', 'Mộc nhĩ', 'Hành phi', 'Nước mắm'],
          'preparationTime': 15,
          'rating': 4.4,
        },
        {
          'itemId': 'item_15',
          'name': 'Gà Xào Sả Ớt Miền Tây',
          'description': 'Gà thả vườn xào săn với sả băm và ớt cay nồng, đậm đà đưa cơm.',
          'price': 95000.0,
          'imageUrl': 'https://cdn.tgdd.vn/Files/2021/05/20/1353266/cach-lam-ga-xao-sa-ot-gion-ngon-cay-nong-dam-da-202206021611099684.jpg',
          'category': 'Món chính',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': true,
          'ingredients': ['Thịt gà', 'Sả', 'Ớt', 'Gia vị', 'Hành tây'],
          'preparationTime': 30,
          'rating': 4.6,
        },
        {
          'itemId': 'item_16',
          'name': 'Nộm Hoa Chuối Tai Heo',
          'description': 'Món gỏi giòn sần sật với tai heo luộc và hoa chuối thái mỏng, chua ngọt hài hòa.',
          'price': 50000.0,
          'imageUrl': 'https://cdn.tgdd.vn/Files/2018/12/30/1141753/cach-lam-nom-hoa-chuoi-tai-heo-gion-ngon-ca-nha-deu-me-202206021644265492.jpg',
          'category': 'Khai vị',
          'isAvailable': true,
          'isVegetarian': false,
          'isSpicy': false,
          'ingredients': ['Hoa chuối', 'Tai heo', 'Lạc rang', 'Rau húng', 'Nước mắm'],
          'preparationTime': 20,
          'rating': 4.3,
        },
        {
          'itemId': 'item_17',
          'name': 'Cà Phê Muối Đặc Sản',
          'description': 'Sự kết hợp hoàn hảo giữa vị đắng của cà phê và lớp kem muối béo mặn.',
          'price': 35000.0,
          'imageUrl': 'https://images2.thanhnien.vn/528068263637045248/2023/3/30/ca-phe-muoi-16801538356161989047910.jpg',
          'category': 'Đồ uống',
          'isAvailable': true,
          'isVegetarian': true,
          'isSpicy': false,
          'ingredients': ['Cà phê', 'Kem tươi', 'Muối biển', 'Sữa đặc'],
          'preparationTime': 5,
          'rating': 4.7,
        },
        {
          'itemId': 'item_18',
          'name': 'Chè Ba Màu Truyền Thống',
          'description': 'Ly chè mát lạnh với đậu đỏ, đậu xanh và thạch lá dứa, phủ nước cốt dừa.',
          'price': 25000.0,
          'imageUrl': 'https://cdn.tgdd.vn/Files/2017/04/10/970725/cach-lam-che-ba-mau-thom-ngon-hap-dan-tai-nha-202206031535451994.jpg',
          'category': 'Tráng miệng',
          'isAvailable': true,
          'isVegetarian': true,
          'isSpicy': false,
          'ingredients': ['Đậu đỏ', 'Đậu xanh', 'Lá dứa', 'Cốt dừa', 'Đá viên'],
          'preparationTime': 10,
          'rating': 4.5,
        },
        {
          'itemId': 'item_19',
          'name': 'Nước Ép Chanh Dây Mật Ong',
          'description': 'Giải nhiệt tức thì với vị chua thanh của chanh dây và ngọt dịu của mật ong.',
          'price': 30000.0,
          'imageUrl': 'https://cdn.tgdd.vn/Files/2021/05/24/1353982/cach-lam-nuoc-chanh-day-mat-ong-mat-lanh-tang-cuong-suc-de-khang-202206031518118029.jpg',
          'category': 'Đồ uống',
          'isAvailable': true,
          'isVegetarian': true,
          'isSpicy': false,
          'ingredients': ['Chanh dây', 'Mật ong', 'Đá viên', 'Nước lọc'],
          'preparationTime': 5,
          'rating': 4.6,
        },
        {
          'itemId': 'item_20',
          'name': 'Rau Má Đậu Xanh Sữa Dừa',
          'description': 'Nước rau má tươi kết hợp đậu xanh nghiền và cốt dừa béo ngậy.',
          'price': 30000.0,
          'imageUrl': 'https://cdn.tgdd.vn/Files/2020/06/17/1263595/cach-lam-rau-ma-dau-xanh-sua-dua-mat-lanh-giai-nhiet-cho-ngay-nang-nong-202206031534005953.jpg',
          'category': 'Đồ uống',
          'isAvailable': true,
          'isVegetarian': true,
          'isSpicy': false,
          'ingredients': ['Rau má', 'Đậu xanh', 'Cốt dừa', 'Đá viên'],
          'preparationTime': 5,
          'rating': 4.4,
        },
      ];

      // Ghi dữ liệu vào Firestore
      int successCount = 0;
      for (var item in menuItems) {
        try {
          await _db.collection('menu_items').doc(item['itemId']).set(item);
          successCount++;
          print("✅ Đã thêm: ${item['name']}");
        } catch (e) {
          print("❌ Lỗi khi thêm ${item['name']}: $e");
        }
      }
      
      print("✅ Đã tạo thành công $successCount/${menuItems.length} món ăn vào Firebase!");
    } catch (e) {
      print("❌ Lỗi khi tạo dữ liệu menu: $e");
      rethrow;
    }
  }

  Future<void> seedReservationData() async {
    try {
      print("🔄 Bắt đầu tạo dữ liệu đặt bàn mẫu...");

      // Lấy danh sách customers từ Firebase
      final customersSnapshot = await _db.collection('customers').limit(5).get();
      
      if (customersSnapshot.docs.isEmpty) {
        print("⚠️ Chưa có khách hàng nào. Vui lòng đăng ký tài khoản trước.");
        return;
      }

      // Tạo 5 reservations mẫu
      List<Map<String, dynamic>> reservations = [];
      for (int i = 0; i < customersSnapshot.docs.length && i < 5; i++) {
        final customer = customersSnapshot.docs[i];
        final customerId = customer.id;
        
        reservations.add({
          'customerId': customerId,
          'reservationDate': Timestamp.fromDate(DateTime.now().add(Duration(days: i + 1))),
          'numberOfGuests': [2, 3, 4, 2, 5][i],
          'specialRequest': [
            'Bàn gần cửa sổ',
            'Yêu cầu bàn yên tĩnh',
            'Có trẻ em',
            'Kỷ niệm sinh nhật',
            'Bàn lớn cho nhóm',
          ][i],
          'status': ['pending', 'confirmed', 'pending', 'confirmed', 'pending'][i],
          'createdAt': Timestamp.fromDate(DateTime.now().subtract(Duration(days: i))),
        });
      }

      // Lưu vào Firestore
      int successCount = 0;
      for (var reservation in reservations) {
        try {
          await _db.collection('reservations').add(reservation);
          successCount++;
        } catch (e) {
          print("❌ Lỗi khi thêm reservation: $e");
        }
      }

      print("✅ Đã tạo thành công $successCount reservations mẫu vào Firebase!");
    } catch (e) {
      print("❌ Lỗi khi tạo dữ liệu reservations: $e");
      rethrow;
    }
  }

  Future<void> seedAllData() async {
    try {
      await seedMenuData();
      await seedReservationData();
      print("🎉 Hoàn thành tạo tất cả dữ liệu mẫu!");
    } catch (e) {
      print("❌ Lỗi khi tạo dữ liệu: $e");
      rethrow;
    }
  }
}
