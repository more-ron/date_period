# frozen_string_literal: true

require "date_period/period"

module DatePeriod
  class Century
    include Period

    class << self
      def including(datish, seed_day: nil)
        date = datish.to_date
        candidate = new(seed_day, century: ((date.year - 1) / 100) + 1)
        candidate = candidate.prev while date < candidate.first_day
        candidate = candidate.next while date > candidate.last_day
        candidate
      end

      def load(serialized_century)
        data = JSON.parse(serialized_century)
        new(data["seed_day"], century: data["century"])
      end

      def dump(period)
        data = { "century" => period.century }
        data["seed_day"] = period.seed_day.iso8601 unless period.standard_seed?
        JSON.dump(data)
      end
    end

    attr_reader :century, :seed_day

    def initialize(seed_day = nil, century: nil)
      seed = seed_day.present? ? seed_day.to_date : nil
      @century = century || (((seed&.year || Date.current.year) - 1) / 100) + 1
      @seed_day = seed || Date.new(((@century - 1) * 100) + 1, 1, 1)
    end

    def succ
      self.class.new(custom_seed_day, century: century + 1)
    end
    alias next succ

    def prev
      self.class.new(custom_seed_day, century: century - 1)
    end

    def first_day
      @first_day ||= @seed_day + (periods_since_seed * 100).years
    end

    def last_day
      @last_day ||= (@seed_day + ((periods_since_seed + 1) * 100).years) - 1.day
    end

    def standard_seed?
      ((seed_day.year - 1) % 100).zero? && seed_day.month == 1 && seed_day.day == 1
    end

    private

    def standard_inspect
      "#{century.ordinalize} century"
    end

    def periods_since_seed
      @periods_since_seed ||= century - (((seed_day.year - 1) / 100) + 1)
    end

    def shift_by(duration, sign)
      if duration.is_a?(ActiveSupport::Duration)
        if duration.parts.keys == [:years] && (duration.parts[:years].to_i % 100).zero?
          return self.class.new(custom_seed_day, century: century + (sign * (duration.parts[:years].to_i / 100)))
        end
        shifted_date = sign.positive? ? first_day + duration : first_day - duration
        self.class.including(shifted_date, seed_day: custom_seed_day)
      elsif duration.is_a?(Integer)
        self.class.new(custom_seed_day, century: century + (sign * duration))
      else
        offset = (duration * 100).years
        shifted_date = sign.positive? ? first_day + offset : first_day - offset
        self.class.including(shifted_date, seed_day: custom_seed_day)
      end
    end
  end
end
