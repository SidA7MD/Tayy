/**
 * The position in what someone pastes: "18.1265, -15.9558", or a Google Maps link as WhatsApp shares it. A short link
 * (maps.app.goo.gl) holds no position: it has to be opened first.
 */
export function positionOf(text: string): { lat: number; lng: number } | undefined {
  const plain = decodeURIComponent(text.replace(/%(?![0-9a-f]{2})/gi, '%25'));
  // The exact place of a Maps link comes after !3d and !4d; "@" is only where the map was looking.
  const found =
    plain.match(/!3d(-?\d+(?:\.\d+)?)!4d(-?\d+(?:\.\d+)?)/) ??
    plain.match(/(-?\d{1,2}\.\d{3,})\s*,\s*\+?(-?\d{1,3}\.\d{3,})/);
  if (!found) return undefined;
  const lat = Number(found[1]);
  const lng = Number(found[2]);
  return Math.abs(lat) <= 90 && Math.abs(lng) <= 180 ? { lat, lng } : undefined;
}
