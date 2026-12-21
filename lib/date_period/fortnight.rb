require "date_period/bi_week"

class DatePeriod::Fortnight < DatePeriod::BiWeek

  class << self
    def including(datish, seed_day: nil)
      date = datish.to_date
      if seed_day.present?
        seed = seed_day.to_date
        offset = (date - seed).to_i.div(14)
        period_start = seed + (offset * 14).days
        new seed, year: period_start.cwyear, fortnight: ((period_start.cweek - 1) / 2) + 1
      else
        new year: date.cwyear, fortnight: ((date.cweek - 1) / 2) + 1
      end
    end

    def load(serialized_fortnight)
      data = JSON.load serialized_fortnight
      new data["seed_day"], year: data["year"], fortnight: data["fortnight"]
    end

    def dump(period)
      data = { "year" => period.year, "fortnight" => period.fortnight }
      data["seed_day"] = period.seed_day.iso8601 unless period.send(:standard_seed?)
      JSON.dump(data)
    end
  end

  alias_method :fortnight, :bi_week

  def initialize(seed_day = nil, year: nil, fortnight: nil)
    super(seed_day, year: year, bi_week: fortnight)
  end

  def inspect
    if standard_seed?
      format("%04d-FN%02d", year, fortnight)
    else
      "#{first_day.strftime('%b %-d, %Y')}..#{last_day.strftime('%b %-d, %Y')}"
    end
  end

end
