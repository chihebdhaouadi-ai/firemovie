/// Picks a poster URL sharp enough for where it is drawn.
///
/// Stored posters are IMDb (Amazon) images about 380 px wide, e.g.
/// `…@._V1_QL75_UX380_CR0,0,380,562_.jpg`. Everything after `._V1_` is a
/// resize instruction, so the same image can be asked for at any width.
/// Small slots keep the stored URL; larger ones get the next size step
/// (steps keep the image cache shared between screens). Other hosts are
/// returned unchanged.
String posterUrlForWidth(String url, double pixelWidth) {
  if (pixelWidth <= storedPosterWidth) return url;
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.host.endsWith('media-amazon.com')) return url;
  final marker = url.lastIndexOf('._V1_');
  if (marker < 0 || !url.endsWith('.jpg')) return url;
  final step = posterWidthSteps.firstWhere(
    (w) => w >= pixelWidth,
    orElse: () => posterWidthSteps.last,
  );
  return '${url.substring(0, marker)}._V1_QL85_UX${step}_.jpg';
}

/// Width of the posters the backend stores.
const storedPosterWidth = 380;

/// Widths a poster is fetched at when the stored one is too small.
const posterWidthSteps = [700, 1000, 1400];

/// Poster width / height (2:3 one-sheets).
const posterAspect = 2 / 3;

/// Pixels of image width needed to fill a [width] x [height] box with a
/// 2:3 poster cropped to cover it: a tall narrow box needs the poster's
/// height, so its width follows from that.
double posterCoverPixelWidth(
  double width,
  double height,
  double devicePixelRatio,
) {
  final logical = width > height * posterAspect ? width : height * posterAspect;
  return logical * devicePixelRatio;
}
