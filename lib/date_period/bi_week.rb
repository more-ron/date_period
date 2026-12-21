require "active_support"
require "active_support/core_ext"

class DatePeriod::BiWeek

  include Comparable

  class << self
    def including(datish)
      date = datish.to_date
      new year: date.cwyear, bi_week: ((date.cweek - 1) / 2) + 1
    end

    def current
      including Date.current
    end

    def load(serialized_bi_week)
      data = JSON.load serialized_bi_week
      new year: data["year"], bi_week: data["bi_week"]
    end

    def dump(period)
      JSON.dump("year" => period.year, "bi_week" => period.bi_week)
    end
  end

  attr_reader :year, :bi_week

  def initialize(year: Date.current.cwyear, bi_week: ((Date.current.cweek - 1) / 2) + 1)
    @year = year
    @bi_week = bi_week
  end

  def succ
    self.class.including(last_day + 1.day)
  end
  alias :next :succ

  def prev
    self.class.including(first_day - 1.day)
  end

  def <=>(other)
    [year, bi_week] <=> [other.year, other.bi_week]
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
    Date.commercial(year, start_week, 1)
  end

  def last_day
    end_week = [start_week + 1, Date.commercial(year, -1, 7).cweek].min
    Date.commercial(year, end_week, 7)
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
    format("%04d-BW%02d", year, bi_week)
  end

  def hash
    @hash ||= [self.class, year, bi_week].hash
  end

  private

  def start_week
    (bi_week - 1) * 2 + 1
  end

  def Duration(duration)
    duration.kind_of?(ActiveSupport::Duration) ? duration : (duration * 2).weeks
  end

end
