// Decides when the scene's render resolution should change, from frame-rate
// samples (one per 500ms window). Pure: gibson.js applies the decisions.
const FLIGHT_MIN_FPS = 45;
// Parked rendering is throttled to 32ms, which display refresh rounds down to
// as little as 25fps (50Hz and 75Hz); anything below that is a real struggle.
const PARKED_MIN_FPS = 24;
const SLIDESHOW_FPS = 12;
const PATIENCE = 3; // consecutive windows, so one hitch never costs resolution

export function createQualityControl(initialRatio) {
  let ratio = initialRatio;
  let stepped = false;
  let slideshowWindows = 0;
  let slowParkedWindows = 0;

  function stepDown() {
    slowParkedWindows = 0;
    if (ratio <= 1) return null;
    ratio = Math.max(1, ratio - 0.5);
    stepped = true;
    return { ratio };
  }

  return {
    sample(fps, { parked }) {
      if (fps < SLIDESHOW_FPS) {
        slideshowWindows++;
        return slideshowWindows >= PATIENCE ? { bail: true } : null;
      }
      slideshowWindows = 0;
      if (!parked) return fps < FLIGHT_MIN_FPS ? stepDown() : null;
      slowParkedWindows = fps < PARKED_MIN_FPS ? slowParkedWindows + 1 : 0;
      return slowParkedWindows >= PATIENCE ? stepDown() : null;
    },
    arrive(fullRatio) {
      if (stepped) return null;
      ratio = fullRatio;
      return { ratio };
    },
  };
}
