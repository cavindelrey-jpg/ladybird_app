// lib/features/laboratory/ui/cs_workstation_view.dart
// Interactive 100% offline Computer Science Practical Workstation:
//   Tab 0: Pseudocode / Algorithm Runner with step-by-step variable trace table
//   Tab 1: Live Spreadsheet Modelling & Formula Engine (=SUM, =AVERAGE, =IF...)
//   Tab 2: Relational SQL Query Sandbox (students, subjects tables)

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import '../engines/cs_workstation_engine.dart';

class CsWorkstationView extends StatefulWidget {
  final int initialTab;
  final void Function(Map<String, double> trialValues, String note)?
      onRecordTrial;

  const CsWorkstationView({
    super.key,
    this.initialTab = 0,
    this.onRecordTrial,
  });

  @override
  State<CsWorkstationView> createState() => _CsWorkstationViewState();
}

class _CsWorkstationViewState extends State<CsWorkstationView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  // 1. Pseudocode Runner state
  final TextEditingController _codeCtrl = TextEditingController(
    text: '''// Sum of first N integers
SET n = 5
SET total = 0
FOR i = 1 TO n
  SET total = total + i
ENDFOR
PRINT total''',
  );
  PseudocodeRunResult _codeResult = const PseudocodeRunResult();

  // 2. Spreadsheet state (Columns A–D, Rows 1–7)
  late Map<String, String> _rawCells;
  late SpreadsheetResult _sheetResult;
  String _selectedCell = 'B6';
  final TextEditingController _formulaCtrl = TextEditingController();

  // 3. SQL Sandbox state
  final TextEditingController _sqlCtrl = TextEditingController(
    text:
        "SELECT name, form, average FROM students WHERE stream = 'Science' ORDER BY average DESC",
  );
  SqlQueryResult _sqlResult = const SqlQueryResult();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 2),
    );
    _rawCells = {
      'A1': 'Subject',
      'B1': 'Score',
      'C1': 'Coeff',
      'D1': 'Status',
      'A2': 'Physics',
      'B2': '78',
      'C2': '5',
      'D2': '=IF(B2>=50,"Pass","Fail")',
      'A3': 'Chemistry',
      'B3': '64',
      'C3': '4',
      'D3': '=IF(B3>=50,"Pass","Fail")',
      'A4': 'Biology',
      'B4': '82',
      'C4': '4',
      'D4': '=IF(B4>=50,"Pass","Fail")',
      'A5': 'Comp Sci',
      'B5': '91',
      'C5': '4',
      'D5': '=IF(B5>=50,"Pass","Fail")',
      'A6': 'Total',
      'B6': '=SUM(B2:B5)',
      'C6': '=SUM(C2:C5)',
      'D6': '=COUNT(B2:B5)',
      'A7': 'Average',
      'B7': '=AVERAGE(B2:B5)',
      'C7': '=MAX(B2:B5)',
      'D7': '=MIN(B2:B5)',
    };
    _formulaCtrl.text = _rawCells[_selectedCell] ?? '';
    _sheetResult = OfflineSpreadsheetEngine.evaluate(_rawCells);
    _codeResult = OfflinePseudocodeEngine.run(_codeCtrl.text);
    _sqlResult = OfflineSqlEngine.execute(_sqlCtrl.text);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _codeCtrl.dispose();
    _formulaCtrl.dispose();
    _sqlCtrl.dispose();
    super.dispose();
  }

  void _runCode() {
    HapticFeedback.lightImpact();
    final res = OfflinePseudocodeEngine.run(_codeCtrl.text);
    setState(() => _codeResult = res);
    if (res.error == null && widget.onRecordTrial != null) {
      widget.onRecordTrial!(
        {
          'steps': res.trace.length.toDouble(),
          'outputs': res.outputLines.length.toDouble(),
        },
        'Pseudocode executed (${res.trace.length} steps)',
      );
    }
  }

  void _applyCellFormula() {
    HapticFeedback.selectionClick();
    setState(() {
      _rawCells[_selectedCell] = _formulaCtrl.text.trim();
      _sheetResult = OfflineSpreadsheetEngine.evaluate(_rawCells);
    });
    if (widget.onRecordTrial != null) {
      final avg = _sheetResult.numericValues['B7'] ?? 0;
      final sum = _sheetResult.numericValues['B6'] ?? 0;
      widget.onRecordTrial!(
        {'total': sum, 'average': avg},
        'Updated $_selectedCell = ${_rawCells[_selectedCell]}',
      );
    }
  }

  void _runSql() {
    HapticFeedback.lightImpact();
    final res = OfflineSqlEngine.execute(_sqlCtrl.text);
    setState(() => _sqlResult = res);
    if (res.isOk && widget.onRecordTrial != null) {
      widget.onRecordTrial!(
        {
          'rows': res.rows.length.toDouble(),
          'cols': res.columns.length.toDouble(),
        },
        'SQL returned ${res.rows.length} row(s)',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ac = AppColors.of(context);
    final accent = ac.pur;

    return Column(
      children: [
        Container(
          color: ac.surf,
          child: TabBar(
            controller: _tabs,
            labelColor: accent,
            unselectedLabelColor: ac.txt2,
            indicatorColor: accent,
            labelStyle:
                GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600),
            tabs: const [
              Tab(text: 'Pseudocode'),
              Tab(text: 'Spreadsheet'),
              Tab(text: 'SQL Database'),
            ],
          ),
        ),
        Divider(height: 1, color: ac.bdr2),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _buildPseudocodeTab(ac, accent),
              _buildSpreadsheetTab(ac, accent),
              _buildSqlTab(ac, accent),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // TAB 0: PSEUDOCODE INTERPRETER & TRACE TABLE
  // ===========================================================================
  Widget _buildPseudocodeTab(AppColors ac, Color accent) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _presetButton(ac, 'Sum 1..N', () {
              _codeCtrl.text = '''SET n = 5
SET total = 0
FOR i = 1 TO n
  SET total = total + i
ENDFOR
PRINT total''';
              _runCode();
            }),
            _presetButton(ac, 'Factorial', () {
              _codeCtrl.text = '''SET n = 6
SET fact = 1
FOR k = 1 TO n
  SET fact = fact * k
ENDFOR
PRINT fact''';
              _runCode();
            }),
            _presetButton(ac, 'Grade Check', () {
              _codeCtrl.text = '''SET score = 74
IF score >= 50 THEN
  PRINT "PASS"
ELSE
  PRINT "FAIL"
ENDIF''';
              _runCode();
            }),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _codeCtrl,
          maxLines: 8,
          style: TextStyle(fontFamily: 'monospace', 
              fontSize: 12.5, color: ac.txt, height: 1.45),
          decoration: InputDecoration(
            filled: true,
            fillColor: ac.surf,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: ac.bdr),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 42,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: _runCode,
            icon: const Icon(Icons.play_arrow_rounded, size: 19),
            label: const Text('Run & Generate Trace Table'),
          ),
        ),
        const SizedBox(height: 14),
        if (_codeResult.error != null)
          _errorBox(ac, _codeResult.error!)
        else ...[
          Text(
            'Output (${_codeResult.outputLines.length} line(s))',
            style: GoogleFonts.sora(
                fontSize: 12.5, fontWeight: FontWeight.w700, color: ac.txt),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ac.surf,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ac.bdr),
            ),
            child: Text(
              _codeResult.outputLines.isEmpty
                  ? '(no PRINT output)'
                  : _codeResult.outputLines.join('\n'),
              style: TextStyle(fontFamily: 'monospace', 
                  fontSize: 12.5, color: accent, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Execution Trace (${_codeResult.trace.length} steps)',
            style: GoogleFonts.sora(
                fontSize: 12.5, fontWeight: FontWeight.w700, color: ac.txt),
          ),
          const SizedBox(height: 6),
          ..._codeResult.trace.take(25).map((t) => Container(
                margin: const EdgeInsets.only(bottom: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: ac.surf,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: ac.bdr2),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 34,
                      child: Text(
                        '#${t.step}',
                        style: TextStyle(fontFamily: 'monospace', 
                            fontSize: 11, color: ac.muted),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        t.statement,
                        style: TextStyle(fontFamily: 'monospace', 
                            fontSize: 11.5, color: ac.txt),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      t.variables.entries
                          .map((e) => '${e.key}=${e.value}')
                          .join(', '),
                      style: TextStyle(fontFamily: 'monospace', 
                          fontSize: 11, color: accent),
                    ),
                  ],
                ),
              )),
        ],
      ],
    );
  }

  // ===========================================================================
  // TAB 1: SPREADSHEET FORMULA ENGINE
  // ===========================================================================
  Widget _buildSpreadsheetTab(AppColors ac, Color accent) {
    const cols = ['A', 'B', 'C', 'D'];
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // Formula bar
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: accent),
              ),
              child: Text(
                _selectedCell,
                style: TextStyle(fontFamily: 'monospace', 
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _formulaCtrl,
                onSubmitted: (_) => _applyCellFormula(),
                style: TextStyle(fontFamily: 'monospace', fontSize: 12.5, color: ac.txt),
                decoration: InputDecoration(
                  hintText: 'Value or =SUM(B2:B5)',
                  hintStyle: GoogleFonts.inter(fontSize: 12, color: ac.muted),
                  filled: true,
                  fillColor: ac.surf,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: ac.bdr),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                minimumSize: const Size(64, 44),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: _applyCellFormula,
              child: const Text('Apply'),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Grid table
        Container(
          decoration: BoxDecoration(
            color: ac.surf,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: ac.bdr),
          ),
          child: Table(
            border: TableBorder.all(color: ac.bdr2, width: 0.8),
            columnWidths: const {
              0: FixedColumnWidth(28),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(color: ac.surf2),
                children: [
                  const SizedBox(height: 30),
                  ...cols.map((c) => SizedBox(
                        height: 30,
                        child: Center(
                          child: Text(
                            c,
                            style: TextStyle(fontFamily: 'monospace', 
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: ac.muted,
                            ),
                          ),
                        ),
                      )),
                ],
              ),
              for (int r = 1; r <= 7; r++)
                TableRow(
                  children: [
                    Container(
                      height: 38,
                      color: ac.surf2,
                      alignment: Alignment.center,
                      child: Text(
                        '$r',
                        style: TextStyle(fontFamily: 'monospace', 
                            fontSize: 11, color: ac.muted),
                      ),
                    ),
                    ...cols.map((c) {
                      final ref = '$c$r';
                      final isSel = ref == _selectedCell;
                      final val = _sheetResult.displayValues[ref] ?? '';
                      final isFormula =
                          (_rawCells[ref] ?? '').startsWith('=');
                      return InkWell(
                        onTap: () => setState(() {
                          _selectedCell = ref;
                          _formulaCtrl.text = _rawCells[ref] ?? '';
                        }),
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: isSel
                                ? accent.withValues(alpha: 0.14)
                                : Colors.transparent,
                            border: isSel
                                ? Border.all(color: accent, width: 1.4)
                                : null,
                          ),
                          alignment: Alignment.centerLeft,
                          child: Text(
                            val,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontFamily: 'monospace', 
                              fontSize: 11.5,
                              fontWeight: r == 1 || isFormula
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: isFormula ? accent : ac.txt,
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Supported formulas: =SUM(range), =AVERAGE(range), =MIN(range), =MAX(range), =COUNT(range), =IF(cond, a, b), and arithmetic (=B2*C2).',
          style: GoogleFonts.inter(fontSize: 11.5, color: ac.muted, height: 1.4),
        ),
      ],
    );
  }

  // ===========================================================================
  // TAB 2: RELATIONAL SQL SANDBOX
  // ===========================================================================
  Widget _buildSqlTab(AppColors ac, Color accent) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Text(
          'Tables: students (id, name, form, stream, average) • subjects (code, title, coefficient, department)',
          style: GoogleFonts.inter(fontSize: 11.5, color: ac.muted),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _presetButton(ac, 'Science Top Scores', () {
              _sqlCtrl.text =
                  "SELECT name, form, average FROM students WHERE stream = 'Science' ORDER BY average DESC";
              _runSql();
            }),
            _presetButton(ac, 'Class Average', () {
              _sqlCtrl.text = 'SELECT AVG(average) FROM students';
              _runSql();
            }),
            _presetButton(ac, 'Coeff >= 4 Subjects', () {
              _sqlCtrl.text =
                  'SELECT code, title, coefficient FROM subjects WHERE coefficient >= 4 ORDER BY coefficient DESC';
              _runSql();
            }),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _sqlCtrl,
          maxLines: 3,
          style: TextStyle(fontFamily: 'monospace', fontSize: 12.5, color: ac.txt),
          decoration: InputDecoration(
            filled: true,
            fillColor: ac.surf,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: ac.bdr),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 42,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: _runSql,
            icon: const Icon(Icons.play_arrow_rounded, size: 19),
            label: const Text('Execute SQL Query'),
          ),
        ),
        const SizedBox(height: 14),
        if (_sqlResult.error != null)
          _errorBox(ac, _sqlResult.error!)
        else if (_sqlResult.columns.isNotEmpty) ...[
          Text(
            '${_sqlResult.rows.length} row(s) returned (${_sqlResult.elapsedMs} ms)',
            style: GoogleFonts.inter(fontSize: 12, color: ac.muted),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStatePropertyAll(ac.surf2),
              border: TableBorder.all(color: ac.bdr2),
              columns: _sqlResult.columns
                  .map((c) => DataColumn(
                        label: Text(
                          c,
                          style: TextStyle(fontFamily: 'monospace', 
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ))
                  .toList(),
              rows: _sqlResult.rows
                  .map((row) => DataRow(
                        cells: row
                            .map((cell) => DataCell(Text(
                                  cell,
                                  style: GoogleFonts.inter(
                                      fontSize: 12.5, color: ac.txt),
                                )))
                            .toList(),
                      ))
                  .toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _presetButton(AppColors ac, String label, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(7),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: ac.surf,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: ac.bdr),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
              fontSize: 11.5, fontWeight: FontWeight.w600, color: ac.txt2),
        ),
      ),
    );
  }

  Widget _errorBox(AppColors ac, String msg) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ac.red.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ac.red.withValues(alpha: 0.45)),
      ),
      child: Text(
        msg,
        style: GoogleFonts.inter(fontSize: 12.5, color: ac.red),
      ),
    );
  }
}
