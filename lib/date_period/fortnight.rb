require "date_period/bi_week"

class DatePeriod::Fortnight < DatePeriod::BiWeek

  class << self
    def including(datish)
      date = datish.to_date
      new year: date.cwyear, fortnight: ((date.cweek - 1) / 2) + 1
    end

    def load(serialized_fortnight)
      data = JSON.load serialized_fortnight
      new year: data["year"], fortnight: data["fortnight"]
    end

    def dump(period)
      JSON.dump("year" => period.year, "fortnight" => period.fortnight)
    end
  end

  alias_method :fortnight, :bi_week

  def initialize(year: Date.current.cwyear, fortnight: ((Date.current.cweek - 1) / 2) + 1)
    super(year: year, bi_week: fortnight)
  end

  def inspect
    format("%04d-FN%02d", year, fortnight)
  end

end
