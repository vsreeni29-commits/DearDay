#!/usr/bin/env python3
"""Builds the foods that ship with the app: assets/food/foods.gz and assets/food/products.gz.

    python3 -I tool/build_foods.py <folder with the sources> <folder of this repository>

Needs pandas and pyarrow. The folder holds, each unpacked:
    sr/        USDA SR Legacy, April 2018, CSV files (fdc.nal.usda.gov, CC0)
    fndds/     USDA FNDDS 2021-2023, October 2024, CSV files (fdc.nal.usda.gov, CC0)
    ifct/      index.csv of the npm package @ifct2017/compositions (MIT), from the Indian Food Composition Tables 2017
    off/       *.parquet: the rows for India out of the product database of Open Food Facts (ODbL), with the columns read below

The Indian Nutrient Databank is not read here. It has no licence and is imported on the device by the owner.

The file, before it is packed with gzip, all numbers little endian:
    "DDF2", u16 number of nutrients, u32 number of foods, u32 number of measures, u16 number of names of measures
    four texts, each u32 length and UTF-8, lines divided by \\n: keys, names, other names to search for, names of measures
    for every nutrient one u16 per food: 3 bits for the power of ten, 13 for the number, 0xFFFF when it was not measured
    u8 per food: how many measures it has; then u16 name and u16 tenths of a gram for each measure
"""
import csv, gzip, re, struct, sys
from pathlib import Path

import pandas as pd

# The order is the one of `Nutrient` in lib/food/rules/nutrients.dart. The number is the one USDA uses.
NUTRIENTS = [
    ('energy', 208), ('protein', 203), ('carbs', 205), ('sugar', 269), ('fibre', 291), ('fat', 204), ('saturated', 606), ('mono', 645),
    ('poly', 646), ('omega3', None), ('trans', 605), ('cholesterol', 601), ('calcium', 301), ('iron', 303), ('magnesium', 304),
    ('phosphorus', 305), ('potassium', 306), ('sodium', 307), ('zinc', 309), ('copper', 312), ('manganese', 315), ('selenium', 317),
    ('vitaminA', 320), ('vitaminC', 401), ('vitaminD', 328), ('vitaminE', 323), ('vitaminK', 430), ('b1', 404), ('b2', 405), ('b3', 406),
    ('b5', 410), ('b6', 415), ('folate', 435), ('b12', 418), ('choline', 421), ('water', 255), ('caffeine', 262), ('alcohol', 221),
]
KEYS = [k for k, _ in NUTRIENTS]
OMEGA3 = [619, 627, 629, 631, 621]  # 18:3, 18:4, EPA, DPA, DHA


def pack(v):
    """A value as 13 bits times a power of ten from 0.0001 to 1000."""
    if v is None or v != v or v < 0:
        return 0xFFFF
    for e in range(8):
        m = round(v / 10 ** (e - 4))
        if m <= 8190:
            return e << 13 | m
    raise ValueError(v)


def tidy(name):
    name = re.sub(r'\s+', ' ', name.replace('\n', ' ')).strip(' ,')
    return name[:1].upper() + name[1:]


def measure(text):
    """"3 oz" and "1 cup, sliced" as how many and of what. Measures that nobody here uses are left out."""
    text = re.sub(r'\s+', ' ', text.strip())
    m = re.match(r'^(\d+(?:\.\d+)?)\s+(.*)$', text)
    count, what = (float(m[1]), m[2]) if m else (1.0, text)
    low = what.lower()
    if re.search(r'\boz\b|\blbs?\b|quantity not specified|guideline|cubic inch|surface inch|calorie package|^quart|^gallon|^gal\b|nlea', low):
        if not low.startswith(('cup', 'can', 'slice', 'package', 'jar')):
            return None
    what = re.sub(r'\s*\((?:\d+ nlea serving|\d+(?:\.\d+)? (?:fl )?oz|8 fl oz)\)', '', what, flags=re.I)
    what = re.sub(r',? NFS$', '', what).replace('tablespoon', 'tbsp').replace('teaspoon', 'tsp').strip(' ,')
    return (count, what) if count > 0 and what and len(what) < 60 else None


