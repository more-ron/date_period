require "active_support"
require "active_support/core_ext"

class DatePeriod::Quarter

  include Comparable

  class << self
    def including(datish)
      date = datish.to_date
      new year: date.year, quarter: ((date.month - 1) / 3) + 1
    end

    def current
      including Date.current
    end

    def load(serialized_quarter)
      data = JSON.load serialized_quarter
      new year: data["year"], quarter: data["quarter"]
    end

    def dump(period)
      JSON.dump("year" => period.year, "quarter" => period.quarter)
    end
  end

  attr_reader :year, :quarter

  def initialize(year: Date.current.year, quarter: ((Date.current.month - 1) / 3) + 1)
    @year = year
    @quarter = quarter
  end

  def succ
    self.class.including(last_day + 1.day)
  end
  alias :next :succ

  def prev
    self.class.including(first_day - 1.day)
  end

  def <=>(other)
    [year, quarter] <=> [other.year, other.quarter]
  end

  def +(duration)
    self.class.including(first_day + Duration(duration))
  end

  def -(duration)
    self.class.including(first_day - Duration(duration))
  end

  def to_date
    first_day
  end

  def eql?(other)
    other.instance_of?(self.class) && hash == other.hash
  end

  def first_day
    Date.new(year, (quarter - 1) * 3 + 1, 1)
  end

  def last_day
    first_day.end_of_quarter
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
    "Q#{quarter} #{year}"
  end

  def hash
    @hash ||= [self.class, year, quarter].hash
  end

  private

  def Duration(duration)
    duration.kind_of?(ActiveSupport::Duration) ? duration : (duration * 3).months
  end

end
