# frozen_string_literal: true

require "spec_helper"

RSpec.describe DatePeriod::Millenium do
  let(:prev_millenium) { described_class.new(millenium: 1) }
  subject(:millenium) { described_class.new(millenium: 2) }
  let(:next_millenium) { described_class.new(millenium: 3) }

  describe ".including" do
    it { expect(described_class.including("1000-12-31")).to eq(prev_millenium) }
    it { expect(described_class.including("1001-01-01")).to eq(millenium) }
    it { expect(described_class.including("2000-12-31")).to eq(millenium) }
    it { expect(described_class.including("2001-01-01")).to eq(next_millenium) }
  end

  describe ".current" do
    it { expect(described_class.current).to include(Date.current) }
  end

  describe ".load" do
    it { expect(described_class.load('{"millenium":2}')).to eq(millenium) }
  end

  describe ".dump" do
    it { expect(described_class.dump(millenium)).to eq('{"millenium":2}') }
  end

  describe "#first_day" do
    it { expect(millenium.first_day).to eq("1001-01-01".to_date) }
  end

  describe "#last_day" do
    it { expect(millenium.last_day).to eq("2000-12-31".to_date) }
  end

  describe "#date_period" do
    it { expect(millenium.date_period).to eq("1001-01-01".to_date.."2000-12-31".to_date) }
  end

  describe "#first_moment" do
    it { expect(millenium.first_moment).to eq("1001-01-01".to_date.beginning_of_day) }
  end

  describe "#last_moment" do
    it { expect(millenium.last_moment).to eq("2000-12-31".to_date.end_of_day) }
  end

  describe "#time_period" do
    it { expect(millenium.time_period.begin).to eq(Time.use_zone(Time.zone) { "1001-01-01".to_date.beginning_of_day }) }
    it { expect(millenium.time_period.end).to eq(Time.use_zone(Time.zone) { "2000-12-31".to_date.end_of_day }) }
  end

  describe "#prev" do
    it { expect(millenium.prev).to eq(prev_millenium) }
  end

  describe "#next" do
    it { expect(millenium.next).to eq(next_millenium) }
  end

  describe "#include?" do
    it { expect(millenium).to include("1982-02-15".to_date) }
    it { expect(millenium).not_to include("2001-01-01".to_date) }
  end

  describe "#to_date" do
    it { expect(millenium.to_date).to eq("1001-01-01".to_date) }
  end

  describe "#inspect" do
    it { expect(millenium.inspect).to eq("2nd millenium") }
  end

  describe "rangeability" do
    it { expect((prev_millenium..next_millenium).to_a).to eq([prev_millenium, millenium, next_millenium]) }
  end

  describe "comparability" do
    it { expect(millenium).to eq(described_class.new(millenium: 2)) }
    it { expect(prev_millenium).to be < millenium }
    it { expect(next_millenium).to be > millenium }
  end

  describe "computability" do
    it { expect(millenium + 1000.years).to eq(next_millenium) }
    it { expect(millenium + 1).to eq(next_millenium) }
    it { expect(millenium - 1000.years).to eq(prev_millenium) }
    it { expect(millenium - 1).to eq(prev_millenium) }
  end

  describe "groupability" do
    let(:item_1) { double(:item, id: 1, period: described_class.new(millenium: 1)) }
    let(:item_2) { double(:item, id: 2, period: described_class.new(millenium: 2)) }
    let(:item_3) { double(:item, id: 3, period: described_class.new(millenium: 2)) }
    let(:item_4) { double(:item, id: 4, period: described_class.new(millenium: 3)) }

    let(:collection) { [item_1, item_2, item_3, item_4] }

    example do
      groups = collection.group_by(&:period)
      expect(groups[described_class.new(millenium: 2)]).to eq([item_2, item_3])
    end
  end

  context "with a custom seed_day" do
    let(:seed_day) { "1500-06-15".to_date }
    let(:period) { described_class.new(seed_day) }
    let(:next_period) { described_class.new(seed_day, millenium: 3) }
    let(:prev_period) { described_class.new(seed_day, millenium: 1) }

    it "computes boundaries, navigation, inclusion, equality, and serialization" do
      expect(period.date_period).to eq("1500-06-15".to_date.."2500-06-14".to_date)
      expect(next_period.date_period).to eq("2500-06-15".to_date.."3500-06-14".to_date)
      expect(prev_period.date_period).to eq("0500-06-15".to_date.."1500-06-14".to_date)

      expect(period.next).to eq(next_period)
      expect(period.prev).to eq(prev_period)
      expect(period + 1).to eq(next_period)
      expect(period + 1000.years).to eq(next_period)
      expect(period - 1).to eq(prev_period)
      expect(period - 1000.years).to eq(prev_period)
      expect((prev_period..next_period).to_a).to eq([prev_period, period, next_period])

      expect(described_class.including("1500-06-14", seed_day: seed_day)).to eq(prev_period)
      expect(described_class.including("2500-06-14", seed_day: seed_day)).to eq(period)
      expect(described_class.including("2500-06-15", seed_day: seed_day)).to eq(next_period)

      standard = described_class.new(millenium: 2)
      expect(period).not_to eq(standard)
      expect(period).not_to eql(standard)
      expect(period.inspect).to eq("Jun 15, 1500..Jun 14, 2500")

      loaded = described_class.load(described_class.dump(next_period))
      expect(loaded).to eq(next_period)
      expect(loaded.seed_day).to eq(seed_day)
    end
  end
end
