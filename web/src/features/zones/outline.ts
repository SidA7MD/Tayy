type Ring = [number, number][];
export type MultiPolygon = { type: 'MultiPolygon'; coordinates: Ring[][] };

const isRing = (ring: unknown): ring is Ring =>
  Array.isArray(ring) &&
  ring.length >= 4 &&
  ring.every((point) => Array.isArray(point) && typeof point[0] === 'number' && typeof point[1] === 'number');
const isPolygon = (rings: unknown): rings is Ring[] =>
  Array.isArray(rings) && rings.length > 0 && rings.every(isRing);

/**
 * The outline in what someone pastes from geojson.io: the whole file, one shape of it, or the shape alone. Several
 * shapes become one district. Undefined when it holds no polygon, or something else beside them.
 */
export function outlineOf(text: string): MultiPolygon | undefined {
  let root: unknown;
  try {
    root = JSON.parse(text);
  } catch {
    return undefined;
  }
  const polygons: Ring[][] = [];
  const collect = (shape: unknown): boolean => {
    if (typeof shape !== 'object' || shape === null) return false;
    const { type, features, geometry, coordinates } = shape as Record<string, unknown>;
    if (type === 'FeatureCollection') return Array.isArray(features) && features.every(collect);
    if (type === 'Feature') return collect(geometry);
    const found = type === 'Polygon' ? [coordinates] : type === 'MultiPolygon' ? coordinates : undefined;
    if (!Array.isArray(found) || !found.every(isPolygon)) return false;
    polygons.push(...found);
    return true;
  };
  return collect(root) && polygons.length > 0 ? { type: 'MultiPolygon', coordinates: polygons } : undefined;
}
