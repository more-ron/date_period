# frozen_string_literal: true

require "spec_helper"

RSpec.describe DatePeriod::BiWeek do
  let(:prev_bi_week) { described_class.new(year: 1982, bi_week: 3) }
  subject(:bi_week) { described_class.new(year: 1982, bi_week: 4) }
  let(:next_bi_week) { described_class.new(year: 1982, bi_week: 5) }

  describe ".including" do
    it { expect(described_class.including("1982-02-14")).to eq(prev_bi_week) }
    it { expect(described_class.including("1982-02-15")).to eq(bi_week) }
    it { expect(described_class.including("1982-03-01")).to eq(next_bi_week) }
  end

  describe ".current" do
    it { expect(described_class.current).to include(Date.current) }
  end

  describe ".load" do
    it { expect(described_class.load('{"year":1982,"bi_week":4}')).to eq(bi_week) }
  end

  describe ".dump" do
    it { expect(described_class.dump(bi_week)).to eq('{"year":1982,"bi_week":4}') }
  end

  describe "#first_day" do
    it { expect(bi_week.first_day).to eq("1982-02-15".to_date) }
  end

  describe "#last_day" do
    it { expect(bi_week.last_day).to eq("1982-02-28".to_date) }

    it "caps 53-week ISO years at week 53 Sunday" do
      bw27 = described_class.new(year: 2020, bi_week: 27)
      expect(bw27.first_day).to eq("2020-12-28".to_date)
      expect(bw27.last_day).to eq("2021-01-03".to_date)
    end
  end

  describe "#date_period" do
    it { expect(bi_week.date_period).to eq("1982-02-15".to_date.."1982-02-28".to_date) }
  end

  describe "#first_moment" do
    it { expect(bi_week.first_moment).to eq("1982-02-15".to_date.beginning_of_day) }
  end

  describe "#last_moment" do
    it { expect(bi_week.last_moment).to eq("1982-02-28".to_date.end_of_day) }
  end

  describe "#time_period" do
    it { expect(bi_week.time_period.begin).to eq(Time.use_zone(Time.zone) { "1982-02-15".to_date.beginning_of_day }) }
    it { expect(bi_week.time_period.end).to eq(Time.use_zone(Time.zone) { "1982-02-28".to_date.end_of_day }) }
  end

  describe "#prev" do
    it { expect(bi_week.prev).to eq(prev_bi_week) }
    it { expect(described_class.new(year: 2021, bi_week: 1).prev).to eq(described_class.new(year: 2020, bi_week: 27)) }
  end

  describe "#next" do
    it { expect(bi_week.next).to eq(next_bi_week) }
    it { expect(described_class.new(year: 2020, bi_week: 27).next).to eq(described_class.new(year: 2021, bi_week: 1)) }
  end

  describe "#include?" do
    it { expect(bi_week).to include("1982-02-20".to_date) }
    it { expect(bi_week).not_to include("1982-02-14".to_date) }
  end

  describe "#to_date" do
    it { expect(bi_week.to_date).to eq("1982-02-15".to_date) }
  end

  describe "#inspect" do
    it { expect(bi_week.inspect).to eq("1982-BW04") }
  end

  describe "rangeability" do
    it { expect((prev_bi_week..next_bi_week).to_a).to eq([prev_bi_week, bi_week, next_bi_week]) }
  end

  describe "comparability" do
    it { expect(bi_week).to eq(described_class.new(year: 1982, bi_week: 4)) }
    it { expect(prev_bi_week).to be < bi_week }
    it { expect(next_bi_week).to be > bi_week }
  end

  describe "computability" do
    it { expect(bi_week + 2.weeks).to eq(next_bi_week) }
    it { expect(bi_week + 1).to eq(next_bi_week) }
    it { expect(bi_week - 2.weeks).to eq(prev_bi_week) }
    it { expect(bi_week - 1).to eq(prev_bi_week) }
  end

  describe "groupability" do
    let(:item_1) { double(:item, id: 1, period: described_class.new(year: 1982, bi_week: 3)) }
    let(:item_2) { double(:item, id: 2, period: described_class.new(year: 1982, bi_week: 4)) }
    let(:item_3) { double(:item, id: 3, period: described_class.new(year: 1982, bi_week: 4)) }
    let(:item_4) { double(:item, id: 4, period: described_class.new(year: 1982, bi_week: 5)) }

    let(:collection) { [item_1, item_2, item_3, item_4] }

    example do
      groups = collection.group_by(&:period)
      expect(groups[described_class.new(year: 1982, bi_week: 4)]).to eq([item_2, item_3])
    end
  end

  context "with a custom seed_day" do
    let(:seed_day) { "2026-01-08".to_date }
    let(:period) { described_class.new(seed_day) }
    let(:next_period) { described_class.new(seed_day, year: 2026, bi_week: 2) }
    let(:prev_period) { period.prev }

    it "computes boundaries, navigation, inclusion, equality, and serialization" do
      expect(period.date_period).to eq("2026-01-08".to_date.."2026-01-21".to_date)
      expect(next_period.date_period).to eq("2026-01-22".to_date.."2026-02-04".to_date)
      expect(prev_period.date_period).to eq("2025-12-25".to_date.."2026-01-07".to_date)
      expect(period.next).to eq(next_period)
      expect(period + 1).to eq(next_period)
      expect(period + 2.weeks).to eq(next_period)
      expect(period - 1).to eq(prev_period)
      expect(period - 2.weeks).to eq(prev_period)
      expect((prev_period..next_period).to_a).to eq([prev_period, period, next_period])

      expect(period).to include("2026-01-21".to_date)
      expect(period).not_to include("2026-01-07".to_date)
      expect(described_class.including("2026-01-07", seed_day: seed_day)).to eq(prev_period)
      expect(described_class.including("2026-01-21", seed_day: seed_day)).to eq(period)
      expect(described_class.including("2026-01-22", seed_day: seed_day)).to eq(next_period)

      standard = described_class.new(year: 2026, bi_week: 1)
      expect(period).not_to eq(standard)
      expect(period).not_to eql(standard)
      expect(period.inspect).to eq("Jan 8, 2026..Jan 21, 2026")

      loaded = described_class.load(described_class.dump(next_period))
      expect(loaded).to eq(next_period)
      expect(loaded.seed_day).to eq(seed_day)
    end
  end
end
