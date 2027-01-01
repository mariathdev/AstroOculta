// A mesma base alimenta os metadados, o robots.txt e o sitemap.
export function siteUrl(value: string | undefined) {
  const url = new URL(value?.trim() || "https://astrooculta.com");
  if (
    !["http:", "https:"].includes(url.protocol) ||
    url.username ||
    url.password ||
    url.search ||
    url.hash
  ) {
    throw new Error(
      "NEXT_PUBLIC_SITE_URL deve ser uma URL HTTP(S) sem credenciais, parâmetros ou fragmentos.",
    );
  }
  return url.href.replace(/\/+$/, "");
}

export const SITE_URL = siteUrl(process.env.NEXT_PUBLIC_SITE_URL);
