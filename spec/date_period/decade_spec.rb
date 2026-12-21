require 'spec_helper'

describe DatePeriod::Decade do

  subject(:prev_decade) { described_class.new(decade: 1970) }
  subject(:decade) { described_class.new(decade: 1980) }
  subject(:next_decade) { described_class.new(decade: 1990) }

  describe '.including' do
    it { expect(described_class.including "1979-12-31").to eq prev_decade }
    it { expect(described_class.including "1982-02-15").to eq decade }
    it { expect(described_class.including "1990-01-01").to eq next_decade }
  end

  describe '.current' do
    it { expect(described_class.current).to include Date.current }
  end

  describe '.load' do
    it { expect(described_class.load '{"decade":1980}').to eq decade }
  end

  describe '.dump' do
    it { expect(described_class.dump decade).to eq '{"decade":1980}' }
  end

  describe '#initialize' do
    it 'normalizes years within a decade to the decade start year' do
      expect(described_class.new(decade: 1982)).to eq decade
    end
  end

  describe '#first_day' do
    it { expect(decade.first_day).to eq "1980-01-01".to_date }
  end

  describe '#last_day' do
    it { expect(decade.last_day).to eq "1989-12-31".to_date }
  end

  describe '#date_period' do
    it { expect(decade.date_period).to eq ("1980-01-01".to_date .. "1989-12-31".to_date) }
  end

  describe '#first_moment' do
    it { expect(decade.first_moment).to eq "1980-01-01".to_date.beginning_of_day }
  end

  describe '#last_moment' do
    it { expect(decade.last_moment).to eq "1989-12-31".to_date.end_of_day }
  end

  describe '#time_period' do
    it { expect(decade.time_period.begin).to eq (Time.use_zone(Time.zone) { "1980-01-01".to_date.beginning_of_day }) }
    it { expect(decade.time_period.end).to eq (Time.use_zone(Time.zone) { "1989-12-31".to_date.end_of_day }) }
  end

  describe '#prev' do
    it { expect(decade.prev).to eq prev_decade }
  end

  describe '#next' do
    it { expect(decade.next).to eq next_decade }
  end

  describe '#include?' do
    it { expect(decade).to include "1982-02-15".to_date }
    it { expect(decade).not_to include "1990-01-01".to_date }
  end

  describe '#to_date' do
    it { expect(decade.to_date).to eq "1980-01-01".to_date }
  end

  describe '#inspect' do
    it { expect(decade.inspect).to eq "1980s" }
  end

  describe 'rangeability' do
    it { expect((prev_decade .. next_decade).to_a).to eq [prev_decade, decade, next_decade] }
  end

  describe 'comparability' do
    it { expect(decade).to eq described_class.new(decade: 1980) }
    it { expect(prev_decade).to be < decade }
    it { expect(next_decade).to be > decade }
  end

  describe 'computability' do
    it { expect(decade + 10.years).to eq next_decade }
    it { expect(decade + 1).to eq next_decade }
    it { expect(decade - 10.years).to eq prev_decade }
    it { expect(decade - 1).to eq prev_decade }
  end

  describe 'groupability' do
    let(:item_1) { double(:item, id: 1, period: described_class.new(decade: 1970)) }
    let(:item_2) { double(:item, id: 2, period: described_class.new(decade: 1980)) }
    let(:item_3) { double(:item, id: 3, period: described_class.new(decade: 1980)) }
    let(:item_4) { double(:item, id: 4, period: described_class.new(decade: 1990)) }

    let(:collection) { [item_1, item_2, item_3, item_4] }

    example do
      groups = collection.group_by(&:period)
      expect(groups[described_class.new(decade: 1980)]).to eq [item_2, item_3]
    end
  end

end
