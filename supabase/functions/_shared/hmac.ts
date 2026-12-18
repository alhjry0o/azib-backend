// Server-side pseudonymisation. The pepper lives ONLY in Edge secrets; without
// it every fingerprinting call refuses honestly instead of inventing a value.
// No module-level mutable state: the key is imported per call.
const encoder = new TextEncoder();

export function pepperOf(): string | null {
  const raw = Deno.env.get('AZIB_IDENTITY_PEPPER') ?? '';
  return raw.length >= 32 ? raw : null;
}

export function hasPepper(): boolean {
  return pepperOf() !== null;
}

function toHex(buffer: ArrayBuffer): string {
  return [...new Uint8Array(buffer)].map((b) => b.toString(16).padStart(2, '0')).join('');
}

/** Returns null when no pepper is configured — never a fabricated digest. */
export async function hmacHex(domain: string, value: string): Promise<string | null> {
  const pepper = pepperOf();
  if (pepper === null) return null;
  const key = await crypto.subtle.importKey(
    'raw',
    encoder.encode(pepper),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const signed = await crypto.subtle.sign('HMAC', key, encoder.encode(`${domain}:${value}`));
  return toHex(signed);
}

/** Constant-time-ish comparison for webhook signatures. */
export function timingSafeEqual(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i += 1) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}
