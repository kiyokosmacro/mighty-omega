; ============================================================
; cook/cooking/names.ahk
; Knows the ingredients by the picture of their name, like Kiyoko's Macro knows the drinks.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Which ingredient is this? "" = none of them. want = only look for this one, wrong = it was not, never again.
; learn = it is this one for sure, remember how it looks here (on a slot names are a bit bigger).
; The pictures of the ingredients are in macro/inventory/read/raw.ahk.
CookName(sig, want := "", wrong := false, learn := "") {
    static sigs := "", cache := {}

    if (!IsObject(sig))
        return ""

    if (!IsObject(sigs)) {
        pics := INV_RawPics()

        ; items that look like an ingredient
        pics.Push(["other", 31, 12, "2222222222222222222222222222222211112222222222222222222131222229BB611312222222222222221B61222E644800B60121111221111221B61211D01110868B106BB7014BB9311B61196DA50110B6007C32B807517D01B61B9017CFA10B611B7445C00144E30B7C8021101C80B610C8888809C88D40BC9E224010A70A7008900110E301D40B508C1EDBCC115EB50BDBD509D9BD40B610B903420120140101411203403103122142222222222222222222222222222222"]) ; Steak, looks a bit like Spice
        pics.Push(["other", 25, 12, "2222222222222222222222222100000122222222222222221216CCCB412222222222222221B8A1003611000020101111000AC11221218BBC500C7B329BB9B802222211001C00D61096004F802222206AA9E00D010D0120CC1122121C000D00D020D0120C8A100361C002E00D02097004E16CCCB408A98C00D02129CB9A10000011110010020221100012222222222222222222222222"]) ; Card, was taken for an Egg
        pics.Push(["other", 38, 13, "2222222222222222222222222222222222222211122020222222222222222222212122222222A51204C322222222222222222222712222222295103C3010000120101000000102B0011000019503C4014BDDA111C7D46CDD704CEC9129CD92951C402243009610F7106101C302B000A6007995BD202110004900E01110008512B021C0000C9E65C1114ABBCA00D0206BBAD612B023EABBAC98008A10B3004901D021D1008512B021C0000195111A70B3009901D021D101C611D010A80035A51212C54BBA8911D0207BBAA6109DC119DDC41112201001000110202110000111000010000122222222222222222222222222222222222222"]) ; Karate, was taken for a Potato
        pics.Push(["other", 53, 12, "2222222222222222222222222222222222222222222222222223300000012222222222222222222222222222121222222222222233BCCCC7122222222222222222222222222222B1222222222222233A2001B501001121100001211001111001122B0211111001111001B3120591ABBB312B9BC91129BBB32ABBB312B015B129BBA207BBCB31205801005902F300A5096004301005902B06A2095004A0D001A2002C408A9AB02C020670D0122118A9AB02B7E100D9999B0B952BCBBA5049002B02B021670D0122149002B02E87910C000010137BA20001158006B02B02167097004358006B02C00A6096003313002B3222211AA97B12B12168029CCB21AA97B12B012C329CCB32BBBB2122222110001112121111110011110001112120201100011100122222222222222222222222222222222222222222222222222233"]) ; Pancakes
        pics.Push(["other", 31, 12, "222222222222222222222222222222200001112122222222222222202022227CBCA21712222222222222220D02222C100300B11111001111000020D02121A011228EBA129BBA218BBC500D003B4AB62100B11095004A01001C00D04C31126AB20B220D9999B06AA9E00C4E4022110770B220C000011C000D00DB5C114000860A2009600331C002E00D10691ABBB9105CB329CCB308A98C00D0119710001120001110001111001002021112222222222222222222222222222222"]) ; Steak
        sigs := INV_MakeSigs(pics)

        ; right ones have 0.72 or more, others up to 0.69 in the real bag. The raw ones have no real picture on a slot yet
        for _, d in sigs
            d.low := InStr(d.name, "Raw ") = 1 ? 0.62 : 0.7
    }

    if (learn != "") {
        sigs.Push({name: learn, w: sig.w, h: sig.h, px: sig.px, low: 0.7}), cache := {}
        return learn
    }

    ; the same item always gives the same picture, so remember the answer
    key := INV_Key(sig)
    if (wrong)
        cache[key] := ""
    if (cache.HasKey(key))
        return cache[key]
    if (cache.HasKey(key "|" want))
        return ""

    if (want = "" and (name := INV_Exact(sig, sigs)) != "") ; everything in the bag, so be quick
        return cache[key] := name = "other" ? "" : name

    best := 0, name := "", maybe := want = ""

    ; only one is looked for: most items are out after this and do not need the rest, that is much faster
    if (!maybe)
        for _, d in sigs
            if (d.name = want and INV_Likeness(d, sig) > d.low)
                maybe := true
    if (!maybe)
        return cache[key "|" want] := ""

    for _, d in sigs {
        r := INV_Likeness(d, sig)
        if (r > d.low and r > best)
            best := r, name := d.name
    }

    return cache[key] := name = "other" ? "" : name
}

CookIs(box, name) {
    return box.item and CookName(box.sig, name) = name
}
