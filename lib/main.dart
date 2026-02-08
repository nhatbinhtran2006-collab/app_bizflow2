import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';
void main() {
  runApp(const BizFlowaApp());
}

class BizFlowaApp extends StatelessWidget {
  const BizFlowaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BizFlowa',
      theme: ThemeData(
        primaryColor: const Color(0xFF2563EB),
        fontFamily: 'Roboto',
      ),
      home: const WelcomeScreen(),
    );
  }
}

//////////////////////////
// WELCOME SCREEN
//////////////////////////

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2563EB),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.home, size: 60, color: Color(0xFF2563EB)),
            ),
            const SizedBox(height: 20),
            const Text(
              "BizFlowa",
              style: TextStyle(
                  fontSize: 28,
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Nền tảng chuyển đổi số cho hộ kinh doanh",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.blue,
                padding:
                const EdgeInsets.symmetric(horizontal: 80, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
              child: const Text("Đăng nhập"),
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////////////
// LOGIN SCREEN
//////////////////////////

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();

}

class _LoginScreenState extends State<LoginScreen> {
  String selectedRole = "Chủ hộ";

  final phoneController = TextEditingController();
  final passController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 10)
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Chào mừng trở lại",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ["Chủ hộ", "Nhân viên", "Admin"].map((role) {
                  return ChoiceChip(
                    label: Text(role),
                    selected: selectedRole == role,
                    onSelected: (_) {
                      setState(() => selectedRole = role);
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: "Số điện thoại",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: passController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Mật khẩu",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  padding:
                  const EdgeInsets.symmetric(horizontal: 80, vertical: 14),
                ),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const Dashboard()),
                  );
                },
                child: const Text("Đăng nhập"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
//////////////////// DASHBOARD FULL ////////////////////

class Product {
  String name;
  double price;
  int quantity;
  String image;

  Product(this.name, this.price, this.quantity, this.image);
}
class Customer {
  String name;
  String phone;

  Customer(this.name, this.phone);
}

class OrderItem {
  Product product;
  int qty;

  OrderItem(this.product, this.qty);
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  String formatMoney(double money) {
    final formatter = NumberFormat('#,###', 'vi_VN');
    return formatter.format(money) + " đ";
  }
  late stt.SpeechToText _speech;
  bool isListening = false;
  String voiceText = "";
  int menu = 0;

  List<Product> products = [
    Product("Gạo", 15000, 50, "assets/images/gao.jpg"),
    Product("Mì", 5000, 100, "assets/images/mi.jpg"),
    Product("Nước ngọt", 10000, 40, "assets/images/nuocngot.jpg"),
    Product("Nước suối", 7000, 80, "assets/images/nuocsuoi.jpg"),
    Product("Khăn giấy", 12000, 60, "assets/images/khangiay.jpg"),
    Product("Bia", 15000, 100, "assets/images/bia.jpg"),
    Product("Thuốc lá", 25000, 40, "assets/images/thuocla.jpg"),
    Product("Gấu bông", 90000, 20, "assets/images/gaubong.jpg"),
    Product("Chảo", 180000, 15, "assets/images/chao.jpg"),
    Product("Nồi", 250000, 10, "assets/images/noi.jpg"),
  ];

  List<Customer> customers = [];
  List<List<OrderItem>> orders = [];
  List<OrderItem> currentOrder = [];
  DateTime orderTime = DateTime.now();
  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }
  Future<void> startListening() async {

    // ===== 1. XIN QUYỀN MICRO =====
    PermissionStatus status = await Permission.microphone.request();

    if (!status.isGranted) {
      setState(() {
        voiceText = "Bạn chưa cho phép dùng micro!";
      });
      return;
    }

    // ===== 2. KHỞI TẠO SPEECH =====
    bool available = await _speech.initialize();

    if (available) {
      setState(() => isListening = true);

      _speech.listen(
        localeId: "vi_VN",
        onResult: (result) {
          setState(() {
            voiceText = result.recognizedWords;
          });
        },
      );
    } else {
      setState(() {
        voiceText = "Không mở được micro!";
      });
    }
  }
  void stopListening() {
    _speech.stop();
    setState(() => isListening = false);

    processVoiceToOrder();
  }
  int parseVietnameseNumber(String text) {
    Map<String, int> basic = {
      "không": 0,
      "một": 1,
      "hai": 2,
      "ba": 3,
      "bốn": 4,
      "năm": 5,
      "sáu": 6,
      "bảy": 7,
      "tám": 8,
      "chín": 9,
    };

    if (text.contains("mười")) {
      int result = 10;

      for (var e in basic.entries) {
        if (text.contains("mười " + e.key)) {
          result = 10 + e.value;
        }
      }
      return result;
    }

    for (var e in basic.entries) {
      if (text.contains(e.key + " mươi")) {
        int result = e.value * 10;

        for (var b in basic.entries) {
          if (text.contains(e.key + " mươi " + b.key)) {
            result += b.value;
          }
        }
        return result;
      }
    }

    for (var e in basic.entries) {
      if (text.contains(e.key)) {
        return e.value;
      }
    }

    return 0;
  }

  void processVoiceToOrder() {
    currentOrder.clear();

    String text = voiceText.toLowerCase();

    for (var p in products) {
      String name = p.name.toLowerCase();

      int qty = 0;

      // 👉 ưu tiên số dạng 12, 30
      RegExp digitReg = RegExp(r'\d+');
      Match? digitMatch = digitReg.firstMatch(text);

      if (digitMatch != null && text.contains(name)) {
        qty = int.parse(digitMatch.group(0)!);
      }

      // 👉 nếu không có số thì parse số chữ
      if (qty == 0 && text.contains(name)) {
        qty = parseVietnameseNumber(text);
      }

      // 👉 vẫn không có thì mặc định 1
      if (qty == 0 && text.contains(name)) {
        qty = 1;
      }

      if (qty > 0) {
        currentOrder.add(OrderItem(p, qty));
      }
    }

    setState(() {
      menu = 2;
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2563EB),
        title: const Text("BizFlowa"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
              );
            },
          )
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF2563EB)),
              child: Text("BizFlowa",
                  style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            menuItem("Tổng quan", 0, Icons.dashboard),
            menuItem("Sản phẩm", 1, Icons.inventory),
            menuItem("Đơn hàng", 2, Icons.receipt),
            menuItem("AI giọng nói", 3, Icons.mic),
            menuItem("Khách hàng", 4, Icons.people),
            menuItem("Thống kê", 5, Icons.bar_chart),
          ],
        ),
      ),
      body: menu == 0
          ? overview()
          : menu == 1
          ? productManager()
          : menu == 2
          ? orderManager()
          : menu == 3
          ? aiVoiceOrder()
          : menu == 4
          ? customerManager()
          : statisticsView(),
    );
  }

  Widget menuItem(String title, int index, IconData icon) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      selected: menu == index,
      onTap: () {
        setState(() => menu = index);
        Navigator.pop(context);
      },
    );
  }
  //////////////////// AI VOICE ORDER ////////////////////

  Widget aiVoiceOrder() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [

          const Text(
            "AI chuyển giọng nói thành văn bản 🎤",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 8)
              ],
            ),
            child: Text(
              voiceText.isEmpty ? "Chưa có dữ liệu giọng nói..." : voiceText,
              style: const TextStyle(fontSize: 16),
            ),
          ),

          const SizedBox(height: 30),

          GestureDetector(
            onTap: () {
              if (isListening) {
                stopListening();
              } else {
                startListening();
              }
            },
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: isListening ? Colors.red : Colors.blue,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isListening ? Icons.stop : Icons.mic,
                size: 60,
                color: Colors.white,
              ),
            ),
          ),

          const SizedBox(height: 20),

          Text(
            isListening ? "Đang nghe..." : "Nhấn để nói",
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  ////////////////// TÍNH DOANH THU //////////////////

  double totalRevenue() {
    double sum = 0;
    for (var order in orders) {
      for (var item in order) {
        sum += item.product.price * item.qty;
      }
    }
    return sum;
  }
  ////////////////// OVERVIEW ĐẸP //////////////////

  Widget overview() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Text(
            "Tổng quan hôm nay ",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 6),

          const Text(
            "Theo dõi hoạt động kinh doanh của bạn",
            style: TextStyle(color: Colors.black54),
          ),

          const SizedBox(height: 20),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.3,
            children: [

              beautifulCard(
                  "Sản phẩm",
                  products.length.toString(),
                  Icons.inventory,
                  Colors.blue),

              beautifulCard(
                  "Đơn hàng",
                  orders.length.toString(),
                  Icons.receipt,
                  Colors.orange),

              beautifulCard(
                  "Khách hàng",
                  customers.length.toString(),
                  Icons.people,
                  Colors.purple),

              beautifulCard(
                  "Doanh thu",
                  formatMoney(totalRevenue()),
                  Icons.attach_money,
                  Colors.green),
            ],
          ),

          const SizedBox(height: 30),

          const Text(
            "Thống kê nhanh",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          quickTile("Tổng sản phẩm", products.length.toString()),
          quickTile("Tổng đơn hàng", orders.length.toString()),
          quickTile("Tổng khách hàng", customers.length.toString()),
        ],
      ),
    );
  }