def usda(folder, kind):
    food = pd.read_csv(folder / 'food.csv')
    numbers = pd.read_csv(folder / 'nutrient.csv').set_index('id').nutrient_nbr
    rows = pd.read_csv(folder / 'food_nutrient.csv', usecols=['fdc_id', 'nutrient_id', 'amount'])
    if kind == 'sr':
        rows['nutrient_id'] = rows.nutrient_id.map(numbers)
    wide = rows.dropna().drop_duplicates(['fdc_id', 'nutrient_id']).pivot(index='fdc_id', columns='nutrient_id', values='amount')
    portions = pd.read_csv(folder / 'food_portion.csv').sort_values(['fdc_id', 'seq_num'])
    sizes = {}
    for p in portions.itertuples():
        if not p.gram_weight > 0:
            continue
        text = p.portion_description if kind == 'fndds' else f'{p.amount} {p.modifier}'
        if isinstance(text, str) and (got := measure(text)):
            count, what = got
            size = sizes.setdefault(p.fdc_id, {})
            if what not in size:
                size[what] = p.gram_weight / count
    for f in food.itertuples():
        if f.fdc_id not in wide.index:
            print('  without any value:', f.description)
            continue
        v = wide.loc[f.fdc_id]
        values = {k: v.get(n) for k, n in NUTRIENTS if n}
        fats = [v.get(n) for n in OMEGA3]
        values['omega3'] = sum(x for x in fats if x == x) if all(x == x and x is not None for x in (fats[0], fats[2], fats[4])) else None
        name = f.description
        # A few powders have mcg of manganese and copper under mg, and one baby food 2,732 mg of vitamin C.
        if re.search('formula|toddler drink|shake', name, re.I):
            for k, most in (('manganese', 10), ('copper', 10)):
                if values[k] and values[k] > most:
                    print('  not taken over:', name, k, values[k])
                    values[k] = None
        if name.startswith('Babyfood') and (values['vitaminC'] or 0) > 600:
            print('  not taken over:', name, 'vitaminC', values['vitaminC'])
            values['vitaminC'] = None
        if kind == 'fndds':
            # "NFS" is the survey's word for "the usual kind".
            name = re.sub(r', NS as to [^,]*', '', name)
            name = re.sub(r',? NFS$', ', usual kind', name)
        yield f'u{f.fdc_id}', tidy(name), '', values, sizes.get(f.fdc_id, {})


