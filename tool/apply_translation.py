"""Apply a Gemini translation review to one ARB file.

Usage: python tool/apply_translation.py <code>       e.g. om
Reads docs/translation-review/review-<code>.json ({"changes": {...}, ...} or a flat {key: text})
and writes lib/l10n/app_<code>.arb. It skips any line whose placeholders differ from the English,
and lists what it skipped. Run `flutter gen-l10n` and `flutter test` afterwards.
"""
import collections
import json
import re
import sys

code = sys.argv[1]
O = collections.OrderedDict
en = json.load(open('lib/l10n/app_en.arb', encoding='utf-8'), object_pairs_hook=O)
path = f'lib/l10n/app_{code}.arb'
arb = json.load(open(path, encoding='utf-8'), object_pairs_hook=O)
raw = open(f'docs/translation-review/review-{code}.json', encoding='utf-8').read().strip()
raw = re.sub(r'^```(?:json)?\s*|\s*```$', '', raw)  # tolerate fenced replies
review = json.loads(raw)
changes = review.get('changes', review)


def holders(s):
    # Top-level placeholder names, ignoring words inside plural/select branches.
    names, depth, i = [], 0, 0
    while i < len(s):
        if s[i] == '{':
            if depth == 0:
                m = re.match(r'\{(\w+)', s[i:])
                if m:
                    names.append(m.group(1))
            depth += 1
        elif s[i] == '}':
            depth -= 1
        i += 1
    return sorted(names)


applied, skipped = 0, []
for key, text in changes.items():
    if key not in en or key.startswith('@'):
        skipped.append((key, 'unknown key'))
        continue
    if not isinstance(text, str) or not text.strip():
        skipped.append((key, 'empty'))
        continue
    if holders(text) != holders(en[key]) or text.count('{') != text.count('}'):
        skipped.append((key, 'placeholders differ from English'))
        continue
    arb[key] = text.strip()
    applied += 1

with open(path, 'w', encoding='utf-8', newline='\n') as f:
    json.dump(arb, f, ensure_ascii=False, indent=2)
    f.write('\n')

print(f'{code}: applied {applied}, skipped {len(skipped)}')
for k, why in skipped:
    print(f'  skipped {k}: {why}')
