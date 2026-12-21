require "active_support"
require "active_support/core_ext"

class DatePeriod::Decade

  include Comparable

  class << self
    def including(datish, seed_day: nil)
      date = datish.to_date
      candidate = new(seed_day, decade: (date.year / 10) * 10)
      candidate = candidate.prev while date < candidate.first_day
      candidate = candidate.next while date > candidate.last_day
      candidate
    end

    def current(seed_day: nil)
      including Date.current, seed_day: seed_day
    end

    def load(serialized_decade)
      data = JSON.load serialized_decade
      new data["seed_day"], decade: data["decade"]
    end

    def dump(period)
      data = { "decade" => period.decade }
      data["seed_day"] = period.seed_day.iso8601 unless period.send(:standard_seed?)
      JSON.dump(data)
    end
  end

  attr_reader :decade, :seed_day

  def initialize(seed_day = nil, decade: nil)
    seed = seed_day.present? ? seed_day.to_date : nil
    raw_decade = decade || seed&.year || Date.current.year
    @decade = (raw_decade / 10) * 10
    @seed_day = seed || Date.new(@decade, 1, 1)
  end

  def succ
    self.class.new custom_seed_day, decade: decade + 10
  end
  alias :next :succ

  def prev
    self.class.new custom_seed_day, decade: decade - 10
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
    @first_day ||= @seed_day + (periods_since_seed * 10).years
  end

  def last_day
    @last_day ||= (@seed_day + ((periods_since_seed + 1) * 10).years) - 1.day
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
      "#{decade}s"
    else
      "#{first_day.strftime('%b %-d, %Y')}..#{last_day.strftime('%b %-d, %Y')}"
    end
  end

  def hash
    @hash ||= [self.class, first_day, last_day].hash
  end

  private

  def standard_seed?
    seed_day.year % 10 == 0 && seed_day.month == 1 && seed_day.day == 1
  end

  def custom_seed_day
    standard_seed? ? nil : seed_day
  end

  def periods_since_seed
    @periods_since_seed ||= (decade - ((seed_day.year / 10) * 10)) / 10
  end

  def shift_by(duration, sign)
    if duration.is_a?(ActiveSupport::Duration)
      if duration.parts.keys == [:years] && duration.parts[:years].to_i % 10 == 0
        return self.class.new custom_seed_day, decade: decade + (sign * duration.parts[:years].to_i)
      end
      shifted_date = sign.positive? ? first_day + duration : first_day - duration
      self.class.including(shifted_date, seed_day: custom_seed_day)
    elsif duration.is_a?(Integer)
      self.class.new custom_seed_day, decade: decade + (sign * duration * 10)
    else
      shifted_date = sign.positive? ? first_day + Duration(duration) : first_day - Duration(duration)
      self.class.including(shifted_date, seed_day: custom_seed_day)
    end
  end

  def Duration(duration)
    duration.kind_of?(ActiveSupport::Duration) ? duration : (duration * 10).years
  end

end
