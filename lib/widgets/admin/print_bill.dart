import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PrintBill extends StatefulWidget {
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> orders;
  final int tableNo;
  final num total;

  const PrintBill({Key? key, required this.orders, required this.tableNo, required this.total})
      : super(key: key);

  @override
  State<PrintBill> createState() => _PrintBillState();
}

class _PrintBillState extends State<PrintBill> {
  PdfColor convertMaterialColorToPdfColor(Color color) {
    return PdfColor(
      color.red / 255,
      color.green / 255,
      color.blue / 255,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Table ${widget.tableNo} bill"),
      ),
      body: PdfPreview(
        build: (format) => _createPdf(
          context,
          format,
        ),
      ),
    );
  }

  Future<Uint8List> _createPdf(
    BuildContext bc,
    PdfPageFormat format,
  ) async {
    final pdf = pw.Document(
      version: PdfVersion.pdf_1_5,
      compress: true,
    );
    pdf.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(
          58.0 * PdfPageFormat.mm,
          150.0 * PdfPageFormat.mm,
        ),
        //pageFormat: format,
        build: (context) {
          return pw.Center(
            child: pw.Padding(
              padding:
                  const pw.EdgeInsets.only(top: 20, left: 8,right :8,bottom: 20),
              child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.start,
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Text("Restaurant Name !",
                        style: const pw.TextStyle(fontSize: 15)),
                    pw.SizedBox(height: 12),
                    pw.Text("Table No : ${widget.tableNo}",
                        style: const pw.TextStyle(fontSize: 12)),
                    pw.Padding(
                      padding: const pw.EdgeInsets.only(top: 50),
                      child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                        children: [
                          pw.Text(
                            "Dish Name",
                            style: pw.TextStyle(
                                color: convertMaterialColorToPdfColor(
                                    Theme.of(bc).colorScheme.inversePrimary),
                                fontSize: 9),
                          ),
                          pw.Text(
                            "Quantity",
                            style: pw.TextStyle(
                                color: convertMaterialColorToPdfColor(
                                    Theme.of(bc).colorScheme.inversePrimary),
                                fontSize: 9),
                          ),
                          pw.Text(
                            "Rate",
                            style: pw.TextStyle(
                                color: convertMaterialColorToPdfColor(
                                    Theme.of(bc).colorScheme.inversePrimary),
                                fontSize: 9),
                          ),
                          pw.Text(
                            "Price",
                            style: pw.TextStyle(
                                color: convertMaterialColorToPdfColor(
                                    Theme.of(bc).colorScheme.inversePrimary),
                                fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                    pw.Expanded(
                      child: pw.ListView.builder(
                        padding: const pw.EdgeInsets.symmetric(vertical: 25),
                        itemCount: widget.orders.length,
                        itemBuilder: (context, index) {
                          final order = widget.orders[index].data();

                          return pw.Padding(
                            padding: const pw.EdgeInsets.only(bottom: 12),
                            child: pw.SizedBox(
                              child: pw.Row(
                                mainAxisAlignment:
                                    pw.MainAxisAlignment.spaceAround,
                                children: [
                                  pw.Text('${order['dish_name']}',
                                      style: const pw.TextStyle(fontSize: 8)),
                                  pw.Text('${order['quantity']}',
                                      style: const pw.TextStyle(fontSize: 8)),
                                  pw.Text('${order['rate']}',
                                      style: const pw.TextStyle(fontSize: 8)),
                                  pw.Text('${order['price']}',
                                      style: const pw.TextStyle(fontSize: 8))
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    pw.Text("Total : ${widget.total}",style:  pw.TextStyle(fontSize: 17,fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 50),
                    pw.Text("Thank you :)",style: const pw.TextStyle(fontSize: 17)),
                    pw.Text("Visit Again !",style: const pw.TextStyle(fontSize: 17)),
                    
                  ]),
            ),
          );
        },
      ),
    );
    return pdf.save();
  }
}
