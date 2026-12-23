"""Build www/field_protocol.pdf and www/field_data_sheet.pdf.
Run from the project folder:  python tools/make_field_pdfs.py   (needs reportlab)
Keep the protocol text in step with R/protocol.R.
"""
from reportlab.lib.pagesizes import letter, landscape
from reportlab.lib import colors
from reportlab.lib.units import inch
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle

REGION = "Developed only for the Cariboo Region of British Columbia, Canada. Use elsewhere is not advised."
SCREEN = ("Screening tool only: do not treat as a definitive classification unless supported by other "
          "evidence (e.g. telemetry, camera, seasonal occupancy).")
CITE = ("Symes, S. A., Klafki, R., Packham, R. and Larsen, K. W. 2019. Discriminating different-purpose "
        "burrows of the North American badger <i>Taxidea taxus</i>. Wildlife Biology 2019: wlb.00528. "
        "doi:10.2981/wlb.00528")

STEPS = [
    ("Before you start",
     "Do not disturb burrows. Badgers are an endangered species and their burrows are legally protected; "
     "follow all applicable laws, permits and safety procedures. The study measured burrows in late June to July, when they were unoccupied. Bring a GPS, "
     "a measuring tape (at least 5 m) and the field data sheet."),
    ("1. Find the main entrance",
     "The main entrance is the one with the largest soil fan (the mound of excavated soil). It should be intact "
     "(not caved in or filled with soil), free of debris, and may show badger tracks."),
    ("2. Record the location",
     "Record latitude and longitude at the main entrance in decimal degrees (WGS84), with the GPS accuracy. "
     "Treat this location as sensitive."),
    ("3. Count the entrances",
     "Count every entrance belonging to the same burrow, including the main entrance (minimum 1)."),
    ("4. Measure the soil fan length",
     "Measure the maximum length of the soil fan at the main entrance, in centimetres, along its longest axis. "
     "Enter 0 if there is no fan."),
    ("5. Lay out the 2 m plot",
     "All cover estimates use a circular plot of 2 m radius centred on the main entrance."),
    ("6. Estimate cover (nearest 5%)",
     "Visually estimate the percentage of the plot covered by each of: grass; coarse woody debris (pieces "
     "&gt;10 cm diameter); litter; tree canopy (overhead); and shrubs. Estimate each one separately: layers overlap, "
     "so the five values do not need to add up to 100%."),
    ("7. Record the confirmed type, if known",
     "If you know how the burrow is used, record it (natal, summer or winter) and the evidence: e.g. telemetry, "
     "camera, kits seen, or repeated occupancy over winter. Burrows with confirmed types are the most valuable "
     "contributions."),
    ("8. Classify and contribute",
     "Enter the measurements on the 'Classify a burrow' or 'Batch' tab of the app, then submit them with the "
     "location on the 'Contribute data' tab."),
]

ss = getSampleStyleSheet()
body = ParagraphStyle("body", parent=ss["BodyText"], fontSize=10.5, leading=14)
h1 = ParagraphStyle("h1", parent=ss["Title"], fontSize=18, spaceAfter=4, alignment=0)
h2 = ParagraphStyle("h2", parent=ss["Heading3"], fontSize=12, spaceBefore=8, spaceAfter=2,
                    textColor=colors.HexColor("#5B4636"))
small = ParagraphStyle("small", parent=body, fontSize=8.5, leading=11, textColor=colors.HexColor("#555555"))
warn = ParagraphStyle("warn", parent=body, fontSize=10, leading=13, backColor=colors.HexColor("#FFF3CD"),
                      borderColor=colors.HexColor("#E0C36B"), borderWidth=0.75, borderPadding=6)


def protocol(path):
    doc = SimpleDocTemplate(path, pagesize=letter, leftMargin=0.8 * inch, rightMargin=0.8 * inch,
                            topMargin=0.7 * inch, bottomMargin=0.7 * inch,
                            title="Badger Burrow Field Protocol")
    s = [Paragraph("Badger Burrow Field Protocol", h1),
         Paragraph("For use with the Badger Burrow Classifier", small), Spacer(1, 8),
         Paragraph(f"<b>{REGION}</b><br/><b>{SCREEN}</b>", warn), Spacer(1, 10)]
    for head, text in STEPS:
        s += [Paragraph(head, h2), Paragraph(text, body)]
    s += [Spacer(1, 10), Paragraph("<b>More information on badgers and their conservation in B.C.:</b> "
                                   "badgers.bc.ca (report a sighting at badgers.bc.ca/report-a-badger)", body),
          Spacer(1, 10), Paragraph("Based on the methods of: " + CITE, small)]
    doc.build(s)


def data_sheet(path):
    doc = SimpleDocTemplate(path, pagesize=landscape(letter), leftMargin=0.4 * inch, rightMargin=0.4 * inch,
                            topMargin=0.45 * inch, bottomMargin=0.4 * inch, title="Badger Burrow Field Data Sheet")
    hdr = ParagraphStyle("hdr", parent=body, fontSize=8, leading=9.5, alignment=1)
    cols = ["Burrow ID", "Date", "Observer", "Latitude\n(dec. deg.)", "Longitude\n(dec. deg.)",
            "No. of\nentrances", "Fan length\n(cm)", "Grass\n%", "Coarse woody\ndebris %", "Litter\n%",
            "Canopy\n%", "Shrub\n%", "Confirmed type\n(N / S / W / ?)", "Evidence /\nnotes"]
    widths = [0.65, 0.6, 0.7, 0.8, 0.8, 0.68, 0.66, 0.5, 0.74, 0.5, 0.6, 0.5, 0.85, 1.62]
    rows = [[Paragraph(c.replace("\n", "<br/>"), hdr) for c in cols]] + [[""] * len(cols) for _ in range(14)]
    t = Table(rows, colWidths=[w * inch for w in widths], rowHeights=[0.42 * inch] + [0.36 * inch] * 14)
    t.setStyle(TableStyle([
        ("GRID", (0, 0), (-1, -1), 0.6, colors.HexColor("#777777")),
        ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#EFE9E4")),
        ("BACKGROUND", (7, 1), (11, -1), colors.HexColor("#F7F7F7")),
        ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
    ]))
    s = [Paragraph("Badger Burrow Field Data Sheet", ParagraphStyle("t", parent=h1, fontSize=15)),
         Paragraph("Site / project: ______________________________ &nbsp;&nbsp; GPS datum: WGS84 &nbsp;&nbsp; "
                   "Page ___ of ___", body), Spacer(1, 6), t, Spacer(1, 5),
         Paragraph("Main entrance = the one with the largest soil fan. Cover estimates (shaded) to nearest 5% in a "
                   "2 m radius plot centred on the main entrance; coarse woody debris = pieces &gt;10 cm diameter; "
                   "layers overlap, so totals need not equal 100%. " + REGION + " Screening tool only.", small)]
    doc.build(s)


if __name__ == "__main__":
    import os
    os.makedirs("www", exist_ok=True)
    protocol("www/field_protocol.pdf")
    data_sheet("www/field_data_sheet.pdf")
    print("Built www/field_protocol.pdf and www/field_data_sheet.pdf")
