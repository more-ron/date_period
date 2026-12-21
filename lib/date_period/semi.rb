require "active_support"
require "active_support/core_ext"

class DatePeriod::Semi

  include Comparable

  class << self
    def including(datish, seed_day: nil)
      date = datish.to_date
      candidate = new(seed_day, year: date.year, semi: date.month <= 6 ? 1 : 2)
      candidate = candidate.prev while date < candidate.first_day
      candidate = candidate.next while date > candidate.last_day
      candidate
    end

    def current(seed_day: nil)
      including Date.current, seed_day: seed_day
    end

    def load(serialized_semi)
      data = JSON.load serialized_semi
      new data["seed_day"], year: data["year"], semi: data["semi"]
    end

    def dump(period)
      data = { "year" => period.year, "semi" => period.semi }
      data["seed_day"] = period.seed_day.iso8601 unless period.send(:standard_seed?)
      JSON.dump(data)
    end
  end

  attr_reader :year, :semi, :seed_day

  def initialize(seed_day = nil, year: nil, semi: nil)
    seed = seed_day.present? ? seed_day.to_date : nil
    raw_year = year || seed&.year || Date.current.year
    raw_semi = semi || (seed ? (seed.month <= 6 ? 1 : 2) : (Date.current.month <= 6 ? 1 : 2))

    year_offset, zero_based_semi = (raw_semi - 1).divmod(2)
    @year = raw_year + year_offset
    @semi = zero_based_semi + 1
    @seed_day = seed || Date.new(@year, @semi == 1 ? 1 : 7, 1)
  end

  def succ
    self.class.new custom_seed_day, year: year, semi: semi + 1
  end
  alias :next :succ

  def prev
    self.class.new custom_seed_day, year: year, semi: semi - 1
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
    @first_day ||= @seed_day + (periods_since_seed * 6).months
  end

  def last_day
    @last_day ||= (@seed_day + ((periods_since_seed + 1) * 6).months) - 1.day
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
      "S#{semi} #{year}"
    else
      "#{first_day.strftime('%b %-d, %Y')}..#{last_day.strftime('%b %-d, %Y')}"
    end
  end

  def hash
    @hash ||= [self.class, first_day, last_day].hash
  end

  private

  def standard_seed?
    seed_day.day == 1 && [1, 7].include?(seed_day.month)
  end

  def custom_seed_day
    standard_seed? ? nil : seed_day
  end

  def periods_since_seed
    @periods_since_seed ||= begin
      seed_semi = seed_day.month <= 6 ? 1 : 2
      ((year - seed_day.year) * 2) + (semi - seed_semi)
    end
  end

  def shift_by(duration, sign)
    if duration.is_a?(ActiveSupport::Duration)
      if (duration.parts.keys - [:years, :months]).empty?
        months = (duration.parts[:years].to_i * 12) + duration.parts[:months].to_i
        if months % 6 == 0
          return self.class.new custom_seed_day, year: year, semi: semi + (sign * (months / 6))
        end
      end
      shifted_date = sign.positive? ? first_day + duration : first_day - duration
      self.class.including(shifted_date, seed_day: custom_seed_day)
    elsif duration.is_a?(Integer)
      self.class.new custom_seed_day, year: year, semi: semi + (sign * duration)
    else
      shifted_date = sign.positive? ? first_day + Duration(duration) : first_day - Duration(duration)
      self.class.including(shifted_date, seed_day: custom_seed_day)
    end
  end

  def Duration(duration)
    duration.kind_of?(ActiveSupport::Duration) ? duration : (duration * 6).months
  end

end
