export default {
  async fetch(request, env) {
    if (new URL(request.url).pathname === "/healthz") {
      return new Response("ok", { headers: { "cache-control": "no-store" } });
    }
    return env.ASSETS.fetch(request);
  },
};
