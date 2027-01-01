import { outlineOf } from './outline';

const square = [
  [
    [-15.98, 18.1],
    [-15.93, 18.1],
    [-15.93, 18.15],
    [-15.98, 18.1],
  ],
];
const polygon = { type: 'Polygon', coordinates: square };

test('takes a file, a feature or a shape from geojson.io', () => {
  const one = { type: 'MultiPolygon', coordinates: [square] };
  expect(outlineOf(JSON.stringify(polygon))).toEqual(one);
  expect(outlineOf(JSON.stringify(one))).toEqual(one);
  expect(outlineOf(JSON.stringify({ type: 'Feature', properties: {}, geometry: polygon }))).toEqual(one);
  const feature = { type: 'Feature', geometry: polygon };
  expect(
    outlineOf(JSON.stringify({ type: 'FeatureCollection', features: [feature, feature] }))?.coordinates,
  ).toHaveLength(2);
});

test('refuses what is not an outline', () => {
  const point = { type: 'Point', coordinates: [-15.9, 18.1] };
  for (const text of [
    '',
    'Teyarett',
    'null',
    JSON.stringify(point),
    JSON.stringify({ type: 'FeatureCollection', features: [] }),
    JSON.stringify({ type: 'Polygon', coordinates: [[[1, 2]]] }),
  ]) {
    expect(outlineOf(text)).toBeUndefined();
  }
});
