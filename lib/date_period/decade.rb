# frozen_string_literal: true

require "date_period/period"

module DatePeriod
  class Decade
    include Period

    class << self
      def including(datish, seed_day: nil)
        date = datish.to_date
        candidate = new(seed_day, decade: (date.year / 10) * 10)
        candidate = candidate.prev while date < candidate.first_day
        candidate = candidate.next while date > candidate.last_day
        candidate
      end

      def load(serialized_decade)
        data = JSON.parse(serialized_decade)
        new(data["seed_day"], decade: data["decade"])
      end

      def dump(period)
        data = { "decade" => period.decade }
        data["seed_day"] = period.seed_day.iso8601 unless period.standard_seed?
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
      self.class.new(custom_seed_day, decade: decade + 10)
    end
    alias next succ

    def prev
      self.class.new(custom_seed_day, decade: decade - 10)
    end

    def first_day
      @first_day ||= @seed_day + (periods_since_seed * 10).years
    end

    def last_day
      @last_day ||= (@seed_day + ((periods_since_seed + 1) * 10).years) - 1.day
    end

    def standard_seed?
      (seed_day.year % 10).zero? && seed_day.month == 1 && seed_day.day == 1
    end

    private

    def standard_inspect
      "#{decade}s"
    end

    def periods_since_seed
      @periods_since_seed ||= (decade - ((seed_day.year / 10) * 10)) / 10
    end

    def shift_by(duration, sign)
      if duration.is_a?(ActiveSupport::Duration)
        if duration.parts.keys == [:years] && (duration.parts[:years].to_i % 10).zero?
          return self.class.new(custom_seed_day, decade: decade + (sign * duration.parts[:years].to_i))
        end
        shifted_date = sign.positive? ? first_day + duration : first_day - duration
        self.class.including(shifted_date, seed_day: custom_seed_day)
      elsif duration.is_a?(Integer)
        self.class.new(custom_seed_day, decade: decade + (sign * duration * 10))
      else
        offset = (duration * 10).years
        shifted_date = sign.positive? ? first_day + offset : first_day - offset
        self.class.including(shifted_date, seed_day: custom_seed_day)
      end
    end
  end
end
