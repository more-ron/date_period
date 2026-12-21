# frozen_string_literal: true

require "date_period/period"

module DatePeriod
  class Week
    include Period

    class << self
      def including(datish, seed_day: nil)
        date = datish.to_date
        if seed_day.present?
          seed = seed_day.to_date
          offset = (date - seed).to_i.div(7)
          period_start = seed + (offset * 7).days
          new(seed, year: period_start.cwyear, week: period_start.cweek)
        else
          new(year: date.cwyear, week: date.cweek)
        end
      end

      def load(serialized_week)
        data = JSON.parse(serialized_week)
        new(data["seed_day"], year: data["year"], week: data["week"])
      end

      def dump(period)
        data = { "year" => period.year, "week" => period.week }
        data["seed_day"] = period.seed_day.iso8601 unless period.standard_seed?
        JSON.dump(data)
      end
    end

    attr_reader :year, :week, :seed_day

    def initialize(seed_day = nil, year: nil, week: nil)
      seed = seed_day.present? ? seed_day.to_date : nil
      @year = year || seed&.cwyear || Date.current.cwyear
      @week = week || seed&.cweek || Date.current.cweek
      @seed_day = seed || Date.commercial(@year, @week, 1)
    end

    def succ
      self.class.including(last_day + 1.day, seed_day: custom_seed_day)
    end
    alias next succ

    def prev
      self.class.including(first_day - 1.day, seed_day: custom_seed_day)
    end

    def first_day
      @first_day ||= if standard_seed?
        Date.commercial(year, week, 1)
      else
        week_start = Date.commercial(year, week, 1)
        offset = ((week_start - seed_day).to_i + 6).div(7)
        seed_day + (offset * 7).days
      end
    end

    def last_day
      @last_day ||= first_day + 6.days
    end

    def standard_seed?
      seed_day.cwday == 1
    end

    private

    def standard_inspect
      format("%04d-W%02d", year, week)
    end

    def shift_by(duration, sign)
      shifted_date = if duration.is_a?(ActiveSupport::Duration)
        sign.positive? ? first_day + duration : first_day - duration
      elsif duration.is_a?(Integer)
        first_day + (sign * duration * 7).days
      else
        sign.positive? ? first_day + duration.weeks : first_day - duration.weeks
      end
      self.class.including(shifted_date, seed_day: custom_seed_day)
    end
  end
end
