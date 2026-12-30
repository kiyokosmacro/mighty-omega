; ============================================================
; cook/cooking/recipes.ahk
; All recipes. A new one = a line here and a 40x40 picture in assets\icons\recipes.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; needs = what goes into the pan, in this order: the first one is on slot 1 and so on. best = how good the food is.
; wait = seconds until it is done, fast = with Aptitude
global Recipes := []
Recipes.Push({name: "Steak Fried Rice", file: "steak-fried-rice", best: "1st best", wait: 11, fast: 6, needs: [["Rice", 1], ["Egg", 2], ["Onion", 1], ["Carrot", 1], ["Raw Beef", 1], ["Tomato", 1], ["Seasoning", 1], ["Spice", 1]]})
Recipes.Push({name: "Curry", file: "curry", best: "2nd best", wait: 11, fast: 6, needs: [["Spice", 1], ["Potato", 1], ["Carrot", 1], ["Raw Beef", 1], ["Rice", 2], ["Onion", 1]]})
Recipes.Push({name: "Braised Potatoes", file: "braised-potatoes", best: "3rd best", wait: 11, fast: 6, needs: [["Potato", 2], ["Soy Sauce", 1], ["Onion", 1], ["Seasoning", 1]]})
Recipes.Push({name: "Sunny Side up Egg", file: "sunny-side-up-egg", wait: 6, fast: 4, needs: [["Egg", 1]]})
Recipes.Push({name: "Marinade Lobster", file: "marinade-lobster", wait: 11, fast: 6, needs: [["Seasoning", 1], ["Raw Lobster", 1], ["Spice", 1]]})
Recipes.Push({name: "Chicken", file: "chicken", wait: 6, fast: 4, needs: [["Seasoning", 1], ["Raw Chicken", 1]]})
Recipes.Push({name: "Steak", file: "steak", wait: 11, fast: 6, needs: [["Seasoning", 1], ["Raw Beef", 1]]})
Recipes.Push({name: "Onigiri", file: "onigiri", wait: 6, fast: 4, needs: [["Rice", 2], ["Seasoning", 1], ["Seaweed", 1], ["Soy Sauce", 1]]})
Recipes.Push({name: "Omelette", file: "omelette", wait: 6, fast: 4, needs: [["Egg", 2], ["Seasoning", 1]]})
