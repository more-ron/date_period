require "active_support"
require "active_support/core_ext"

class DatePeriod::Week

  include Comparable

  class << self
    def including(datish)
      date = datish.to_date
      new year: date.cwyear, week: date.cweek
    end

    def current
      including Date.current
    end

    def load(serialized_week)
      data = JSON.load serialized_week
      new year: data["year"], week: data["week"]
    end

    def dump(period)
      JSON.dump("year" => period.year, "week" => period.week)
    end
  end

  attr_reader :year, :week

  def initialize(year: Date.current.cwyear, week: Date.current.cweek)
    @year = year
    @week = week
  end

  def succ
    self.class.including(last_day + 1.day)
  end
  alias :next :succ

  def prev
    self.class.including(first_day - 1.day)
  end

  def <=>(other)
    [year, week] <=> [other.year, other.week]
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
    Date.commercial(year, week, 1)
  end

  def last_day
    Date.commercial(year, week, 7)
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
    format("%04d-W%02d", year, week)
  end

  def hash
    @hash ||= [self.class, year, week].hash
  end

  private

  def Duration(duration)
    duration.kind_of?(ActiveSupport::Duration) ? duration : duration.weeks
  end

end
