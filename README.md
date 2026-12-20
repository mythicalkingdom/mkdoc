# mkdoc

The document layer of the MK programs (mkwrite, mkpresent ...): one source that they all build against, so that there
are no copies to keep in sync. It sits above [mkrtl](../mkrtl) (the operating-system layer) and below the programs.
Free Pascal 3.2.2, Linux first, Windows kept working. GPL-3.0-or-later. **No GUI** (no LCL, no BGRABitmap).

| unit | what |
|---|---|
| uImage | picture data (PNG, JPEG) helpers |
| uRich | the rich text model: `TRichDoc`, paragraphs, runs, paragraph and character styles with parts, tables, pictures, notes, undo |
| uLayout | line breaking and pagination of a `TRichDoc`, through a `TTextMeasurer` (screen, PDF or fixed widths for tests); `Flat` lays out a strip of a given width |
| uOdt | OpenDocument Text load and save |
| uDocx, uDocxOut | Word import and export |
| uRtf, uRtfOut | RTF import and export |
| uHtml, uHtmlIn | HTML export and import |
| uMarkdown | Markdown import and export |
| uPdf | PDF export with the installed TrueType fonts embedded as subsets |
| uHelper | helper programs: the JSON protocol on stdin/stdout (docs in mkwrite's `docs/HELPERS.md`) |
| uToc | table of contents |
| uClip | clipboard formats (HTML and RTF) |
| uCount | word and character counts |
| uSmart | smart quotes and dashes |
| uRecovery | autosave and crash recovery files |

## Use

Build against a sibling checkout: `fpc -Fu../mkdoc/src ...`. The programs take the path from `MKDOC` (default `../mkdoc`;
a release has it as a git submodule, as mkrtl). `make test` runs the unit tests; `tools/check-consumers.sh` builds and
tests the programs that use it.

## Rules

* **Layering:** a unit here uses only units here, the compiler's own and the FPC packages (fcl-xml, fcl-pdf, zipper ...).
  Nothing from a program's `gui/`.
* **Only add.** Do not rename, re-sign or change the behaviour of anything a unit exports. If a signature has to
  change, add a new routine and leave the old one. A routine that exists for one program's conventions stays in that program.
* **Look in the family first.** Before writing a function, search mkwrite, mkpresent and mkrtl for one that exists.
  Move it here; do not write a second one.
* **A new unit or routine comes with a test** in `tests/` (named `*_test.pas`; `make test` finds it by name).
* **Files on disk do not change because of a move.** The foreign namespace of ODT files is still `urn:mkwrite:1`
  (and `urn:mkwrite:extensions:1.0` on the root), and the PDF producer string is still `mkwrite`; they are the names of
  a file format, not of a program. Making either configurable is an addition, not a rename.
* Programs take a change when they move their mkdoc checkout forward; `tools/check-consumers.sh` is run first, and a
  program that fails to build is fixed or the change is changed, not left.

## Known leftovers from the move out of mkwrite

* `uHelper` writes "Helper programs for mkwrite" into a new `helpers.txt`; `uPdf` always writes the producer `mkwrite`.
  Both should become settings of the program that calls.
* `uPdf` keeps its font lookup, measurer and line drawing private; mkpresent's `uSlidePdf` has adapted copies. They
  should move into a unit both use.
* `uOdt.SaveOdt` is one large procedure; splitting out the writing of styles and paragraphs would let mkpresent's
  `uOdp` call them directly.
* `TLayout` takes the text width from the root document's page setup; a width of its own (for slide frames) would let
  frames be real stories of one document.
