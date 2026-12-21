# frozen_string_literal: true

require "spec_helper"

RSpec.describe DatePeriod::Year do
  let(:prev_year) { described_class.new(year: 1981) }
  subject(:year) { described_class.new(year: 1982) }
  let(:next_year) { described_class.new(year: 1983) }

  describe ".including" do
    it { expect(described_class.including("1981-12-31")).to eq(prev_year) }
    it { expect(described_class.including("1982-02-15")).to eq(year) }
    it { expect(described_class.including("1983-01-01")).to eq(next_year) }
  end

  describe ".current" do
    it { expect(described_class.current).to include(Date.current) }
  end

  describe ".load" do
    it { expect(described_class.load('{"year":1982}')).to eq(year) }
  end

  describe ".dump" do
    it { expect(described_class.dump(year)).to eq('{"year":1982}') }
  end

  describe "#first_day" do
    it { expect(year.first_day).to eq("1982-01-01".to_date) }
  end

  describe "#last_day" do
    it { expect(year.last_day).to eq("1982-12-31".to_date) }
  end

  describe "#date_period" do
    it { expect(year.date_period).to eq("1982-01-01".to_date.."1982-12-31".to_date) }
  end

  describe "#first_moment" do
    it { expect(year.first_moment).to eq("1982-01-01".to_date.beginning_of_day) }
  end

  describe "#last_moment" do
    it { expect(year.last_moment).to eq("1982-12-31".to_date.end_of_day) }
  end

  describe "#time_period" do
    it { expect(year.time_period.begin).to eq(Time.use_zone(Time.zone) { "1982-01-01".to_date.beginning_of_day }) }
    it { expect(year.time_period.end).to eq(Time.use_zone(Time.zone) { "1982-12-31".to_date.end_of_day }) }
  end

  describe "#prev" do
    it { expect(year.prev).to eq(prev_year) }
  end

  describe "#next" do
    it { expect(year.next).to eq(next_year) }
  end

  describe "#include?" do
    it { expect(year).to include("1982-02-15".to_date) }
    it { expect(year).not_to include("1981-12-31".to_date) }
  end

  describe "#to_date" do
    it { expect(year.to_date).to eq("1982-01-01".to_date) }
  end

  describe "#inspect" do
    it { expect(year.inspect).to eq("1982") }
  end

  describe "rangeability" do
    it { expect((prev_year..next_year).to_a).to eq([prev_year, year, next_year]) }
  end

  describe "comparability" do
    it { expect(year).to eq(described_class.new(year: 1982)) }
    it { expect(prev_year).to be < year }
    it { expect(next_year).to be > year }
  end

  describe "computability" do
    it { expect(year + 1.year).to eq(next_year) }
    it { expect(year + 1).to eq(next_year) }
    it { expect(year - 1.year).to eq(prev_year) }
    it { expect(year - 1).to eq(prev_year) }
  end

  describe "groupability" do
    let(:item_1) { double(:item, id: 1, period: described_class.new(year: 1981)) }
    let(:item_2) { double(:item, id: 2, period: described_class.new(year: 1982)) }
    let(:item_3) { double(:item, id: 3, period: described_class.new(year: 1982)) }
    let(:item_4) { double(:item, id: 4, period: described_class.new(year: 1983)) }

    let(:collection) { [item_1, item_2, item_3, item_4] }

    example do
      groups = collection.group_by(&:period)
      expect(groups[described_class.new(year: 1982)]).to eq([item_2, item_3])
    end
  end

  context "with a custom seed_day" do
    let(:seed_day) { "2026-04-01".to_date }
    let(:fy2026) { described_class.new(seed_day) }
    let(:fy2027) { described_class.new(seed_day, year: 2027) }
    let(:fy2025) { described_class.new(seed_day, year: 2025) }

    it "computes boundaries, navigation, inclusion, equality, and serialization" do
      expect(fy2026.date_period).to eq("2026-04-01".to_date.."2027-03-31".to_date)
      expect(fy2027.date_period).to eq("2027-04-01".to_date.."2028-03-31".to_date)
      expect(fy2025.date_period).to eq("2025-04-01".to_date.."2026-03-31".to_date)

      expect(fy2026.next).to eq(fy2027)
      expect(fy2026.prev).to eq(fy2025)
      expect(fy2026 + 1).to eq(fy2027)
      expect(fy2026 + 1.year).to eq(fy2027)
      expect(fy2026 - 1).to eq(fy2025)
      expect(fy2026 - 1.year).to eq(fy2025)
      expect((fy2025..fy2027).to_a).to eq([fy2025, fy2026, fy2027])

      expect(described_class.including("2026-03-31", seed_day: seed_day)).to eq(fy2025)
      expect(described_class.including("2026-04-01", seed_day: seed_day)).to eq(fy2026)
      expect(described_class.including("2027-03-31", seed_day: seed_day)).to eq(fy2026)
      expect(described_class.including("2027-04-01", seed_day: seed_day)).to eq(fy2027)

      standard = described_class.new(year: 2026)
      expect(fy2026).not_to eq(standard)
      expect(fy2026).not_to eql(standard)
      expect(fy2026.inspect).to eq("Apr 1, 2026..Mar 31, 2027")

      loaded = described_class.load(described_class.dump(fy2027))
      expect(loaded).to eq(fy2027)
      expect(loaded.seed_day).to eq(seed_day)
    end

    it "stays contiguous across leap day seed_day (Feb 29)" do
      y2024 = described_class.new("2024-02-29")
      y2025 = y2024.next
      y2028 = y2024 + 4.years
      expect(y2024.date_period).to eq("2024-02-29".to_date.."2025-02-27".to_date)
      expect(y2025.date_period).to eq("2025-02-28".to_date.."2026-02-27".to_date)
      expect(y2028.first_day).to eq("2028-02-29".to_date)
    end
  end
end