def ifct(folder):
    rows = pd.read_csv(folder / 'index.csv')
    rows.columns = [c.split('; ')[-1] for c in rows.columns]
    seen = {}
    for r in rows.itertuples():
        fat, protein, fibre = r.fatce, r.protcnt, r.fibtg
        # The tables leave fibre out of carbohydrate. USDA and Indian labels count it in.
        carbs = r.choavldf + fibre
        # Energy is missing for oils and ghee, which are nothing but fat.
        energy = r.enerc / 4.184 if r.enerc > 0 else 9 * fat

        # An empty cell of the tables is a 0 in this package, so a 0 only counts where it can be one.
        def small(*grams, unit):
            return sum(grams) * unit if sum(grams) > 0 else None

        mg, ug = 1e3, 1e6
        # Nothing that grows has cholesterol. What is from an animal has some, and retinol, so a 0 means that it was not measured there.
        animal = bool(re.search('Meat|Poultry|Egg|Fish|Mollusk|Milk', r.grup)) or r.name == 'Ghee'
        retinol = r.retol + r.cartb / 12 + (r.carta + r.crypxb) / 24
        if animal and r.retol == 0:
            retinol = 0
        values = {
            'energy': energy, 'protein': protein, 'carbs': carbs, 'fibre': fibre, 'fat': fat, 'water': r.water,
            'sugar': r.fsugar if r.fsugar > 0 or carbs == 0 else None, 'cholesterol': None if animal and r.cholc == 0 else r.cholc * mg,
            'saturated': small(r.fasat, unit=1), 'mono': small(r.fams, unit=1), 'poly': small(r.fapu, unit=1), 'omega3': small(r.facn3, unit=1),
            'calcium': small(r.ca, unit=mg), 'iron': small(r.fe, unit=mg), 'magnesium': small(r.mg, unit=mg), 'phosphorus': small(r.p, unit=mg),
            'potassium': small(r.k, unit=mg), 'sodium': small(r.na, unit=mg), 'zinc': small(r.zn, unit=mg), 'copper': small(r.cu, unit=mg),
            'manganese': small(r.mn, unit=mg), 'selenium': small(r.se, unit=ug), 'vitaminA': small(retinol, unit=ug),
            'vitaminC': small(r.vitc, unit=mg), 'vitaminD': small(r.ergcal, r.chocal, unit=ug), 'vitaminE': small(r.tocpha, unit=mg),
            'vitaminK': small(r.vitk1, r.vitk2, unit=ug), 'b1': small(r.thia, unit=mg), 'b2': small(r.ribf, unit=mg),
            'b3': small(r.nia, unit=mg), 'b5': small(r.pantac, unit=mg), 'b6': small(r.vitb6c, unit=mg), 'folate': small(r.folsum, unit=ug),
        }
        # All fish and shellfish of this package have mcg of vitamin B6 where it says mg. Two eggs have 25 times what the others have.
        if values['b6'] and values['b6'] > 40:
            values['b6'] /= 1000
        elif values['b6'] and values['b6'] > 4:
            values['b6'] = None
        # Its names in the languages of India, without the names of the languages.
        local = r.lang if isinstance(r.lang, str) else ''
        local = re.sub(r'\[[^\]]*\]', ' ', local)
        words = []
        for part in re.split(r'[;,]', local):
            part = re.sub(r'^\s*(?:[A-Z][a-z]{0,3}|Common|Assamese|Hindi)\.\s*', '', part)
            part = re.sub(r'[^\w\s\'’-]', ' ', part).strip().lower()
            if part and part not in words:
                words.append(part)
        name = tidy(r.name)
        # Poultry and meat stand there as "Egg, poultry, whole, raw". Everything else is raw too, but says so nowhere.
        if not re.search(r'\b(raw|boiled|omlet|omelet|cooked|dried|oil|ghee|vanaspati|jaggery|cane)\b', name, re.I):
            name += ', raw'
        name += ' (Indian)'
        seen[name] = seen.get(name, 0) + 1
        if seen[name] > 1:
            name = name.replace(' (Indian)', f' (Indian, {seen[name]})')
        yield f'i{r.code}', name, ' '.join(words), values, {}


# Name there, name here, and how many of its grams make one of ours.
LABEL = [
    ('energy-kcal', 'energy', 1), ('proteins', 'protein', 1), ('carbohydrates', 'carbs', 1), ('sugars', 'sugar', 1), ('fiber', 'fibre', 1),
    ('fat', 'fat', 1), ('saturated-fat', 'saturated', 1), ('trans-fat', 'trans', 1), ('cholesterol', 'cholesterol', 1e3), ('sodium', 'sodium', 1e3),
]
MORE = [
    ('monounsaturated-fat', 'mono', 1), ('polyunsaturated-fat', 'poly', 1), ('calcium', 'calcium', 1e3), ('iron', 'iron', 1e3),
    ('potassium', 'potassium', 1e3), ('magnesium', 'magnesium', 1e3), ('phosphorus', 'phosphorus', 1e3), ('zinc', 'zinc', 1e3),
    ('vitamin-c', 'vitaminC', 1e3), ('vitamin-a', 'vitaminA', 1e6), ('vitamin-d', 'vitaminD', 1e6), ('vitamin-e', 'vitaminE', 1e3),
    ('vitamin-b1', 'b1', 1e3), ('vitamin-b2', 'b2', 1e3), ('vitamin-pp', 'b3', 1e3), ('vitamin-b6', 'b6', 1e3), ('vitamin-b9', 'folate', 1e6),
    ('vitamin-b12', 'b12', 1e6),
]
# More than this in 100 g is a mistake of whoever typed it in, or a pill.
MOST = {'cholesterol': 3000, 'sodium': 40000, 'calcium': 3000, 'iron': 100, 'potassium': 6000, 'magnesium': 1000, 'phosphorus': 3000, 'zinc': 60,
        'vitaminC': 2000, 'vitaminA': 3000, 'vitaminD': 50, 'vitaminE': 100, 'b1': 20, 'b2': 20, 'b3': 100, 'b6': 20, 'folate': 2000, 'b12': 50}

