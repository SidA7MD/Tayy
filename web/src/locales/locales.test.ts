import ar from './ar.json';
import fr from './fr.json';

type Tree = { [key: string]: string | Tree };

// Arabic needs six plural forms and French two or three, so the plural ending of a key is not compared.
const plural = /_(zero|one|two|few|many|other)$/;
const keys = (tree: Tree, path = ''): string[] =>
  Object.entries(tree).flatMap(([key, value]) =>
    typeof value === 'string' ? [`${path}${key}`.replace(plural, '')] : keys(value, `${path}${key}.`),
  );

test('French and Arabic have the same texts', () => {
  expect([...new Set(keys(ar))].sort()).toEqual([...new Set(keys(fr))].sort());
});
