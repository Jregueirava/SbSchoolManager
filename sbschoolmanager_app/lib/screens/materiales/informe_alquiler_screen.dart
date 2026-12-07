import "dart:typed_data";
import "package:flutter/foundation.dart" show kIsWeb;
import "package:flutter/material.dart";
import "package:printing/printing.dart";
import "package:share_plus/share_plus.dart";
import "../../config/app_colors.dart";
import "../../models/alumno.dart";
import "../../models/alquilar.dart";
import "../../services/alquilar_service.dart";
import "../../services/pdf_service.dart";
import "../../core/errors/app_exception.dart";

class InformeAlquilerScreen extends StatefulWidget {
  final Alumno alumno;

  const InformeAlquilerScreen({super.key, required this.alumno});

  @override
  State<InformeAlquilerScreen> createState() => _InformeAlquilerScreenState();
}

class _InformeAlquilerScreenState extends State<InformeAlquilerScreen> {
  final AlquilarService _alquilarService = AlquilarService();
  final PdfService      _pdfService      = PdfService();

  List<Alquilar> _alquileres = [];
  Uint8List?     _pdfBytes;
  bool           _cargando     = true;
  bool           _generandoPdf = false;
  bool           _enviando     = false;
  String?        _error;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() {
      _cargando = true;
      _error    = null;
    });
    try {
      final alquileres = await _alquilarService
          .obtenerPorAlumno(widget.alumno.codAlumno!);
      if (!mounted) return;
      setState(() {
        _alquileres = alquileres;
        _cargando   = false;
      });
    } on NetworkException catch (e) {
      if (!mounted) return;
      setState(() {
        _error    = e.mensaje;
        _cargando = false;
      });
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() {
        _error    = e.mensaje;
        _cargando = false;
      });
    }
  }

  String get _nombreArchivoPdf {
    final limpio =
        "alquiler_${widget.alumno.nombre}_${widget.alumno.apellido}.pdf"
            .replaceAll(RegExp(r"\s+"), "_");
    return limpio;
  }

  Future<void> _generarYVisualizarPdf({bool abrirVista = true}) async {
    setState(() => _generandoPdf = true);
    try {
      final bytes = await _pdfService.generarInformeAlquilerBytes(
        alumno:     widget.alumno,
        alquileres: _alquileres,
      );
      if (!mounted) return;
      setState(() {
        _pdfBytes     = bytes;
        _generandoPdf = false;
      });
      if (abrirVista) {
        _mostrarPrevisualizacion(bytes);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _generandoPdf = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al generar el PDF: $e"),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  // Abre el menú para compartir / enviar el PDF adjunto en móvil o Web
  Future<void> _enviarPorEmail() async {
    if (_pdfBytes == null) {
      await _generarYVisualizarPdf(abrirVista: false);
    }
    if (_pdfBytes == null) return;

    setState(() => _enviando = true);
    try {
      final asunto =
          "Informe de alquiler — ${widget.alumno.nombre} ${widget.alumno.apellido}";
      final cuerpo =
          "Adjunto encontrarás el informe de material alquilado "
          "correspondiente a ${widget.alumno.nombre} ${widget.alumno.apellido}.";

      if (kIsWeb) {
        await Printing.sharePdf(
          bytes: _pdfBytes!,
          filename: _nombreArchivoPdf,
        );
      } else {
        await Share.shareXFiles(
          [
            XFile.fromData(
              _pdfBytes!,
              name: _nombreArchivoPdf,
              mimeType: "application/pdf",
            ),
          ],
          subject: asunto,
          text: cuerpo,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error al enviar/compartir el PDF: $e"),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  // Calcula el total general de todos los alquileres
  double get _totalGeneral {
    return _alquileres.fold(0, (suma, a) {
      final inicio = DateTime.parse(a.fechaInicio);
      final fin    = DateTime.parse(a.fechaFin);
      final dias   = fin.difference(inicio).inDays;
      return suma + dias * a.material.precio;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Informe · ${widget.alumno.nombre} ${widget.alumno.apellido}",
        ),
        actions: [
          if (!_cargando && _error == null && _alquileres.isNotEmpty)
            _enviando
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    icon: const Icon(Icons.send),
                    tooltip: "Enviar por email",
                    onPressed: _enviando ? null : _enviarPorEmail,
                  ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _VistaError(mensaje: _error!, onRetry: _cargarDatos)
              : _alquileres.isEmpty
                  ? const _VistaVacia()
                  : _construirContenido(),
    );
  }

  Widget _construirContenido() {
    return Column(
      children: [
        _TarjetaResumen(
          alumno:   widget.alumno,
          cantidad: _alquileres.length,
          total:    _totalGeneral,
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _alquileres.length,
            itemBuilder: (context, index) {
              final alquiler = _alquileres[index];
              return _TarjetaAlquiler(alquiler: alquiler);
            },
          ),
        ),
        _BarraAcciones(
          generandoPdf:          _generandoPdf,
          enviando:              _enviando,
          pdfGenerado:           _pdfBytes != null,
          onGenerarYVisualizar:  () => _generarYVisualizarPdf(abrirVista: true),
          onEnviarEmail:         _enviarPorEmail,
          onVisualizarExistente: _pdfBytes != null
              ? () => _mostrarPrevisualizacion(_pdfBytes!)
              : null,
        ),
      ],
    );
  }

  void _mostrarPrevisualizacion(Uint8List pdfBytes) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _PantallaPrevisualizacion(
          pdfBytes:      pdfBytes,
          alumno:        widget.alumno,
          nombreArchivo: _nombreArchivoPdf,
        ),
      ),
    );
  }
}

// Widgets auxiliares de la pantalla

class _TarjetaResumen extends StatelessWidget {
  final Alumno alumno;
  final int    cantidad;
  final double total;

  const _TarjetaResumen({
    required this.alumno,
    required this.cantidad,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const CircleAvatar(radius: 24, child: Icon(Icons.person, size: 28)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${alumno.nombre} ${alumno.apellido}",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  "DNI: ${alumno.dni}",
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "$cantidad alquiler${cantidad != 1 ? "es" : ""}",
                style: const TextStyle(fontSize: 13),
              ),
              Text(
                "${total.toStringAsFixed(2)} €",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TarjetaAlquiler extends StatelessWidget {
  final Alquilar alquiler;

  const _TarjetaAlquiler({required this.alquiler});

  @override
  Widget build(BuildContext context) {
    final inicio = DateTime.parse(alquiler.fechaInicio);
    final fin    = DateTime.parse(alquiler.fechaFin);
    final dias   = fin.difference(inicio).inDays;
    final total  = dias * alquiler.material.precio;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.inventory_2, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alquiler.material.tipoMaterial,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${_formatFecha(inicio)} → ${_formatFecha(fin)}",
                    style: TextStyle(
                        fontSize: 12, color: AppColors.grisMedio),
                  ),
                  Text(
                    "$dias días · ${alquiler.material.precio.toStringAsFixed(2)} €/día",
                    style: TextStyle(
                        fontSize: 12, color: AppColors.grisMedio),
                  ),
                ],
              ),
            ),
            Text(
              "${total.toStringAsFixed(2)} €",
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  String _formatFecha(DateTime f) =>
      "${f.day.toString().padLeft(2, "0")}/"
      "${f.month.toString().padLeft(2, "0")}/"
      "${f.year}";
}

class _BarraAcciones extends StatelessWidget {
  final bool          generandoPdf;
  final bool          enviando;
  final bool          pdfGenerado;
  final VoidCallback  onGenerarYVisualizar;
  final VoidCallback  onEnviarEmail;
  final VoidCallback? onVisualizarExistente;

  const _BarraAcciones({
    required this.generandoPdf,
    required this.enviando,
    required this.pdfGenerado,
    required this.onGenerarYVisualizar,
    required this.onEnviarEmail,
    this.onVisualizarExistente,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(color: AppColors.grisFondo),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: generandoPdf
                  ? null
                  : pdfGenerado
                      ? onVisualizarExistente
                      : onGenerarYVisualizar,
              icon: generandoPdf
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(pdfGenerado
                      ? Icons.picture_as_pdf
                      : Icons.picture_as_pdf_outlined),
              label: Text(
                generandoPdf
                    ? "Generando..."
                    : pdfGenerado
                        ? "Ver PDF"
                        : "Generar PDF",
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: (generandoPdf || enviando) ? null : onEnviarEmail,
              icon: enviando
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.email_outlined),
              label: Text(enviando ? "Enviando..." : "Enviar email"),
            ),
          ),
        ],
      ),
    );
  }
}

class _VistaError extends StatelessWidget {
  final String       mensaje;
  final VoidCallback onRetry;

  const _VistaError({required this.mensaje, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(mensaje, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text("Reintentar"),
            ),
          ],
        ),
      ),
    );
  }
}

