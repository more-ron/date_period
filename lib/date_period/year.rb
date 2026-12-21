# frozen_string_literal: true

require "date_period/period"

module DatePeriod
  class Year
    include Period

    class << self
      def including(datish, seed_day: nil)
        date = datish.to_date
        candidate = new(seed_day, year: date.year)
        candidate = candidate.prev while date < candidate.first_day
        candidate = candidate.next while date > candidate.last_day
        candidate
      end

      def load(serialized_year)
        data = JSON.parse(serialized_year)
        new(data["seed_day"], year: data["year"])
      end

      def dump(period)
        data = { "year" => period.year }
        data["seed_day"] = period.seed_day.iso8601 unless period.standard_seed?
        JSON.dump(data)
      end
    end

    attr_reader :year, :seed_day

    def initialize(seed_day = nil, year: nil)
      seed = seed_day.present? ? seed_day.to_date : nil
      @year = year || seed&.year || Date.current.year
      @seed_day = seed || Date.new(@year, 1, 1)
    end

    def succ
      self.class.new(custom_seed_day, year: year + 1)
    end
    alias next succ

    def prev
      self.class.new(custom_seed_day, year: year - 1)
    end

    def first_day
      @first_day ||= @seed_day + periods_since_seed.years
    end

    def last_day
      @last_day ||= (@seed_day + (periods_since_seed + 1).years) - 1.day
    end

    def standard_seed?
      seed_day.month == 1 && seed_day.day == 1
    end

    private

    def standard_inspect
      year.to_s
    end

    def periods_since_seed
      @periods_since_seed ||= year - seed_day.year
    end

    def shift_by(duration, sign)
      if duration.is_a?(ActiveSupport::Duration)
        if duration.parts.keys == [:years]
          return self.class.new(custom_seed_day, year: year + (sign * duration.parts[:years].to_i))
        end
        shifted_date = sign.positive? ? first_day + duration : first_day - duration
        self.class.including(shifted_date, seed_day: custom_seed_day)
      elsif duration.is_a?(Integer)
        self.class.new(custom_seed_day, year: year + (sign * duration))
      else
        shifted_date = sign.positive? ? first_day + duration.years : first_day - duration.years
        self.class.including(shifted_date, seed_day: custom_seed_day)
      end
    end
  end
end
