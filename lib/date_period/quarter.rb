require "active_support"
require "active_support/core_ext"

class DatePeriod::Quarter

  include Comparable

  class << self
    def including(datish, seed_day: nil)
      date = datish.to_date
      candidate = new(seed_day, year: date.year, quarter: ((date.month - 1) / 3) + 1)
      candidate = candidate.prev while date < candidate.first_day
      candidate = candidate.next while date > candidate.last_day
      candidate
    end

    def current(seed_day: nil)
      including Date.current, seed_day: seed_day
    end

    def load(serialized_quarter)
      data = JSON.load serialized_quarter
      new data["seed_day"], year: data["year"], quarter: data["quarter"]
    end

    def dump(period)
      data = { "year" => period.year, "quarter" => period.quarter }
      data["seed_day"] = period.seed_day.iso8601 unless period.send(:standard_seed?)
      JSON.dump(data)
    end
  end

  attr_reader :year, :quarter, :seed_day

  def initialize(seed_day = nil, year: nil, quarter: nil)
    seed = seed_day.present? ? seed_day.to_date : nil
    raw_year = year || seed&.year || Date.current.year
    raw_quarter = quarter || (seed ? ((seed.month - 1) / 3) + 1 : ((Date.current.month - 1) / 3) + 1)

    year_offset, zero_based_quarter = (raw_quarter - 1).divmod(4)
    @year = raw_year + year_offset
    @quarter = zero_based_quarter + 1
    @seed_day = seed || Date.new(@year, (@quarter - 1) * 3 + 1, 1)
  end

  def succ
    self.class.new custom_seed_day, year: year, quarter: quarter + 1
  end
  alias :next :succ

  def prev
    self.class.new custom_seed_day, year: year, quarter: quarter - 1
  end

  def <=>(other)
    return nil unless other.is_a?(self.class)

    [first_day, last_day] <=> [other.first_day, other.last_day]
  end

  def +(duration)
    shift_by(duration, 1)
  end

  def -(duration)
    shift_by(duration, -1)
  end

  def to_date
    first_day
  end

  def eql?(other)
    other.instance_of?(self.class) && first_day == other.first_day && last_day == other.last_day
  end

  def first_day
    @first_day ||= @seed_day + (periods_since_seed * 3).months
  end

  def last_day
    @last_day ||= (@seed_day + ((periods_since_seed + 1) * 3).months) - 1.day
  end

  def date_period
    first_day .. last_day
  end

  def first_moment(zone: Time.zone)
    Time.use_zone(zone) { first_day.beginning_of_day }
  end

  def last_moment(zone: Time.zone)
    Time.use_zone(zone) { last_day.end_of_day }
  end

  def time_period
    first_moment .. last_moment
  end

  def include?(datish)
    date_period.cover?(datish.to_date)
  end

  def inspect
    if standard_seed?
      "Q#{quarter} #{year}"
    else
      "#{first_day.strftime('%b %-d, %Y')}..#{last_day.strftime('%b %-d, %Y')}"
    end
  end

  def hash
    @hash ||= [self.class, first_day, last_day].hash
  end

  private

  def standard_seed?
    seed_day.day == 1 && [1, 4, 7, 10].include?(seed_day.month)
  end

  def custom_seed_day
    standard_seed? ? nil : seed_day
  end

  def periods_since_seed
    @periods_since_seed ||= begin
      seed_quarter = ((seed_day.month - 1) / 3) + 1
      ((year - seed_day.year) * 4) + (quarter - seed_quarter)
    end
  end

  def shift_by(duration, sign)
    if duration.is_a?(ActiveSupport::Duration)
      if (duration.parts.keys - [:years, :months]).empty?
        months = (duration.parts[:years].to_i * 12) + duration.parts[:months].to_i
        if months % 3 == 0
          return self.class.new custom_seed_day, year: year, quarter: quarter + (sign * (months / 3))
        end
      end
      shifted_date = sign.positive? ? first_day + duration : first_day - duration
      self.class.including(shifted_date, seed_day: custom_seed_day)
    elsif duration.is_a?(Integer)
      self.class.new custom_seed_day, year: year, quarter: quarter + (sign * duration)
    else
      shifted_date = sign.positive? ? first_day + Duration(duration) : first_day - Duration(duration)
      self.class.including(shifted_date, seed_day: custom_seed_day)
    end
  end

  def Duration(duration)
    duration.kind_of?(ActiveSupport::Duration) ? duration : (duration * 3).months
  end

end
