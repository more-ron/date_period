# frozen_string_literal: true

require "date_period/period"

module DatePeriod
  class Month
    include Period

    class << self
      def including(datish, seed_day: nil)
        date = datish.to_date
        candidate = new(seed_day, year: date.year, month: date.month)
        candidate = candidate.prev while date < candidate.first_day
        candidate = candidate.next while date > candidate.last_day
        candidate
      end

      def load(serialized_month)
        data = JSON.parse(serialized_month)
        new(data["seed_day"], year: data["year"], month: data["month"])
      end

      def dump(period)
        data = { "year" => period.year, "month" => period.month }
        data["seed_day"] = period.seed_day.iso8601 unless period.standard_seed?
        JSON.dump(data)
      end
    end

    attr_reader :year, :month, :seed_day

    def initialize(seed_day = nil, year: nil, month: nil)
      seed = seed_day.present? ? seed_day.to_date : nil
      raw_year = year || seed&.year || Date.current.year
      raw_month = month || seed&.month || Date.current.month

      year_offset, zero_based_month = (raw_month - 1).divmod(12)
      @year = raw_year + year_offset
      @month = zero_based_month + 1
      @seed_day = seed || Date.new(@year, @month, 1)
    end

    def succ
      self.class.new(custom_seed_day, year: year, month: month + 1)
    end
    alias next succ

    def prev
      self.class.new(custom_seed_day, year: year, month: month - 1)
    end

    def first_day
      @first_day ||= @seed_day + periods_since_seed.months
    end

    def last_day
      @last_day ||= (@seed_day + (periods_since_seed + 1).months) - 1.day
    end

    def standard_seed?
      seed_day.day == 1
    end

    private

    def standard_inspect
      first_day.strftime("%b %Y")
    end

    def periods_since_seed
      @periods_since_seed ||= ((year - seed_day.year) * 12) + (month - seed_day.month)
    end

    def shift_by(duration, sign)
      if duration.is_a?(ActiveSupport::Duration)
        if (duration.parts.keys - %i[years months]).empty?
          months = (duration.parts[:years].to_i * 12) + duration.parts[:months].to_i
          return self.class.new(custom_seed_day, year: year, month: month + (sign * months))
        end
        shifted_date = sign.positive? ? first_day + duration : first_day - duration
        self.class.including(shifted_date, seed_day: custom_seed_day)
      elsif duration.is_a?(Integer)
        self.class.new(custom_seed_day, year: year, month: month + (sign * duration))
      else
        shifted_date = sign.positive? ? first_day + duration.months : first_day - duration.months
        self.class.including(shifted_date, seed_day: custom_seed_day)
      end
    end
  end
end
