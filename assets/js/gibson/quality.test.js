import { describe, expect, it } from "vitest";
import { createQualityControl } from "./quality.js";

const parked = { parked: true };
const flying = { parked: false };
const sampleTimes = (control, n, fps, state) =>
  Array.from({ length: n }, () => control.sample(fps, state));

describe("in flight", () => {
  it("steps down on the first slow window, stopping at 1x", () => {
    const control = createQualityControl(1.5);
    expect(control.sample(40, flying)).toEqual({ ratio: 1 });
    expect(control.sample(40, flying)).toBeNull();
  });

  it("holds resolution at a healthy frame rate", () => {
    const control = createQualityControl(1.5);
    expect(sampleTimes(control, 10, 60, flying)).toEqual(Array(10).fill(null));
  });
});

describe("on arrival", () => {
  it("restores full resolution after a healthy flight", () => {
    expect(createQualityControl(1.5).arrive(2)).toEqual({ ratio: 2 });
  });

  it("keeps the reduced resolution after a struggling flight", () => {
    const control = createQualityControl(1.5);
    control.sample(40, flying);
    expect(control.arrive(2)).toBeNull();
  });
});

describe("parked", () => {
  it("never mistakes the render throttle for a slow GPU", () => {
    const control = createQualityControl(2);
    // 25fps is what the 32ms throttle yields on 50Hz and 75Hz displays
    expect(sampleTimes(control, 10, 30, parked)).toEqual(Array(10).fill(null));
    expect(sampleTimes(control, 10, 25, parked)).toEqual(Array(10).fill(null));
  });

  it("steps down after three consecutive slow windows, stopping at 1x", () => {
    const control = createQualityControl(2);
    expect(sampleTimes(control, 3, 18, parked)).toEqual([null, null, { ratio: 1.5 }]);
    expect(sampleTimes(control, 3, 18, parked)).toEqual([null, null, { ratio: 1 }]);
    expect(sampleTimes(control, 6, 18, parked)).toEqual(Array(6).fill(null));
  });

  it("forgives a brief hitch", () => {
    const control = createQualityControl(2);
    sampleTimes(control, 2, 18, parked);
    control.sample(30, parked);
    expect(sampleTimes(control, 2, 18, parked)).toEqual([null, null]);
  });
});

it("bails after three consecutive slideshow windows, parked or flying", () => {
  for (const state of [parked, flying]) {
    const control = createQualityControl(1.5);
    expect(sampleTimes(control, 3, 5, state)).toEqual([null, null, { bail: true }]);
  }
});
