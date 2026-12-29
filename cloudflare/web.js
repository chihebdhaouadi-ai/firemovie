// The only code behind bfilm.app; every other address is a plain file.
//
// /logos/<file>.png: the logos of streaming services. Their own host sends
// some of them without the header a browser needs to let a web app draw them,
// so the web app asks here. It reads from that one host and nothing else.
const LOGOS = "https://cdn.watchmode.com/provider_logos/";
const WEEK = 7 * 24 * 60 * 60;

const missing = () =>
  new Response("Not found", {
    status: 404,
    headers: { "Cache-Control": "public, max-age=300" },
  });

export default {
  async fetch(request, env) {
    const { pathname } = new URL(request.url);
    if (!pathname.startsWith("/logos/")) return env.ASSETS.fetch(request);

    const file = /^\/logos\/([\w-]{1,80}\.png)$/.exec(pathname)?.[1];
    if (!file || !["GET", "HEAD"].includes(request.method)) return missing();
    const logo = await fetch(LOGOS + file, {
      cf: { cacheEverything: true, cacheTtlByStatus: { "200-299": WEEK, "300-599": 300 } },
    }).catch(() => null);
    if (!logo?.ok || logo.headers.get("Content-Type") !== "image/png") {
      return missing();
    }
    return new Response(request.method === "HEAD" ? null : logo.body, {
      headers: {
        "Content-Type": "image/png",
        "Cache-Control": `public, max-age=${WEEK}`,
        "Access-Control-Allow-Origin": "*",
        "X-Content-Type-Options": "nosniff",
      },
    });
  },
};
