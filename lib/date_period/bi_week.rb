require "active_support"
require "active_support/core_ext"

class DatePeriod::BiWeek

  include Comparable

  class << self
    def including(datish, seed_day: nil)
      date = datish.to_date
      if seed_day.present?
        seed = seed_day.to_date
        offset = (date - seed).to_i.div(14)
        period_start = seed + (offset * 14).days
        new seed, year: period_start.cwyear, bi_week: ((period_start.cweek - 1) / 2) + 1
      else
        new year: date.cwyear, bi_week: ((date.cweek - 1) / 2) + 1
      end
    end

    def current(seed_day: nil)
      including Date.current, seed_day: seed_day
    end

    def load(serialized_bi_week)
      data = JSON.load serialized_bi_week
      new data["seed_day"], year: data["year"], bi_week: data["bi_week"]
    end

    def dump(period)
      data = { "year" => period.year, "bi_week" => period.bi_week }
      data["seed_day"] = period.seed_day.iso8601 unless period.send(:standard_seed?)
      JSON.dump(data)
    end
  end

  attr_reader :year, :bi_week, :seed_day

  def initialize(seed_day = nil, year: nil, bi_week: nil)
    seed = seed_day.present? ? seed_day.to_date : nil
    @year = year || seed&.cwyear || Date.current.cwyear
    @bi_week = bi_week || (seed ? ((seed.cweek - 1) / 2) + 1 : ((Date.current.cweek - 1) / 2) + 1)
    @custom_seed = seed.present?
    @seed_day = seed || Date.commercial(@year, start_week, 1)
  end

  def succ
    self.class.including(last_day + 1.day, seed_day: custom_seed_day)
  end
  alias :next :succ

  def prev
    self.class.including(first_day - 1.day, seed_day: custom_seed_day)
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
    @first_day ||= if standard_seed?
      Date.commercial(year, start_week, 1)
    else
      bi_week_start = Date.commercial(year, start_week, 1)
      offset = ((bi_week_start - seed_day).to_i + 13).div(14)
      seed_day + (offset * 14).days
    end
  end

  def last_day
    @last_day ||= if standard_seed?
      end_week = [start_week + 1, Date.commercial(year, -1, 7).cweek].min
      Date.commercial(year, end_week, 7)
    else
      first_day + 13.days
    end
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
      format("%04d-BW%02d", year, bi_week)
    else
      "#{first_day.strftime('%b %-d, %Y')}..#{last_day.strftime('%b %-d, %Y')}"
    end
  end

  def hash
    @hash ||= [self.class, first_day, last_day].hash
  end

  private

  def standard_seed?
    !@custom_seed
  end

  def custom_seed_day
    standard_seed? ? nil : seed_day
  end

  def shift_by(duration, sign)
    shifted_date = if duration.is_a?(ActiveSupport::Duration)
      sign.positive? ? first_day + duration : first_day - duration
    elsif duration.is_a?(Integer)
      first_day + (sign * duration * 14).days
    else
      sign.positive? ? first_day + Duration(duration) : first_day - Duration(duration)
    end
    self.class.including(shifted_date, seed_day: custom_seed_day)
  end

  def start_week
    (bi_week - 1) * 2 + 1
  end

  def Duration(duration)
    duration.kind_of?(ActiveSupport::Duration) ? duration : (duration * 2).weeks
  end

end
