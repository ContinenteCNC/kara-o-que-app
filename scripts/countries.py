# Gera app/lib/countries.dart: python scripts/countries.py <pasta res/si do country_flags> app/lib/countries.dart (pip install babel).
import os, sys
from babel import Locale
flags = {f[:-3].upper() for f in os.listdir(sys.argv[1]) if len(f) == 5}
langs = ['pt', 'en', 'de', 'es', 'fr', 'it', 'nl', 'pl', 'ru', 'uk']
skip = {'EU', 'UN', 'EZ', 'QO', 'ZZ', 'XA', 'XB', 'AC', 'CP', 'DG', 'IC', 'TA', 'EA'}
base = Locale('en').territories
codes = sorted(c for c in base if len(c) == 2 and c.isalpha() and c in flags and c not in skip)
def q(s): return "'" + s.replace("\\", "\\\\").replace("'", "\\'") + "'"
out = ['// Gerado por scripts/countries.py a partir do CLDR (Unicode, licença em THIRD_PARTY.md). Não editar.', '',
       '/// Códigos ISO 3166-1 com bandeira.',
       'const countryCodes = [', *[f'  {q(c)},' for c in codes], '];', '',
       '/// Nome de cada país por idioma (os 10 do programa).',
       'const countryNames = <String, Map<String, String>>{']
for l in langs:
    t = Locale(l).territories
    out.append(f'  {q(l)}: {{')
    out += [f'    {q(c)}: {q(t.get(c, base[c]))},' for c in codes]
    out.append('  },')
out.append('};')
open(sys.argv[2], 'w').write('\n'.join(out) + '\n')
print(len(codes))
