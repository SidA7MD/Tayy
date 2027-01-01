import { positionOf } from './position';

test.each([
  ['18.1265, -15.9558'],
  ['https://maps.google.com/?q=18.1265,-15.9558'],
  ['https://www.google.com/maps/search/18.1265,+-15.9558?entry=tts'],
  ['https://maps.google.com/maps?q=18.1265%2C-15.9558&z=17&hl=fr'],
  ['https://www.google.com/maps/place/X/@18.1000,-15.9000,17z/data=!3m1!8m2!3d18.1265!4d-15.9558'],
])('finds the pin in %s', (text) => {
  expect(positionOf(text)).toEqual({ lat: 18.1265, lng: -15.9558 });
});

test.each([
  [''],
  ['Teyarett, rue 42'],
  ['https://maps.app.goo.gl/AbC123'],
  ['100% sûr'],
  ['98.1265, -15.9558'],
])('finds nothing in %s', (text) => {
  expect(positionOf(text)).toBeUndefined();
});