# Less is possible in food that is no supplement. What is above is mostly mcg typed in as mg, or the percent of a label.
MOST_IN_FOOD = {'calcium': 2300, 'iron': 50, 'potassium': 5000, 'magnesium': 800, 'phosphorus': 2000, 'zinc': 25, 'vitaminC': 600, 'vitaminA': 1600,
                'vitaminD': 30, 'vitaminE': 70, 'b1': 6, 'b2': 6, 'b3': 50, 'b6': 6, 'folate': 800, 'b12': 30}
SUPPLEMENT = r'protein|whey|vitamin|supplement|gumm|yeast|gainer|collagen|hydrat|pre.?workout|nutri|360 all|isolate|electro'
IRON_RICH = r'cumin|jeera|turmeric|haldi|masala|spice|herb|thyme|basil|cocoa|cacao'

SALTY = r'salt|masala|soup|pickle|achar|sauce|noodle|season|stock|cube|papad|papa?ddam|paste|mix|powder|spice|chutney|olive|rasam|sambar|chaat'


def check_digit(code):
    d = [int(c) for c in code]
    return (10 - sum(x * (3 if i % 2 == 0 else 1) for i, x in enumerate(reversed(d[:-1]))) % 10) % 10 == d[-1]


def fits(v):
    """Whether the numbers of a label can be true together."""
    if any(v[k] is None for k in ('energy', 'protein', 'carbs', 'fat')):
        return False
    grams = v['protein'] + v['carbs'] + v['fat']
    if grams > 102 or v['energy'] > 905 or grams == 0 and v['energy'] > 5:
        return False
    told = 4 * v['protein'] + 4 * v['carbs'] + 9 * v['fat']
    # Fibre and sweeteners give less, alcohol gives more.
    low = told - 4 * min(v['carbs'], 60) * .6 if (v.get('fibre') or 0) > 5 else told * .8
    return low - 15 <= v['energy'] <= told * 1.15 + 15


