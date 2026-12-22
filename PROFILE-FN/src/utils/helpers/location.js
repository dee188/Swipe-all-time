import { encodeBase32 } from "geohashing";

export class LocationHelper {

  static toGeohash(lat, lng, length = 9) {
    if (!Number.isFinite(lat) || !Number.isFinite(lng)) {
      throw new Error("Invalid coordinates");
    }
    // clamp to valid ranges
    const clampedLat = Math.max(-90, Math.min(90, lat));
    const clampedLength = Math.max(1, Math.min(9, length));

    let clampedLng = lng;
    // normalize to [-180, 180]
    while (clampedLng > 180) clampedLng -= 360;
    while (clampedLng < -180) clampedLng += 360;
  
    return encodeBase32(clampedLat, clampedLng, clampedLength); // length 10 ≈ 1.2 m
  }

  // R = 6371; // Earth radius (km)
  // toRad = (d) => (d * Math.PI) / 180;

  static R = 6371; // km

  static toRad(d) {
    return (d * Math.PI) / 180;
  }
  static toDeg(r) {
    return (r * 180) / Math.PI;
  }
  
  haversineKm(aLat, aLng, bLat, bLng) {
    const dLat = this.toRad(bLat - aLat);
    const dLng = this.toRad(bLng - aLng);
    const lat1 = this.toRad(aLat), lat2 = this.toRad(bLat);
    const h = Math.sin(dLat / 2) ** 2 + Math.cos(lat1) * Math.cos(lat2) * Math.sin(dLng / 2) ** 2;
    return 2 * this.R * Math.asin(Math.sqrt(h));
  }
  
  clampRadius(r) {
    return Math.min(500, Math.max(10, r));
  }
  
  // --- Your requested logic ---
  // 1) radius-based starting precision
  basePrecision(radiusKm) {
    return radiusKm <= 12 ? 5 : radiusKm <= 80 ? 4 : 3;
  }
  
  // 2) adapt if the OR would be huge
  choosePrecision(radiusKm, estimatedPrefixCount) {
    let p = basePrecision(radiusKm);
    if (estimatedPrefixCount > 64 && p > 2) p -= 1; // coarsen to keep OR small
    return p;
  }
  // ----------------------------
  
  // Bounding box for a radius around (lat, lng)
  static bbox(lat, lng, radiusKm) {
    const dLat = (radiusKm / this.R) * (180 / Math.PI);
    const dLng = (radiusKm / (this.R * Math.cos(this.toRad(lat)))) * (180 / Math.PI);
  
    const clamp = (x, min, max) => Math.min(max, Math.max(min, x));
    const normLng = (x) => ((x + 540) % 360) - 180;
  
    const minLat = clamp(lat - dLat, -90, 90);
    const maxLat = clamp(lat + dLat, -90, 90);
    let minLng = normLng(lng - dLng);
    let maxLng = normLng(lng + dLng);
  
    const crossesAntiMeridian = minLng > maxLng;
    return { minLat, maxLat, minLng, maxLng, crossesAntiMeridian };
  }
}