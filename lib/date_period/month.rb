require "active_support"
require "active_support/core_ext"

class DatePeriod::Month

  include Comparable

  class << self
    def including(datish, seed_day: nil)
      date = datish.to_date
      candidate = new(seed_day, year: date.year, month: date.month)
      if date < candidate.first_day
        candidate.prev
      elsif date > candidate.last_day
        candidate.next
      else
        candidate
      end
    end

    def current(seed_day: nil)
      including Date.current, seed_day: seed_day
    end

    def load(serialized_month)
      data = JSON.load serialized_month
      new data["seed_day"], year: data["year"], month: data["month"]
    end

    def dump(month)
      data = { "year" => month.year, "month" => month.month }
      data["seed_day"] = month.seed_day.iso8601 if month.seed_day.day != 1
      JSON.dump(data)
    end
  end

  attr_reader :year, :month, :seed_day

  def initialize(seed_day = nil, year: nil, month: nil)
    seed = seed_day.present? ? seed_day.to_date : nil
    raw_year = year || seed&.year || Date.current.year
    raw_month = month || seed&.month || Date.current.month

    year_offset, zero_based_month = (raw_month - 1).divmod(12)
    @year = raw_year + year_offset
    @month = zero_based_month + 1
    @seed_day = seed || Date.new(@year, @month, 1)
  end

  def succ
    self.class.new seed_day, year: year, month: month + 1
  end
  alias :next :succ

  def prev
    self.class.new seed_day, year: year, month: month - 1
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
    other.is_a?(self.class) && first_day == other.first_day && last_day == other.last_day
  end

  def first_day
    @first_day ||= @seed_day + periods_since_seed.months
  end

  def last_day
    @last_day ||= (@seed_day + (periods_since_seed + 1).months) - 1.day
  end

  def date_period
    first_day .. last_day
  end

  def first_moment(zone: Time.zone)
    Time.use_zone(zone){ first_day.beginning_of_day }
  end

  def last_moment(zone: Time.zone)
    Time.use_zone(zone){ last_day.end_of_day }
  end

  def time_period
    first_moment .. last_moment
  end

  def include?(datish)
    date_period.cover?(datish.to_date)
  end

  def inspect
    if first_day.day == 1 && last_day == first_day.end_of_month
      first_day.strftime "%b %Y"
    else
      "#{first_day.strftime('%b %-d, %Y')}..#{last_day.strftime('%b %-d, %Y')}"
    end
  end

  protected

  def hash
    @hash ||= [self.class, first_day, last_day].hash
  end

  private

  def shift_by(duration, sign)
    if duration.is_a?(ActiveSupport::Duration)
      if (duration.parts.keys - [:years, :months]).empty?
        months = (duration.parts[:years].to_i * 12) + duration.parts[:months].to_i
        self.class.new seed_day, year: year, month: month + (sign * months)
      else
        shifted_date = sign.positive? ? first_day + duration : first_day - duration
        self.class.including(shifted_date, seed_day: seed_day)
      end
    elsif duration.is_a?(Integer)
      self.class.new seed_day, year: year, month: month + (sign * duration)
    else
      shifted_date = sign.positive? ? first_day + Duration(duration) : first_day - Duration(duration)
      self.class.including(shifted_date, seed_day: seed_day)
    end
  end

  def Duration(duration)
    duration.kind_of?(ActiveSupport::Duration) ? duration : duration.month
  end

  def periods_since_seed
    @periods_since_seed ||= ((year - seed_day.year) * 12) + (month - seed_day.month)
  end
end
