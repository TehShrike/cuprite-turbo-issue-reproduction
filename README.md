# Cuprite Turbo Focus Reproduction

A Capybara test that reproduces Cuprite typing into the wrong field when Turbo restores focus during typing. The issue began with Cuprite 0.21 and still occurs with 1.0.

## Cause

Cuprite 0.20.1 set a text field's value in a single JavaScript call. Starting with 0.21, `Capybara::Cuprite::Node#set` focuses the field and sends key events for each character. If focus moves while Cuprite is typing, the remaining characters go to the newly focused field.

Turbo's `withPreservedFocus` in `public/turbo.js` remembers which element has focus before rendering a Turbo Stream response. On the next animation frame, it restores focus to that element if focus has moved.

The test fills in twelve text fields in `views/form.erb`. Cuprite finishes each field by blurring and refocusing it, which fires a `change` event. The form submits on each `change`. The response updates a status message through a Turbo Stream.

The failure depends on timing:

1. Cuprite finishes typing into field 1. The form submits.
2. Turbo begins rendering the response while field 1 still has focus. It remembers field 1.
3. Cuprite focuses field 2 and begins sending keys.
4. On the next animation frame, Turbo restores focus to field 1.
5. The remaining keys for field 2 go to field 1.

A failing run prints field values such as `"Some value 1e value 2"` for field 1 and `"Som"` for field 2.

## Run the Test

```bash
bundle install
ruby test/ui.rb
```

The test prints each field's value and exits with status 1 if any value is wrong.

## Run Against Another Cuprite Version

Cuprite defaults to 1.0. To run with 0.20.1, set `CUPRITE_VERSION` for both dependency resolution and the test:

```bash
CUPRITE_VERSION=0.20.1 bundle update cuprite
CUPRITE_VERSION=0.20.1 ruby test/ui.rb
```

## Turbo Version

`public/turbo.js` is the unmodified `dist/turbo.es2017-umd.js` file from the [Turbo](https://turbo.hotwired.dev/) 8.0.23 npm package (`@hotwired/turbo`).
