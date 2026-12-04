# Cuprite Turbo Focus Reproduction

A Sinatra application and a Capybara test that reproduce text being typed into the wrong field when cuprite 0.21 or later fills in a form that Turbo updates.

## Cause

Cuprite 0.21 changed how `Capybara::Cuprite::Node#set` enters text into a text field. Cuprite 0.20.1 set the value inside a single JavaScript call. Cuprite 0.21 focuses the field and then sends one pair of key events per character through the Chrome DevTools Protocol. The keys go to whichever element has focus when each key arrives.

Turbo restores focus after it renders a Turbo Stream response. `withPreservedFocus` in `public/turbo.js` records `document.activeElement` when the render begins and waits for the next animation frame. If a different element has focus at that frame, Turbo focuses the recorded element again.

The form in `views/form.erb` submits itself on every `change` event, and `POST /save` responds with a Turbo Stream. The test fills in twelve text fields in order. Cuprite finishes each field by blurring and focusing it, which fires `change` and leaves focus on that field. The failure happens in this order:

1. Cuprite finishes typing into field 1. The form submits.
2. The Turbo Stream response arrives while field 1 still has focus. Turbo records field 1.
3. Cuprite focuses field 2 and begins sending keys.
4. The animation frame arrives. Turbo sees that field 2 has focus and focuses field 1.
5. The remaining keys for field 2 go to field 1.

A failing run prints field values such as `"Some value 1e value 2"` for field 1 and `"Som"` for field 2.

## Requirements

- Ruby
- A Bundler version that supports the `cooldown` option in the `Gemfile`. The measurements below used Bundler 4.1.1.
- Google Chrome or Chromium

## Run the Test

```bash
bundle install
ruby test/ui.rb
```

The command exits with status 1 when any field holds the wrong text. Running the test file directly with `ruby test/ui/text_fields/set_during_form_update.rb` prints the same output and exits with status 0 even when assertions fail.

To run the test repeatedly and count failed runs, run `NEURON_HOME/test-flaky-ui` from this directory.

## Results

Measured on Fri Dec 4 2026 with Ruby 4.0.10, Capybara 3.40.0, Turbo 8.0.23, and headless Chrome on Linux.

| cuprite | ferrum | Failed runs |
| --- | --- | --- |
| 0.20.1 | 0.20.2 | 0 of 25 |
| 0.21 | 0.21.0 | 40 of 40 |

An earlier draft of the test with eight fields, run 60 times in one process, failed 59 of 60 times with cuprite 0.22 and ferrum 0.22.0.

## Run Against Another Cuprite Version

The `Gemfile` reads the cuprite version from `CUPRITE_VERSION` and defaults to 0.21. Set the variable for both commands.

```bash
CUPRITE_VERSION=0.20.1 bundle update cuprite
CUPRITE_VERSION=0.20.1 ruby test/ui.rb
```

## Turbo

`public/turbo.js` is the unmodified `dist/turbo.es2017-umd.js` file from the `@hotwired/turbo` 8.0.23 npm package.
