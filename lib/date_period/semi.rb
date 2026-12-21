# frozen_string_literal: true

require "date_period/period"

module DatePeriod
  class Semi
    include Period

    class << self
      def including(datish, seed_day: nil)
        date = datish.to_date
        candidate = new(seed_day, year: date.year, semi: date.month <= 6 ? 1 : 2)
        candidate = candidate.prev while date < candidate.first_day
        candidate = candidate.next while date > candidate.last_day
        candidate
      end

      def load(serialized_semi)
        data = JSON.parse(serialized_semi)
        new(data["seed_day"], year: data["year"], semi: data["semi"])
      end

      def dump(period)
        data = { "year" => period.year, "semi" => period.semi }
        data["seed_day"] = period.seed_day.iso8601 unless period.standard_seed?
        JSON.dump(data)
      end
    end

    attr_reader :year, :semi, :seed_day

    def initialize(seed_day = nil, year: nil, semi: nil)
      seed = seed_day.present? ? seed_day.to_date : nil
      raw_year = year || seed&.year || Date.current.year
      raw_semi = semi || ((seed&.month || Date.current.month) <= 6 ? 1 : 2)

      year_offset, zero_based_semi = (raw_semi - 1).divmod(2)
      @year = raw_year + year_offset
      @semi = zero_based_semi + 1
      @seed_day = seed || Date.new(@year, @semi == 1 ? 1 : 7, 1)
    end

    def succ
      self.class.new(custom_seed_day, year: year, semi: semi + 1)
    end
    alias next succ

    def prev
      self.class.new(custom_seed_day, year: year, semi: semi - 1)
    end

    def first_day
      @first_day ||= @seed_day + (periods_since_seed * 6).months
    end

    def last_day
      @last_day ||= (@seed_day + ((periods_since_seed + 1) * 6).months) - 1.day
    end

    def standard_seed?
      seed_day.day == 1 && [1, 7].include?(seed_day.month)
    end

    private

    def standard_inspect
      "S#{semi} #{year}"
    end

    def periods_since_seed
      @periods_since_seed ||= begin
        seed_semi = seed_day.month <= 6 ? 1 : 2
        ((year - seed_day.year) * 2) + (semi - seed_semi)
      end
    end

    def shift_by(duration, sign)
      if duration.is_a?(ActiveSupport::Duration)
        if (duration.parts.keys - %i[years months]).empty?
          months = (duration.parts[:years].to_i * 12) + duration.parts[:months].to_i
          if (months % 6).zero?
            return self.class.new(custom_seed_day, year: year, semi: semi + (sign * (months / 6)))
          end
        end
        shifted_date = sign.positive? ? first_day + duration : first_day - duration
        self.class.including(shifted_date, seed_day: custom_seed_day)
      elsif duration.is_a?(Integer)
        self.class.new(custom_seed_day, year: year, semi: semi + (sign * duration))
      else
        offset = (duration * 6).months
        shifted_date = sign.positive? ? first_day + offset : first_day - offset
        self.class.including(shifted_date, seed_day: custom_seed_day)
      end
    end
  end
end
