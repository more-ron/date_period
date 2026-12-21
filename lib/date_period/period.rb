# frozen_string_literal: true

require "json"
require "active_support"
require "active_support/core_ext"

module DatePeriod
  module Period
    def self.included(base)
      base.include(Comparable)
      base.extend(ClassMethods)
    end

    module ClassMethods
      def current(seed_day: nil)
        including(Date.current, seed_day: seed_day)
      end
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

    def hash
      @hash ||= [self.class, first_day, last_day].hash
    end

    def date_period
      first_day..last_day
    end

    def first_moment(zone: Time.zone)
      Time.use_zone(zone) { first_day.beginning_of_day }
    end

    def last_moment(zone: Time.zone)
      Time.use_zone(zone) { last_day.end_of_day }
    end

    def time_period
      first_moment..last_moment
    end

    def include?(datish)
      date_period.cover?(datish.to_date)
    end

    def inspect
      if standard_seed?
        standard_inspect
      else
        "#{first_day.strftime('%b %-d, %Y')}..#{last_day.strftime('%b %-d, %Y')}"
      end
    end

    private

    def custom_seed_day
      standard_seed? ? nil : seed_day
    end
  end
end
