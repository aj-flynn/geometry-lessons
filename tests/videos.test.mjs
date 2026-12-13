import test from 'node:test';
import assert from 'node:assert/strict';
import { conceptVideo, conceptVideoMaxBytes, inspectConceptVideo } from '../scripts/check.mjs';

test('concept videos are kebab-case mp4 files in videos/', () => {
  assert.ok(conceptVideo.test('videos/hinge-theorem.mp4'));
  assert.ok(!conceptVideo.test('videos/Hinge.mp4'));
  assert.ok(!conceptVideo.test('lessons/hinge-theorem.mp4'));
  assert.ok(!conceptVideo.test('videos/sub/hinge.mp4'));
  assert.ok(!conceptVideo.test('videos/hinge.webm'));
});

test('a concept video must be an MP4 container under the size cap', () => {
  const mp4 = Buffer.concat([Buffer.from([0, 0, 0, 24]), Buffer.from('ftypisom'), Buffer.alloc(16)]);
  assert.deepEqual(inspectConceptVideo(mp4, 'videos/a.mp4'), []);
  assert.ok(inspectConceptVideo(Buffer.from('<html>not a video</html>'), 'videos/a.mp4').length > 0);
  const big = { length: conceptVideoMaxBytes + 1, subarray: mp4.subarray.bind(mp4), toString: mp4.toString.bind(mp4) };
  assert.ok(inspectConceptVideo(big, 'videos/a.mp4').length > 0);
});
