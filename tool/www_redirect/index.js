export default {
  fetch(request) {
    const url = new URL(request.url);
    // The page and everything after the ? stay the same.
    return Response.redirect(`https://bfilm.app${url.pathname}${url.search}`, 301);
  },
};
