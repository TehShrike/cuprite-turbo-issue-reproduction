# Cuprite Turbo Focus Reproduction

Capybara test that reproduces text being typed into the wrong field when cuprite 0.21 or later fills in a form that Turbo updates.

## Cause

Cuprite 0.21 changed how `Capybara::Cuprite::Node#set` enters text into a text field. Cuprite 0.20.1 set the value inside a single JavaScript call. Cuprite 0.21 focuses the field and then sends one pair of key events per character. The keys go to whichever element has focus when each key arrives.

Turbo restores focus after it renders a Turbo Stream response. `withPreservedFocus` in `public/turbo.js` records `document.activeElement` when the render begins. On the next animation frame if a different element has focus, Turbo focuses the recorded element again.

The form in `views/form.erb` submits itself on every `change` event, and `POST /save` responds with a Turbo Stream. The test fills in twelve text fields. Cuprite finishes each field by blurring and focusing it, which fires `change` and leaves focus on that field. The failure happens in this order:

1. Cuprite finishes typing into field 1. The form submits.
2. The Turbo Stream response arrives while field 1 still has focus. Turbo records field 1.
3. Cuprite focuses field 2 and begins sending keys.
4. The animation frame arrives. Turbo sees that field 2 has focus and focuses field 1.
5. The remaining keys for field 2 go to field 1.

A failing run prints field values such as `"Some value 1e value 2"` for field 1 and `"Som"` for field 2.

## Run the Test

```bash
bundle install
ruby test/ui.rb
```

The command exits with status 1 when any field holds the wrong text.

## Run Against Another Cuprite Version

The `Gemfile` reads the cuprite version from `CUPRITE_VERSION` and defaults to 0.21. Set the variable for both commands.

```bash
CUPRITE_VERSION=0.20.1 bundle update cuprite
CUPRITE_VERSION=0.20.1 ruby test/ui.rb
```

## [Turbo](https://turbo.hotwired.dev/)

`public/turbo.js` is the unmodified `dist/turbo.es2017-umd.js` file from the `@hotwired/turbo` 8.0.23 npm package.
