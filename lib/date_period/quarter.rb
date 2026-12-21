# frozen_string_literal: true

require "date_period/period"

module DatePeriod
  class Quarter
    include Period

    class << self
      def including(datish, seed_day: nil)
        date = datish.to_date
        candidate = new(seed_day, year: date.year, quarter: ((date.month - 1) / 3) + 1)
        candidate = candidate.prev while date < candidate.first_day
        candidate = candidate.next while date > candidate.last_day
        candidate
      end

      def load(serialized_quarter)
        data = JSON.parse(serialized_quarter)
        new(data["seed_day"], year: data["year"], quarter: data["quarter"])
      end

      def dump(period)
        data = { "year" => period.year, "quarter" => period.quarter }
        data["seed_day"] = period.seed_day.iso8601 unless period.standard_seed?
        JSON.dump(data)
      end
    end

    attr_reader :year, :quarter, :seed_day

    def initialize(seed_day = nil, year: nil, quarter: nil)
      seed = seed_day.present? ? seed_day.to_date : nil
      raw_year = year || seed&.year || Date.current.year
      raw_quarter = quarter || (((seed&.month || Date.current.month) - 1) / 3) + 1

      year_offset, zero_based_quarter = (raw_quarter - 1).divmod(4)
      @year = raw_year + year_offset
      @quarter = zero_based_quarter + 1
      @seed_day = seed || Date.new(@year, ((@quarter - 1) * 3) + 1, 1)
    end

    def succ
      self.class.new(custom_seed_day, year: year, quarter: quarter + 1)
    end
    alias next succ

    def prev
      self.class.new(custom_seed_day, year: year, quarter: quarter - 1)
    end

    def first_day
      @first_day ||= @seed_day + (periods_since_seed * 3).months
    end

    def last_day
      @last_day ||= (@seed_day + ((periods_since_seed + 1) * 3).months) - 1.day
    end

    def standard_seed?
      seed_day.day == 1 && [1, 4, 7, 10].include?(seed_day.month)
    end

    private

    def standard_inspect
      "Q#{quarter} #{year}"
    end

    def periods_since_seed
      @periods_since_seed ||= begin
        seed_quarter = ((seed_day.month - 1) / 3) + 1
        ((year - seed_day.year) * 4) + (quarter - seed_quarter)
      end
    end

    def shift_by(duration, sign)
      if duration.is_a?(ActiveSupport::Duration)
        if (duration.parts.keys - %i[years months]).empty?
          months = (duration.parts[:years].to_i * 12) + duration.parts[:months].to_i
          if (months % 3).zero?
            return self.class.new(custom_seed_day, year: year, quarter: quarter + (sign * (months / 3)))
          end
        end
        shifted_date = sign.positive? ? first_day + duration : first_day - duration
        self.class.including(shifted_date, seed_day: custom_seed_day)
      elsif duration.is_a?(Integer)
        self.class.new(custom_seed_day, year: year, quarter: quarter + (sign * duration))
      else
        offset = (duration * 3).months
        shifted_date = sign.positive? ? first_day + offset : first_day - offset
        self.class.including(shifted_date, seed_day: custom_seed_day)
      end
    end
  end
end
