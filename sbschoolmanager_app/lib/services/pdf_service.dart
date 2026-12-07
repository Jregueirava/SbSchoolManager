import "dart:typed_data";
import "package:pdf/pdf.dart";
import "package:pdf/widgets.dart" as pw;
import "package:printing/printing.dart";
import "../core/utils/alquilar_calculos.dart";
import "../core/utils/fecha_formato.dart";
import "../models/alumno.dart";
import "../models/alquilar.dart";

class PdfService {
  Future<Uint8List> generarInformeAlquilerBytes({
    required Alumno alumno,
    required List<Alquilar> alquileres,
  }) async {
    final fontRegular = await PdfGoogleFonts.robotoRegular();
    final fontBold    = await PdfGoogleFonts.robotoBold();

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: fontRegular,
        bold: fontBold,
      ),
    );

    // Calcula el coste total de todos los alquileres
    final totalGeneral = alquileres.fold<double>(
      0,
      (suma, alquilar) => suma + alquilar.total,
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        header: (context) => _construirCabecera(alumno),
        footer: (context) => _construirPiePagina(context),
        build: (context) => [
          pw.SizedBox(height: 24),
          _construirInfoAlumno(alumno),
          pw.SizedBox(height: 24),
          _construirTituloSeccion("Detalle de alquileres"),
          pw.SizedBox(height: 12),
          _construirTablaAlquileres(alquileres),
          pw.SizedBox(height: 24),
          _construirResumenTotal(totalGeneral),
        ],
      ),
    );

    return pdf.save();
  }

  // Seccionado del PDF

  pw.Widget _construirCabecera(Alumno alumno) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 12),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: PdfColors.deepOrange, width: 2),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            "Escuela Skate",
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.deepOrange,
            ),
          ),
          pw.Text(
            "Informe de material alquilado",
            style: pw.TextStyle(
              fontSize: 12,
              color: PdfColors.grey600,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _construirPiePagina(pw.Context context) {
    const estilo = pw.TextStyle(fontSize: 10, color: PdfColors.grey);

    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            "Generado el ${FechaFormato.paraPantalla(DateTime.now())}",
            style: estilo,
          ),
          pw.Text(
            "Página ${context.pageNumber} de ${context.pagesCount}",
            style: estilo,
          ),
        ],
      ),
    );
  }

  pw.Widget _construirInfoAlumno(Alumno alumno) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.orange50,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: PdfColors.orange200),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            "Datos del alumno",
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 13,
              color: PdfColors.deepOrange,
            ),
          ),
          pw.SizedBox(height: 8),
          _filaInfo("Nombre", "${alumno.nombre} ${alumno.apellido}"),
          _filaInfo("DNI", alumno.dni),
          _filaInfo("Edad", "${alumno.edad} años"),
        ],
      ),
    );
  }

  pw.Widget _filaInfo(String etiqueta, String valor) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 80,
            child: pw.Text(
              "$etiqueta:",
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 11,
                color: PdfColors.grey700,
              ),
            ),
          ),
          pw.Text(valor, style: const pw.TextStyle(fontSize: 11)),
        ],
      ),
    );
  }

  pw.Widget _construirTituloSeccion(String titulo) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: const pw.BoxDecoration(
        color: PdfColors.deepOrange,
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Text(
        titulo,
        style: pw.TextStyle(
          color: PdfColors.white,
          fontWeight: pw.FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  pw.Widget _construirTablaAlquileres(List<Alquilar> alquileres) {
    // Cabecera tabla
    final encabezados = [
      "Material",
      "Fecha incio",
      "Fecha fin",
      "Días",
      "Precio/día",
      "Total",
    ];

    // Filas datos
    final filas = alquileres.map((alquilar) {
      return [
        alquilar.material.tipoMaterial,
        FechaFormato.paraPantalla(alquilar.inicio),
        FechaFormato.paraPantalla(alquilar.fin),
        "${alquilar.dias}",
        "${alquilar.material.precio.toStringAsFixed(2)} €",
        "${alquilar.total.toStringAsFixed(2)} €",
      ];
    }).toList();

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      columnWidths: {
        0: const pw.FlexColumnWidth(2.5),
        1: const pw.FlexColumnWidth(1.8),
        2: const pw.FlexColumnWidth(1.8),
        3: const pw.FlexColumnWidth(0.8),
        4: const pw.FlexColumnWidth(1.5),
        5: const pw.FlexColumnWidth(1.5),
      },
      children: [
        // Fila de encabezado
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: encabezados.map(_celdaEncabezado).toList(),
        ),
        // Fila de datos alternando color de fondo
        for (final (indice, fila) in filas.indexed)
          pw.TableRow(
            decoration: pw.BoxDecoration(
              color: indice.isEven ? PdfColors.white : PdfColors.grey50,
            ),
            children: fila.map(_celdaDato).toList(),
          ),
      ],
    );
  }

  pw.Widget _celdaEncabezado(String texto) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: pw.Text(
        texto,
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          fontSize: 10,
          color: PdfColors.grey800,
        ),
      ),
    );
  }

  pw.Widget _celdaDato(String texto) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      child: pw.Text(texto, style: const pw.TextStyle(fontSize: 10)),
    );
  }

  pw.Widget _construirResumenTotal(double total) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: pw.BoxDecoration(
          color: PdfColors.deepOrange,
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Text(
          "Total a pagar: ${total.toStringAsFixed(2)} €",
          style: pw.TextStyle(
            color: PdfColors.white,
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ),
    );
  }
}