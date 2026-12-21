require "active_support"
require "active_support/core_ext"

class DatePeriod::Year

  include Comparable

  class << self
    def including(datish)
      date = datish.to_date
      new year: date.year
    end

    def current
      including Date.current
    end

    def load(serialized_year)
      data = JSON.load serialized_year
      new year: data["year"]
    end

    def dump(period)
      JSON.dump("year" => period.year)
    end
  end

  attr_reader :year

  def initialize(year: Date.current.year)
    @year = year
  end

  def succ
    self.class.new year: year + 1
  end
  alias :next :succ

  def prev
    self.class.new year: year - 1
  end

  def <=>(other)
    year <=> other.year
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
    Date.new(year, 1, 1)
  end

  def last_day
    Date.new(year, 12, 31)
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
    year.to_s
  end

  def hash
    @hash ||= [self.class, year].hash
  end

  private

  def Duration(duration)
    duration.kind_of?(ActiveSupport::Duration) ? duration : duration.years
  end

end
