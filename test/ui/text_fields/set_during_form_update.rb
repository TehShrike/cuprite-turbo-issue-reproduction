require_relative "../../test_init"

context "Text Fields" do
  context "Set During Form Update" do
    session = Capybara::Session.new(:cuprite, App)

    session.visit("/")

    # Each move from one field to the next can coincide with a form update.
    # Twelve fields made every one of 40 runs fail. Eight fields made 24 of 30
    # runs fail.
    field_numbers = 1..12

    control_values = field_numbers.map { |number| "Some value #{number}" }

    control_values.each.with_index(1) do |control_value, number|
      session.fill_in("some-field-#{number}", with: control_value)
    end

    control_values.each.with_index(1) do |control_value, number|
      context "Some Field #{number}" do
        value = session.find_field("some-field-#{number}").value

        comment value.inspect
        detail "Control: #{control_value.inspect}"

        test do
          assert(value == control_value)
        end
      end
    end

    session.quit
  end
end