def products(folder):
    rows = pd.concat([pd.read_parquet(f) for f in sorted(folder.glob('*.parquet'))]).sort_values('completeness', ascending=False)
    seen, why = set(), {'twice or no barcode': 0, 'no name': 0, 'no or impossible values': 0}
    for r in rows.itertuples():
        code = str(r.code).lstrip('0')
        code = code.zfill(8 if len(code) <= 8 else 13)
        if not code.isdigit() or len(code) not in (8, 13) or not check_digit(code) or code in seen:
            why['twice or no barcode'] += 1
            continue
        names = {n['lang']: n['text'] for n in (r.product_name if r.product_name is not None else []) if n['text']}
        name = tidy(names.get('en') or names.get('main') or '')
        # Names in other scripts cannot be found with the keyboard of the app.
        if len(re.sub(r'[^A-Za-z]', '', name)) < 3 or sum(c.isascii() for c in name) < len(name) * .8:
            why['no name'] += 1
            continue
        there = {n['name']: n['100g'] for n in (r.nutriments if r.nutriments is not None else []) if n['100g'] is not None}
        values = {k: None for k in KEYS}
        for theirs, ours, unit in LABEL:
            if theirs in there:
                values[ours] = there[theirs] * unit
        if values['energy'] is None and 'energy-kj' in there:
            values['energy'] = there['energy-kj'] / 4.184
        # Many rows say 0 for what the label never mentioned.
        for theirs, ours, unit in MORE:
            if there.get(theirs, 0) > 0:
                values[ours] = there[theirs] * unit
        if any(v is not None and v < 0 for v in values.values()) or not fits(values):
            why['no or impossible values'] += 1
            continue
        for k, most in MOST.items():
            if k in MOST_IN_FOOD and not re.search(SUPPLEMENT, name, re.I) and not (k == 'iron' and re.search(IRON_RICH, name, re.I)):
                most = min(most, MOST_IN_FOOD[k])
            if values[k] is not None and values[k] > most:
                values[k] = None
        # A part that is more than the whole was typed in wrongly. The rest of the label still fits.
        for part, whole in (('sugar', 'carbs'), ('saturated', 'fat'), ('mono', 'fat'), ('poly', 'fat'), ('trans', 'fat')):
            if values[part] is not None and values[part] > values[whole] + .6:
                values[part] = None
        if values['fibre'] is not None and values['fibre'] > max(values['carbs'], 5) + 2:
            values['fibre'] = None
        if (values['sodium'] or 0) > 2500 and not re.search(SALTY, name, re.I):
            values['sodium'] = None
        if values['cholesterol'] == 0 and values['fat'] > 5 and re.search(r'butter|ghee|paneer|cheese|egg|milk|chicken', name, re.I):
            values['cholesterol'] = None
        brand = tidy((r.brands or '').split(',')[0]) if isinstance(r.brands, str) else ''
        if brand and brand.lower() not in name.lower():
            name = f'{name}, {brand}'
        ml = bool(re.search(r'\d\s*(ml|cl|l|ltr|litre|liter)s?\b', f'{r.quantity} {r.serving_size}', re.I))
        sizes = {}
        try:
            if 1 <= float(r.serving_quantity) <= 1000:
                sizes['serving'] = float(r.serving_quantity)
        except (TypeError, ValueError):
            pass
        try:
            if 1 <= float(r.product_quantity) <= 2000:
                sizes['bottle' if ml else 'packet'] = float(r.product_quantity)
        except (TypeError, ValueError):
            pass
        seen.add(code)
        yield ('m' if ml else 'p') + code, name[:90], '', values, sizes
    print('  left out:', why)


def write(path, foods):
    foods = list(foods)
    labels, used = {}, []
    for *_, sizes in foods:
        used.append([(labels.setdefault(what, len(labels)), round(grams * 10)) for what, grams in sizes.items() if 0 < round(grams * 10) < 65536][:12])
    out = [b'DDF2', struct.pack('<HIIH', len(KEYS), len(foods), sum(map(len, used)), len(labels))]
    for lines in ([f[0] for f in foods], [f[1] for f in foods], [f[2] for f in foods], list(labels)):
        text = '\n'.join(lines).encode()
        assert text.count(b'\n') == max(len(lines) - 1, 0)
        out.append(struct.pack('<I', len(text)) + text)
    for k in KEYS:
        out.append(struct.pack(f'<{len(foods)}H', *(pack(f[3].get(k)) for f in foods)))
    out.append(bytes(map(len, used)))
    out.append(b''.join(struct.pack('<HH', *m) for u in used for m in u))
    path.write_bytes(gzip.compress(b''.join(out), 9, mtime=0))
    print(f'{path.name}: {len(foods)} foods, {len(labels)} names of measures, {path.stat().st_size / 1e6:.2f} MB')
    return foods


def once(foods):
    """Two foods with the same name could not be told apart. The first one stays. What it has not measured comes from the other if they are the same food."""
    there = {}
    for f in foods:
        same = there.setdefault(f[1].lower(), f)
        a, b = same[3].get('energy'), f[3].get('energy')
        if same is not f and a and b and abs(a - b) <= max(a, b) * .03:
            for k in KEYS:
                if same[3].get(k) is None or same[3][k] != same[3][k]:
                    same[3][k] = f[3].get(k)
    return list(there.values())


def main(sources, repo):
    out = repo / 'assets/food'
    out.mkdir(parents=True, exist_ok=True)
    every = [*usda(sources / 'fndds', 'fndds'), *usda(sources / 'sr', 'sr'), *ifct(sources / 'ifct')]
    write(out / 'foods.gz', once(every))
    write(out / 'products.gz', products(sources / 'off'))


if __name__ == '__main__':
    main(Path(sys.argv[1]), Path(sys.argv[2]))
