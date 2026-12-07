import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';

class CsvReaderScreen extends StatefulWidget {
  const CsvReaderScreen({super.key});

  @override
  State<CsvReaderScreen> createState() => _CsvReaderScreenState();
}

class _CsvReaderScreenState extends State<CsvReaderScreen> {
  String? _fileName;
  List<String> _headers = [];
  List<List<dynamic>> _dataRows = [];
  int _currentIndex = 0;
  bool _isPlaying = false;
  Timer? _timer;

  Future<void> _pickAndLoadCsv() async {
    _stopReplay();

    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result.isEmpty) return;

      final picked = result.single;
      if (picked.path == null) return;

      String content = await File(picked.path!).readAsString();
      content = content.replaceFirst('\uFEFF', '').replaceAll('\r\n', '\n');

      if (content.trim().isEmpty) return;
      final firstLine = content.split('\n').first;
      final delimiter = firstLine.contains(';') ? ';' : ',';

      final parsed = CsvToListConverter(
        fieldDelimiter: delimiter,
        eol: '\n',
        shouldParseNumbers: true,
      ).convert(content);

      final cleanRows = parsed.where((row) => row.isNotEmpty).toList();
      if (cleanRows.length < 2) return;

      setState(() {
        _fileName = picked.name;
        _headers = cleanRows.first.map((e) => e.toString().trim()).toList();
        _dataRows = cleanRows.sublist(1);
        _currentIndex = 0;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('خطأ أثناء قراءة الملف: $e')));
    }
  }

  void _togglePlayPause() {
    if (_dataRows.isEmpty) return;

    if (_isPlaying) {
      _stopReplay();
    } else {
      if (_currentIndex >= _dataRows.length - 1) {
        setState(() => _currentIndex = 0);
      }
      setState(() => _isPlaying = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_currentIndex < _dataRows.length - 1) {
          setState(() => _currentIndex++);
        } else {
          _stopReplay();
        }
      });
    }
  }

  void _stopReplay() {
    _timer?.cancel();
    if (mounted) setState(() => _isPlaying = false);
  }

  void _resetReplay() {
    _stopReplay();
    setState(() => _currentIndex = 0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasData = _dataRows.isNotEmpty;
    final currentRow = hasData ? _dataRows[_currentIndex] : [];

    final int startPreview = (_currentIndex - 2).clamp(0, _dataRows.length);
    final int endPreview = (startPreview + 15).clamp(0, _dataRows.length);

    return Scaffold(
      appBar: AppBar(
        title: const Text('OBD-II CSV Reader & Simulator'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: _pickAndLoadCsv,
              icon: const Icon(Icons.upload_file),
              label: const Text('Select CSV File (live.csv)'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 12),
            if (!hasData)
              const Expanded(
                child: Center(
                  child: Text(
                    'اضغطي على الزر أعلاه لاختيار ملف CSV من جهازك',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ),
              )
            else ...[
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'File: $_fileName',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            'Rows: ${_dataRows.length}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Columns (${_headers.length}): ${_headers.join(', ')}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                      const Divider(height: 16),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: _togglePlayPause,
                            icon: Icon(
                              _isPlaying ? Icons.pause : Icons.play_arrow,
                            ),
                            label: Text(_isPlaying ? 'Pause' : 'Play'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: _resetReplay,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Reset'),
                          ),
                          const Spacer(),
                          Text(
                            'Row: ${_currentIndex + 1} / ${_dataRows.length}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Slider(
                        value: _currentIndex.toDouble(),
                        min: 0,
                        max: (_dataRows.length - 1).toDouble(),
                        onChanged: (value) {
                          setState(() => _currentIndex = value.toInt());
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Current Row Values:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 82,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _headers.length,
                  itemBuilder: (context, colIndex) {
                    final val = colIndex < currentRow.length
                        ? currentRow[colIndex].toString()
                        : '-';
                    return Container(
                      width: 145,
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.blueGrey.shade200),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _headers[colIndex],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            val,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Data Table Preview:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowHeight: 40,
                        dataRowMinHeight: 34,
                        dataRowMaxHeight: 38,
                        columns: [
                          const DataColumn(label: Text('#')),
                          ..._headers.map(
                            (h) => DataColumn(
                              label: Text(
                                h,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                        rows: List.generate(endPreview - startPreview, (i) {
                          final actualRowIdx = startPreview + i;
                          final row = _dataRows[actualRowIdx];
                          final isCurrent = actualRowIdx == _currentIndex;

                          return DataRow(
                            selected: isCurrent,
                            color: WidgetStateProperty.resolveWith<Color?>(
                              (states) =>
                                  isCurrent ? Colors.amber.shade100 : null,
                            ),
                            cells: [
                              DataCell(Text('${actualRowIdx + 1}')),
                              ...List.generate(_headers.length, (colIdx) {
                                final cellVal = colIdx < row.length
                                    ? row[colIdx].toString()
                                    : '';
                                return DataCell(Text(cellVal));
                              }),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
