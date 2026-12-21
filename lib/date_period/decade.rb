require "active_support"
require "active_support/core_ext"

class DatePeriod::Decade

  include Comparable

  class << self
    def including(datish)
      date = datish.to_date
      new decade: (date.year / 10) * 10
    end

    def current
      including Date.current
    end

    def load(serialized_decade)
      data = JSON.load serialized_decade
      new decade: data["decade"]
    end

    def dump(period)
      JSON.dump("decade" => period.decade)
    end
  end

  attr_reader :decade

  def initialize(decade: (Date.current.year / 10) * 10)
    @decade = (decade / 10) * 10
  end

  def succ
    self.class.new decade: decade + 10
  end
  alias :next :succ

  def prev
    self.class.new decade: decade - 10
  end

  def <=>(other)
    decade <=> other.decade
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
    Date.new(decade, 1, 1)
  end

  def last_day
    Date.new(decade + 9, 12, 31)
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
    "#{decade}s"
  end

  def hash
    @hash ||= [self.class, decade].hash
  end

  private

  def Duration(duration)
    duration.kind_of?(ActiveSupport::Duration) ? duration : (duration * 10).years
  end

end
