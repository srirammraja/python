"""Add and verify the native Excel PivotTable in the generated workbook."""

from pathlib import Path
import sys

import win32com.client


WORKBOOK_PATH = Path(__file__).parent / "data" / "trendpulse_briefing.xlsx"


def main() -> None:
    workbook_path = Path(sys.argv[1]) if len(sys.argv) > 1 else WORKBOOK_PATH
    workbook_path = workbook_path.resolve()
    if not workbook_path.is_file():
        raise FileNotFoundError(f"Workbook not found: {workbook_path}")

    excel = win32com.client.DispatchEx("Excel.Application")
    excel.Visible = False
    excel.DisplayAlerts = False
    workbook = None
    try:
        workbook = excel.Workbooks.Open(str(workbook_path), UpdateLinks=0)
        records = workbook.Worksheets("TrendingRecords")
        pivot_sheet = workbook.Worksheets("PivotSummary")

        for index in range(pivot_sheet.PivotTables().Count, 0, -1):
            pivot_sheet.PivotTables(index).TableRange2.Clear()
        pivot_sheet.Cells.Clear()

        source = records.Range(f"A1:J{records.UsedRange.Rows.Count}")
        cache = workbook.PivotCaches().Create(1, source, 6)
        pivot = cache.CreatePivotTable(
            pivot_sheet.Range("A1"), "TrendPulsePivot"
        )
        fields = pivot.PivotFields()
        fields.Item("category_name").Orientation = 1
        fields.Item("country").Orientation = 2
        average_views = fields.Item("views")
        average_views.Orientation = 4
        average_views.Function = -4106
        average_views.Name = "Average views"
        pivot.RefreshTable()

        excel.CalculateFullRebuild()
        workbook.Save()

        if pivot_sheet.PivotTables().Count != 1:
            raise RuntimeError("The native PivotTable was not saved.")
        if not records.AutoFilterMode:
            raise RuntimeError("The records filter is missing.")
        if records.Range(
            f"E2:E{records.UsedRange.Rows.Count}"
        ).FormatConditions.Count == 0:
            raise RuntimeError("The top-10% conditional format is missing.")
        if workbook.Names.Item("ViewRange") is None:
            raise RuntimeError("The ViewRange named range is missing.")

        summary = workbook.Worksheets("Summary")
        print(f"Native PivotTables: {pivot_sheet.PivotTables().Count}")
        print(f"GB record count (Summary!B7): {summary.Range('B7').Value:,.0f}")
        print(f"US record count (Summary!B6): {summary.Range('B6').Value:,.0f}")
        print(f"Music average views (Summary!B14): {summary.Range('B14').Value:,.2f}")
    finally:
        if workbook is not None:
            workbook.Close(SaveChanges=True)
        excel.Quit()


if __name__ == "__main__":
    main()
