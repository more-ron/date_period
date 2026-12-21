require "active_support"
require "active_support/core_ext"

class DatePeriod::Semi

  include Comparable

  class << self
    def including(datish)
      date = datish.to_date
      new year: date.year, semi: date.month <= 6 ? 1 : 2
    end

    def current
      including Date.current
    end

    def load(serialized_semi)
      data = JSON.load serialized_semi
      new year: data["year"], semi: data["semi"]
    end

    def dump(period)
      JSON.dump("year" => period.year, "semi" => period.semi)
    end
  end

  attr_reader :year, :semi

  def initialize(year: Date.current.year, semi: Date.current.month <= 6 ? 1 : 2)
    @year = year
    @semi = semi
  end

  def succ
    self.class.including(last_day + 1.day)
  end
  alias :next :succ

  def prev
    self.class.including(first_day - 1.day)
  end

  def <=>(other)
    [year, semi] <=> [other.year, other.semi]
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
    Date.new(year, semi == 1 ? 1 : 7, 1)
  end

  def last_day
    Date.new(year, semi == 1 ? 6 : 12, 1).end_of_month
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
    "S#{semi} #{year}"
  end

  def hash
    @hash ||= [self.class, year, semi].hash
  end

  private

  def Duration(duration)
    duration.kind_of?(ActiveSupport::Duration) ? duration : (duration * 6).months
  end

end