class _VistaVacia extends StatelessWidget {
  const _VistaVacia();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.grisClaro),
          SizedBox(height: 16),
          Text(
            "Este alumno no tiene alquileres registrados",
            style: TextStyle(fontSize: 16, color: AppColors.grisClaro),
          ),
        ],
      ),
    );
  }
}

// Pantalla de previsualización del PDF

class _PantallaPrevisualizacion extends StatelessWidget {
  final Uint8List pdfBytes;
  final Alumno    alumno;
  final String    nombreArchivo;

  const _PantallaPrevisualizacion({
    required this.pdfBytes,
    required this.alumno,
    required this.nombreArchivo,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("PDF · ${alumno.nombre} ${alumno.apellido}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () async {
              if (kIsWeb) {
                await Printing.sharePdf(
                  bytes: pdfBytes,
                  filename: nombreArchivo,
                );
              } else {
                await Share.shareXFiles(
                  [
                    XFile.fromData(
                      pdfBytes,
                      name: nombreArchivo,
                      mimeType: "application/pdf",
                    ),
                  ],
                  subject:
                      "Informe de alquiler — ${alumno.nombre} ${alumno.apellido}",
                );
              }
            },
          ),
        ],
      ),
      body: PdfPreview(
        build: (_) async => pdfBytes,
        allowPrinting: true,
        allowSharing: true,
        canChangeOrientation: false,
        canChangePageFormat: false,
        pdfFileName: nombreArchivo,
      ),
    );
  }
}