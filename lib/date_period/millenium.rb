# frozen_string_literal: true

require "date_period/period"

module DatePeriod
  class Millenium
    include Period

    class << self
      def including(datish, seed_day: nil)
        date = datish.to_date
        candidate = new(seed_day, millenium: ((date.year - 1) / 1000) + 1)
        candidate = candidate.prev while date < candidate.first_day
        candidate = candidate.next while date > candidate.last_day
        candidate
      end

      def load(serialized_millenium)
        data = JSON.parse(serialized_millenium)
        new(data["seed_day"], millenium: data["millenium"])
      end

      def dump(period)
        data = { "millenium" => period.millenium }
        data["seed_day"] = period.seed_day.iso8601 unless period.standard_seed?
        JSON.dump(data)
      end
    end

    attr_reader :millenium, :seed_day

    def initialize(seed_day = nil, millenium: nil)
      seed = seed_day.present? ? seed_day.to_date : nil
      @millenium = millenium || (((seed&.year || Date.current.year) - 1) / 1000) + 1
      @seed_day = seed || Date.new(((@millenium - 1) * 1000) + 1, 1, 1)
    end

    def succ
      self.class.new(custom_seed_day, millenium: millenium + 1)
    end
    alias next succ

    def prev
      self.class.new(custom_seed_day, millenium: millenium - 1)
    end

    def first_day
      @first_day ||= @seed_day + (periods_since_seed * 1000).years
    end

    def last_day
      @last_day ||= (@seed_day + ((periods_since_seed + 1) * 1000).years) - 1.day
    end

    def standard_seed?
      ((seed_day.year - 1) % 1000).zero? && seed_day.month == 1 && seed_day.day == 1
    end

    private

    def standard_inspect
      "#{millenium.ordinalize} millenium"
    end

    def periods_since_seed
      @periods_since_seed ||= millenium - (((seed_day.year - 1) / 1000) + 1)
    end

    def shift_by(duration, sign)
      if duration.is_a?(ActiveSupport::Duration)
        if duration.parts.keys == [:years] && (duration.parts[:years].to_i % 1000).zero?
          return self.class.new(custom_seed_day, millenium: millenium + (sign * (duration.parts[:years].to_i / 1000)))
        end
        shifted_date = sign.positive? ? first_day + duration : first_day - duration
        self.class.including(shifted_date, seed_day: custom_seed_day)
      elsif duration.is_a?(Integer)
        self.class.new(custom_seed_day, millenium: millenium + (sign * duration))
      else
        offset = (duration * 1000).years
        shifted_date = sign.positive? ? first_day + offset : first_day - offset
        self.class.including(shifted_date, seed_day: custom_seed_day)
      end
    end
  end
end
