# frozen_string_literal: true

require "spec_helper"

RSpec.describe DatePeriod::Semi do
  let(:prev_semi) { described_class.new(year: 1981, semi: 2) }
  subject(:semi) { described_class.new(year: 1982, semi: 1) }
  let(:next_semi) { described_class.new(year: 1982, semi: 2) }

  describe ".including" do
    it { expect(described_class.including("1981-12-31")).to eq(prev_semi) }
    it { expect(described_class.including("1982-02-15")).to eq(semi) }
    it { expect(described_class.including("1982-07-01")).to eq(next_semi) }
  end

  describe ".current" do
    it { expect(described_class.current).to include(Date.current) }
  end

  describe ".load" do
    it { expect(described_class.load('{"year":1982,"semi":1}')).to eq(semi) }
  end

  describe ".dump" do
    it { expect(described_class.dump(semi)).to eq('{"year":1982,"semi":1}') }
  end

  describe "#first_day" do
    it { expect(semi.first_day).to eq("1982-01-01".to_date) }
    it { expect(next_semi.first_day).to eq("1982-07-01".to_date) }
  end

  describe "#last_day" do
    it { expect(semi.last_day).to eq("1982-06-30".to_date) }
    it { expect(next_semi.last_day).to eq("1982-12-31".to_date) }
  end

  describe "#date_period" do
    it { expect(semi.date_period).to eq("1982-01-01".to_date.."1982-06-30".to_date) }
  end

  describe "#first_moment" do
    it { expect(semi.first_moment).to eq("1982-01-01".to_date.beginning_of_day) }
  end

  describe "#last_moment" do
    it { expect(semi.last_moment).to eq("1982-06-30".to_date.end_of_day) }
  end

  describe "#time_period" do
    it { expect(semi.time_period.begin).to eq(Time.use_zone(Time.zone) { "1982-01-01".to_date.beginning_of_day }) }
    it { expect(semi.time_period.end).to eq(Time.use_zone(Time.zone) { "1982-06-30".to_date.end_of_day }) }
  end

  describe "#prev" do
    it { expect(semi.prev).to eq(prev_semi) }
  end

  describe "#next" do
    it { expect(semi.next).to eq(next_semi) }
    it { expect(next_semi.next).to eq(described_class.new(year: 1983, semi: 1)) }
  end

  describe "#include?" do
    it { expect(semi).to include("1982-06-30".to_date) }
    it { expect(semi).not_to include("1982-07-01".to_date) }
  end

  describe "#to_date" do
    it { expect(semi.to_date).to eq("1982-01-01".to_date) }
  end

  describe "#inspect" do
    it { expect(semi.inspect).to eq("S1 1982") }
  end

  describe "rangeability" do
    it { expect((prev_semi..next_semi).to_a).to eq([prev_semi, semi, next_semi]) }
  end

  describe "comparability" do
    it { expect(semi).to eq(described_class.new(year: 1982, semi: 1)) }
    it { expect(prev_semi).to be < semi }
    it { expect(next_semi).to be > semi }
  end

  describe "computability" do
    it { expect(semi + 6.months).to eq(next_semi) }
    it { expect(semi + 1).to eq(next_semi) }
    it { expect(semi - 6.months).to eq(prev_semi) }
    it { expect(semi - 1).to eq(prev_semi) }
  end

  describe "groupability" do
    let(:item_1) { double(:item, id: 1, period: described_class.new(year: 1981, semi: 2)) }
    let(:item_2) { double(:item, id: 2, period: described_class.new(year: 1982, semi: 1)) }
    let(:item_3) { double(:item, id: 3, period: described_class.new(year: 1982, semi: 1)) }
    let(:item_4) { double(:item, id: 4, period: described_class.new(year: 1982, semi: 2)) }

    let(:collection) { [item_1, item_2, item_3, item_4] }

    example do
      groups = collection.group_by(&:period)
      expect(groups[described_class.new(year: 1982, semi: 1)]).to eq([item_2, item_3])
    end
  end

  context "with a custom seed_day" do
    let(:seed_day) { "2026-03-15".to_date }
    let(:s1) { described_class.new(seed_day) }
    let(:s2) { described_class.new(seed_day, year: 2026, semi: 2) }
    let(:s2_prev) { described_class.new(seed_day, year: 2025, semi: 2) }

    it "computes boundaries, navigation, inclusion, equality, and serialization" do
      expect(s1.date_period).to eq("2026-03-15".to_date.."2026-09-14".to_date)
      expect(s2.date_period).to eq("2026-09-15".to_date.."2027-03-14".to_date)
      expect(s2_prev.date_period).to eq("2025-09-15".to_date.."2026-03-14".to_date)

      expect(s1.next).to eq(s2)
      expect(s1.prev).to eq(s2_prev)
      expect(s1 + 1).to eq(s2)
      expect(s1 + 6.months).to eq(s2)
      expect(s1 - 1).to eq(s2_prev)
      expect(s1 - 6.months).to eq(s2_prev)
      expect((s2_prev..s2).to_a).to eq([s2_prev, s1, s2])

      expect(described_class.including("2026-03-14", seed_day: seed_day)).to eq(s2_prev)
      expect(described_class.including("2026-09-14", seed_day: seed_day)).to eq(s1)
      expect(described_class.including("2026-09-15", seed_day: seed_day)).to eq(s2)

      standard = described_class.new(year: 2026, semi: 1)
      expect(s1).not_to eq(standard)
      expect(s1).not_to eql(standard)
      expect(s1.inspect).to eq("Mar 15, 2026..Sep 14, 2026")

      loaded = described_class.load(described_class.dump(s2))
      expect(loaded).to eq(s2)
      expect(loaded.seed_day).to eq(seed_day)
    end
  end
end
