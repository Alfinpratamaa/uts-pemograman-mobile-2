import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:get/get.dart';

class PaymentWebViewPage extends StatefulWidget {
  final String paymentUrl;
  final int orderId;

  const PaymentWebViewPage({
    super.key,
    required this.paymentUrl,
    required this.orderId,
  });

  @override
  State<PaymentWebViewPage> createState() => _PaymentWebViewPageState();
}

class _PaymentWebViewPageState extends State<PaymentWebViewPage> {
  late final WebViewController controller;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() => isLoading = true);
          },
          onPageFinished: (String url) {
            setState(() => isLoading = false);
          },
          onNavigationRequest: (NavigationRequest request) {
            final url = request.url;
            
            // Check for success/finish URL patterns from Midtrans
            if (url.contains('status_code=200') || 
                url.contains('transaction_status=settlement') ||
                url.contains('transaction_status=capture')) {
              // Payment successful
              Get.back(result: true);
              return NavigationDecision.prevent;
            }
            
            // Check for cancel/error patterns
            if (url.contains('status_code=201') ||
                url.contains('transaction_status=pending')) {
              Get.snackbar('Pending', 'Pembayaran pending, silakan selesaikan pembayaran');
              return NavigationDecision.navigate;
            }

            if (url.contains('status_code=202') ||
                url.contains('transaction_status=deny') ||
                url.contains('transaction_status=cancel') ||
                url.contains('transaction_status=expire')) {
              Get.back(result: false);
              Get.snackbar('Failed', 'Pembayaran dibatalkan atau gagal');
              return NavigationDecision.prevent;
            }
            
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pembayaran'),
        leading: IconButton(
          icon: Icon(Icons.close),
          onPressed: () {
            Get.dialog(
              AlertDialog(
                title: Text('Batalkan Pembayaran?'),
                content: Text('Anda yakin ingin membatalkan pembayaran?'),
                actions: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text('Tidak'),
                  ),
                  TextButton(
                    onPressed: () {
                      Get.back();
                      Get.back(result: false);
                    },
                    child: Text('Ya, Batalkan', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: controller),
          if (isLoading)
            Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}