////////////////// CARD ĐẸP //////////////////

  Widget beautifulCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.7), color],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 34, color: Colors.white),
          const Spacer(),
          Text(title, style: const TextStyle(color: Colors.white70)),
          Text(
            value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

////////////////// TILE NHANH //////////////////

  Widget quickTile(String title, String value) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: const Icon(Icons.trending_up, color: Colors.blue),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
  ////////////////// PRODUCT //////////////////

  Widget productManager() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text("Sản phẩm",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Row(
            children: [
              Expanded(child: TextField(controller: nameCtrl, decoration: const InputDecoration(hintText: "Tên"))),
              Expanded(child: TextField(controller: priceCtrl, decoration: const InputDecoration(hintText: "Giá"))),
              Expanded(child: TextField(controller: qtyCtrl, decoration: const InputDecoration(hintText: "SL"))),
              IconButton(
                icon: const Icon(Icons.add, color: Colors.blue),
                onPressed: () {
                  setState(() {
                    products.add(Product(
                      nameCtrl.text,
                      double.parse(priceCtrl.text),
                      int.parse(qtyCtrl.text),
                      "https://i.imgur.com/ZQZ9Z8p.png",
                    ));
                  });
                },
              )
            ],
          ),
          Expanded(
            child: ListView.builder(
              itemCount: products.length,
              itemBuilder: (_, i) {
                var p = products[i];
                return Card(
                  child: ListTile(
                    title: Text("${p.name} - ${p.price} đ"),
                    subtitle: Text("Tồn: ${p.quantity}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => setState(() => products.removeAt(i)),
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }

  ////////////////// CUSTOMER //////////////////

  Widget customerManager() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text("Khách hàng",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Row(
            children: [
              Expanded(child: TextField(controller: nameCtrl, decoration: const InputDecoration(hintText: "Tên"))),
              Expanded(child: TextField(controller: phoneCtrl, decoration: const InputDecoration(hintText: "SĐT"))),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () {
                  setState(() {
                    customers.add(Customer(nameCtrl.text, phoneCtrl.text));
                  });
                },
              )
            ],
          ),
          Expanded(
            child: ListView.builder(
              itemCount: customers.length,
              itemBuilder: (_, i) {
                var c = customers[i];
                return Card(
                  child: ListTile(
                    title: Text(c.name),
                    subtitle: Text(c.phone),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => setState(() => customers.removeAt(i)),
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
  ////////////////// ORDER FULL REAL //////////////////
  Widget orderManager() {
    void addProduct(Product p) {
      final index =
      currentOrder.indexWhere((i) => i.product.name == p.name);

      setState(() {
        if (index >= 0) {
          currentOrder[index].qty++;
        } else {
          currentOrder.add(OrderItem(p, 1));
        }
      });
    }

    void changeQty(int index, int value) {
      setState(() {
        if (value <= 0) {
          currentOrder.removeAt(index);
        } else {
          currentOrder[index].qty = value;
        }
      });
    }

    double totalPrice() {
      double total = 0;
      for (var item in currentOrder) {
        total += item.product.price * item.qty;
      }
      return total;
    }

    Future<void> pickDateTime() async {
      final date = await showDatePicker(
        context: context,
        initialDate: orderTime,
        firstDate: DateTime(2022),
        lastDate: DateTime(2100),
      );

      if (date == null) return;

      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(orderTime),
      );

      if (time == null) return;

      setState(() {
        orderTime = DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        );
      });
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// THỜI GIAN ĐƠN HÀNG

          Row(
            children: [
              const Text(
                "Thời gian:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 10),
              Text(
                "${orderTime.day}/${orderTime.month}/${orderTime.year} "
                    "${orderTime.hour}:${orderTime.minute.toString().padLeft(2, '0')}",
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: pickDateTime,
              )
            ],
          ),

          const SizedBox(height: 14),

          const Text(
            "Chọn sản phẩm",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          SizedBox(
            height: 190,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              itemBuilder: (_, i) {

                var p = products[i];

                return GestureDetector(
                  onTap: () => addProduct(p),
                  child: Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    margin: const EdgeInsets.only(right: 10),
                    child: Container(
                      width: 130,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          )
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          SizedBox(
                            height: 90,
                            child: Image.asset(
                              p.image,
                              fit: BoxFit.contain,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            p.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Text(
                            formatMoney(p.price),
                            style: const TextStyle(color: Colors.blue),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 14),

          const Text(
            "Đơn hiện tại",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: currentOrder.isEmpty
                ? const Center(
              child: Text("Chưa có sản phẩm nào"),
            )
                : ListView.builder(
              itemCount: currentOrder.length,
              itemBuilder: (_, i) {
                var item = currentOrder[i];

                return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(item.product.name,
                                  style: const TextStyle(
                                      fontWeight:
                                      FontWeight.bold)),
                              Text(
                                  "${item.product.price} đ"),
                            ],
                          ),
                        ),

                        /// NHẬP SỐ LƯỢNG

                        SizedBox(
                          width: 60,
                          child: TextField(
                            keyboardType:
                            TextInputType.number,
                            controller: TextEditingController(
                                text:
                                item.qty.toString()),
                            onChanged: (v) {
                              if (v.isNotEmpty) {
                                changeQty(
                                    i, int.parse(v));
                              }
                            },
                            decoration: const InputDecoration(
                              border:
                              OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Text(
                          formatMoney(item.product.price * item.qty),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),

                        IconButton(
                          icon: const Icon(Icons.delete,
                              color: Colors.red),
                          onPressed: () => setState(
                                  () => currentOrder
                                  .removeAt(i)),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const Divider(),

          Align(
            alignment: Alignment.centerRight,
            child: Text(
              "Tổng tiền: ${formatMoney(totalPrice())}",
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),

        ],
      ),
    );
  }
  ////////////////// STATISTICS //////////////////

  Widget statisticsView() {
    List<double> fakeRevenue = [2, 5, 3, 7, 6, 9, 8]; // triệu đồng
    List<int> fakeOrders = [1, 3, 2, 5, 4, 6, 5];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Thống kê trực quan",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),

          const SizedBox(height: 20),

          statInfo("Tổng doanh thu", "${totalRevenue()} đ"),
          statInfo("Tổng đơn hàng", orders.length.toString()),
          statInfo("Tổng sản phẩm", products.length.toString()),

          const SizedBox(height: 30),

          const Text("Biểu đồ doanh thu tuần này",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

          const SizedBox(height: 12),

          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: fakeRevenue.map((value) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Container(
                      height: value * 18,
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 30),

          const Text("Biểu đồ số đơn hàng",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

          const SizedBox(height: 12),

          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: fakeOrders.map((value) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Container(
                      height: value * 25,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 30),

          const Text("Tóm tắt nhanh",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

          summaryTile("Ngày cao điểm", "Thứ 6"),
          summaryTile("Sản phẩm bán chạy", "Gạo"),
          summaryTile("Khách mua nhiều", "Anh Minh"),
        ],
      ),
    );
  }

  Widget statInfo(String title, String value) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title),
            Text(value,
                style:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
  Widget summaryTile(String title, String value) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.trending_up, color: Colors.blue),
        title: Text(title),
        trailing: Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}