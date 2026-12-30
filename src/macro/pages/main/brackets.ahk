; ============================================================
; macro/pages/main/brackets.ahk
; The math of a plan: which lines are one session of 65 % body fatigue together.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Numbers
; ------------------------------------------------------------

; 32.50 = 32.5 and 65.00 = 65
PLAN_Num(x) {
    return RegExReplace(Round(x, 2), "\.?0+$")
}

; What is typed in a % box as a number, "" = nothing
PLAN_Val(text) {
    x := RTrim(StrReplace(OneSeparator(text), ",", "."), ".")
    return x > 0 ? Min(65, Round(x, 2)) : ""
}

; ------------------------------------------------------------
; Brackets
; ------------------------------------------------------------

; Lines belong together until they are 65 % body fatigue, then comes the bed. Only the last bracket can be less.
; Gives {from, to, sum} for every bracket
PLAN_Groups(rows) {
    groups := [], sum := 65
    for i, row in rows {
        if (sum > 64.99)
            groups.Push({from: i, to: i, sum: 0}), sum := 0
        g := groups[groups.Length()], sum += row.add, g.to := i, g.sum := sum
    }
    return groups
}

PLAN_GroupOf(rows, i) {
    for _, g in PLAN_Groups(rows)
        if (i >= g.from and i <= g.to)
            return g
}

; No line is more than what is left in its bracket, and a bracket has one number of sessions. fill = the last line gets the rest
PLAN_Fit(rows, fill := true) {
    sum := 0
    for _, row in rows {
        if (sum = 0)
            count := row.count
        row.add := Round(Min(row.add > 0 ? row.add : 65, 65 - sum), 2), row.count := count, sum += row.add
        if (sum > 64.99)
            sum := 0
    }
    if (fill and sum > 0)
        row := rows[rows.Length()], row.add := Round(row.add + 65 - sum, 2)
}

; Line i gets this much, the next ones in its bracket share what is left. Is it the last one in there, then the next line comes in
PLAN_Set(rows, i, much) {
    g := PLAN_GroupOf(rows, i), left := 65
    Loop, % i - g.from
        left -= rows[g.from + A_Index - 1].add
    rows[i].add := Round(Min(much, left), 2), left := Round(left - rows[i].add, 2)

    if (i = g.to) {
        if (left < 0.01 or !rows[i + 1])
            return
        next := PLAN_GroupOf(rows, i + 1)
        rows[i + 1].add := left, rows[i + 1].count := rows[i].count
        PLAN_Fill(rows, i + 2, next.to)
        return
    }

    Loop, % g.to - i
    {
        if (left < 0.01) { ; nothing left for these, so they are a session of their own
            PLAN_Fill(rows, i + A_Index, g.to)
            return
        }
        row := rows[i + A_Index], row.add := i + A_Index = g.to ? left : Min(row.add, left), left := Round(left - row.add, 2)
    }
}

; These lines are one bracket now, the last one gets what is missing
PLAN_Fill(rows, from, to) {
    sum := 0
    Loop, % to - from + 1
        sum += rows[from + A_Index - 1].add
    if (to >= from)
        rows[to].add := Round(rows[to].add + 65 - sum, 2)
}
