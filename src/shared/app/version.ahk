; ============================================================
; shared/app/version.ahk
; The versions of both apps are only in VERSION.json.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; app = "macro", "pvp" or "cook". In the exe build.ps1 has put the number here already
AppVersion(app) {
    FileRead, text, VERSION.json
    Return RegExMatch(text, """" app """\s*:\s*""(\d+\.\d+\.\d+)""", m) ? m1 : "0.0.0"
}
