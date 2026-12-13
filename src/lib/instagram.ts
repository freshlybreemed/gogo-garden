/** Instagram handle helpers, safe on client and server. */
export const INSTAGRAM_RE = /^[a-z0-9._]{1,30}$/;

/** "@Name", "instagram.com/name", or a full IG link -> "name". '' when empty; null when it isn't a valid handle. */
export function cleanInstagram(raw: unknown): string | null {
  const v = String(raw ?? '')
    .trim()
    .replace(/^(https?:\/\/)?(www\.)?(instagram\.com|instagr\.am)\//i, '')
    .replace(/^@/, '')
    .replace(/[/?#].*$/, '')
    .toLowerCase();
  if (!v) return '';
  return INSTAGRAM_RE.test(v) ? v : null;
}

export const instagramHref = (ig: string) => `https://instagram.com/${encodeURIComponent(ig)}`;
