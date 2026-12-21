require "active_support"
require "active_support/core_ext"

class DatePeriod::Millenium

  include Comparable

  class << self
    def including(datish)
      date = datish.to_date
      new millenium: ((date.year - 1) / 1000) + 1
    end

    def current
      including Date.current
    end

    def load(serialized_millenium)
      data = JSON.load serialized_millenium
      new millenium: data["millenium"]
    end

    def dump(period)
      JSON.dump("millenium" => period.millenium)
    end
  end

  attr_reader :millenium

  def initialize(millenium: ((Date.current.year - 1) / 1000) + 1)
    @millenium = millenium
  end

  def succ
    self.class.new millenium: millenium + 1
  end
  alias :next :succ

  def prev
    self.class.new millenium: millenium - 1
  end

  def <=>(other)
    millenium <=> other.millenium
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
    Date.new((millenium - 1) * 1000 + 1, 1, 1)
  end

  def last_day
    Date.new(millenium * 1000, 12, 31)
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
    "#{millenium.ordinalize} millenium"
  end

  def hash
    @hash ||= [self.class, millenium].hash
  end

  private

  def Duration(duration)
    duration.kind_of?(ActiveSupport::Duration) ? duration : (duration * 1000).years
  end

end
