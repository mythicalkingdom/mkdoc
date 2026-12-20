#!/bin/sh
# A stand-in helper for tests/helper_test.pas: speaks the protocol of docs/HELPERS.md with fixed answers.
case "$1" in
describe)
  cat <<'J'
{"protocol":1,"name":"Fake Verses","actions":[
 {"id":"insert-verse","label":"Fake Verse...","menu":"Insert","edit":true,"key":"Ctrl+Alt+V"},
 {"id":"fail","label":"Fails"},
 {"id":"cancel","label":"Cancels"},
 {"id":"slides","label":"Fake Slides"}]}
J
  ;;
run)
  req=$(cat)
  case "$2" in
  insert-verse)
    case "$req" in
      *'"edit"'*) ref="Edited 1:1" ;;
      *) ref="Matthew 6:33" ;;
    esac
    cat <<J
{"ok":true,"notice":"Public domain.","data":{"ref":"$ref","module":"KJV"},
 "paragraphs":[{"style":"Bible Quote","runs":[
   {"text":"But seek ye first "},{"text":"the kingdom","italic":true},{"text":" of God. "},
   {"text":"$ref KJV","style":"Bible Reference"}]},
  {"style":"No Such Style","runs":[{"text":"second ä"}]}]}
J
    ;;
  slides)
    case "$req" in
      *'"program"'*'"mkpresent"'*) who=mkpresent ;;
      *) who=other ;;
    esac
    cat <<J
{"ok":true,"notice":"asked by $who","data":{"n":1},
 "slides":[
  {"layout":"Scripture","placeholders":{"body":[{"style":"Bible Quote","runs":[{"text":"Verse one"}]}],
    "footer":[{"runs":[{"text":"John 3:16"}]}]},"notes":[{"runs":[{"text":"note"}]}]},
  {"layout":"Lyrics","placeholders":{"body":[{"runs":[{"text":"Chorus"}]}]}}]}
J
    ;;
  fail) echo "module not found" >&2; exit 3 ;;
  cancel) echo '{"ok":false,"cancelled":true}' ;;
  esac
  ;;
esac
