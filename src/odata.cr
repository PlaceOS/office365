module Office365::OData
  extend self

  # (key1 in ('value1', 'value2', ...))
  def in(key : String, values : Array(_)) : String
    wrap(key, "in", array(values))
  end

  # A quoted string literal: 'value'. A single quote in the value is doubled,
  # so the value can't end the literal and add to the expression around it.
  def string(value) : String
    "'#{value.to_s.gsub("'", "''")}'"
  end

  # ('value1', 'value2', ...)
  def array(values : Array(_)) : String
    wrap(values.join(", ") { |v| string(v) })
  end

  # ('value1', 'value2', ...)
  def wrap(*args) : String
    "(#{args.join(" ", &.to_s)})"
  end
end
