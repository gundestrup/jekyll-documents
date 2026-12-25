const { test, expect } = require("@playwright/test");
const path = require("path");

const lunrScript = path.resolve("node_modules/lunr/lunr.js");

test.beforeEach(async ({ page }) => {
  await page.route("https://unpkg.com/lunr@2.3.9/lunr.js", route => route.fulfill({
    path: lunrScript,
    headers: { "access-control-allow-origin": "*" }
  }));
});

test("searches the generated index and renders a baseurl-safe result", async ({ page }) => {
  await page.goto("/manual/");

  const input = page.locator("#doc-search-input");
  const results = page.locator("#doc-search-results");
  await expect(input).toBeVisible();

  await input.fill("Annual");

  await expect(results).toContainText("Annual Report");
  await expect(results.locator("a")).toHaveAttribute(
    "href",
    "/manual/documents/reports/annual-report/"
  );
  await expect(results.locator("img")).toHaveAttribute(
    "src",
    "/manual/assets/icons/color/pdf-document-svgrepo-com.svg"
  );
});

test("renders no-results feedback for an unmatched query", async ({ page }) => {
  await page.goto("/manual/");
  await page.locator("#doc-search-input").fill("does-not-exist");

  await expect(page.locator("#doc-search-results")).toContainText("No results.");
});

test("shows its texts in the page's language", async ({ page }) => {
  await page.goto("/manual/dansk.html");
  const input = page.getByRole("searchbox", { name: "Søg i dokumenter", exact: true });
  const results = page.locator("#doc-search-results");

  await input.fill("does-not-exist");
  await expect(results).toHaveText("Ingen resultater.");
  await input.fill("Annual");
  await expect(results.locator("img")).toHaveAttribute("alt", "PDF-fil");
});

test("explains a failed index in the page's language", async ({ page }) => {
  await page.route("**/manual/documents.json", route => route.fulfill({ status: 500 }));
  await page.goto("/manual/dansk.html");

  await expect(page.locator("#doc-search-results")).toHaveText("Dokumentsøgningen virker ikke lige nu.");
});

test("does not report browser console or network errors", async ({ page }) => {
  const consoleErrors = [];
  const failedRequests = [];
  page.on("console", message => {
    if (message.type() === "error") consoleErrors.push(message.text());
  });
  page.on("requestfailed", request => failedRequests.push(request.url()));

  await page.goto("/manual/");
  await expect(page.locator("#doc-search-input")).toBeVisible();
  await page.locator("#doc-search-input").fill("Annual");
  await expect(page.locator("#doc-search-results")).toContainText("Annual Report");

  expect(consoleErrors).toEqual([]);
  expect(failedRequests).toEqual([]);
});

async function searchTitle(page, title, query) {
  await page.route("**/manual/documents.json", route => route.fulfill({
    json: [
      { title, category: "general", slug: "target", url: "/documents/general/target/" },
      { title: "Unrelated", category: "general", slug: "other", url: "/documents/general/other/" }
    ]
  }));
  const indexLoaded = page.waitForResponse("**/manual/documents.json");
  await page.goto("/manual/");
  await indexLoaded;
  await page.locator("#doc-search-input").fill(query);
}

const nonAsciiWords = [
  { language: "Danish", position: "leading", word: "Økonomi" },
  { language: "Danish", position: "leading", word: "Årsmøde" },
  { language: "Danish", position: "leading", word: "Ændringer" },
  { language: "Danish", position: "trailing", word: "Skilø" },
  { language: "Danish", position: "trailing", word: "Rå" },
  { language: "Danish", position: "inner", word: "Vedtægter" },
  { language: "German", position: "leading", word: "Übersicht" },
  { language: "German", position: "trailing", word: "Menü" },
  { language: "German", position: "trailing", word: "Spaß" },
  { language: "French", position: "leading", word: "École" },
  { language: "French", position: "trailing", word: "Résumé" }
];

for (const { language, position, word } of nonAsciiWords) {
  test(`finds the ${language} word ${word} with ${position} non-ASCII letters`, async ({ page }) => {
    await searchTitle(page, `Plan (${word}), 2026`, word.toLowerCase());

    await expect(page.locator("#doc-search-results a")).toHaveText([`Plan (${word}), 2026`]);
  });
}

for (const { title, query } of [
  { title: "Final (budget), 2026", query: "budget" },
  { title: "Notes: \"Meeting!\"", query: "meeting" },
  { title: "Internal _draft_ plan", query: "_draft_" }
]) {
  test(`keeps English punctuation trimming for ${title}`, async ({ page }) => {
    await searchTitle(page, title, query);

    await expect(page.locator("#doc-search-results a")).toHaveText([title]);
  });
}
