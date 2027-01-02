#!/usr/bin/env python3
"""Builds assets/emoji.json from emojibase-data 18.0.0 (MIT).

Usage: python3 tool/build_emoji.py path/to/emojibase-data/en/data.json
Leaves out newer emoji that older Android phones cannot draw, and flags, which Windows cannot draw.
"""
import json, sys

GROUPS = {0: 'Smileys', 1: 'People', 3: 'Nature', 4: 'Food', 5: 'Places', 6: 'Activities', 7: 'Things', 8: 'Symbols'}
data = sorted((e for e in json.load(open(sys.argv[1])) if e.get('group') in GROUPS and e['version'] <= 13), key=lambda e: e['order'])
out = {name: [[e['emoji'], ' '.join(dict.fromkeys([e['label'].lower(), *(t.lower() for t in e.get('tags', []))]))]
              for e in data if e['group'] == g] for g, name in GROUPS.items()}
json.dump(out, open('assets/emoji.json', 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
print({k: len(v) for k, v in out.items()})
