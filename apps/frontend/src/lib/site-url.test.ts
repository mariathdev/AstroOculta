import assert from "node:assert/strict";
import { test } from "node:test";

import { siteUrl } from "./site-url.ts";

test("usa o domínio oficial quando a variável não foi preenchida", () => {
  for (const value of [undefined, "", "  "]) {
    assert.equal(siteUrl(value), "https://astrooculta.com");
  }
});

test("mantém o caminho da instalação e evita a barra duplicada no sitemap", () => {
  assert.equal(
    siteUrl(" https://example.org/portal/ "),
    "https://example.org/portal",
  );
  assert.equal(siteUrl("http://localhost:3000/"), "http://localhost:3000");
});

test("recusa credenciais, parâmetros, fragmentos e protocolos não HTTP", () => {
  for (const value of [
    "https://user@example.org",
    "https://example.org/?a=1",
    "https://example.org/#id",
    "file:///tmp/",
  ]) {
    assert.throws(() => siteUrl(value));
  }
});
