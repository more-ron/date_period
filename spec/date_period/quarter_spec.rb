require 'spec_helper'

describe DatePeriod::Quarter do

  subject(:prev_quarter) { described_class.new(year: 1982, quarter: 1) }
  subject(:quarter) { described_class.new(year: 1982, quarter: 2) }
  subject(:next_quarter) { described_class.new(year: 1982, quarter: 3) }

  describe '.including' do
    it { expect(described_class.including "1982-03-31").to eq prev_quarter }
    it { expect(described_class.including "1982-05-15").to eq quarter }
    it { expect(described_class.including "1982-07-01").to eq next_quarter }
  end

  describe '.current' do
    it { expect(described_class.current).to include Date.current }
  end

  describe '.load' do
    it { expect(described_class.load '{"year":1982,"quarter":2}').to eq quarter }
  end

  describe '.dump' do
    it { expect(described_class.dump quarter).to eq '{"year":1982,"quarter":2}' }
  end

  describe '#first_day' do
    it { expect(quarter.first_day).to eq "1982-04-01".to_date }
  end

  describe '#last_day' do
    it { expect(quarter.last_day).to eq "1982-06-30".to_date }
  end

  describe '#date_period' do
    it { expect(quarter.date_period).to eq ("1982-04-01".to_date .. "1982-06-30".to_date) }
  end

  describe '#first_moment' do
    it { expect(quarter.first_moment).to eq "1982-04-01".to_date.beginning_of_day }
  end

  describe '#last_moment' do
    it { expect(quarter.last_moment).to eq "1982-06-30".to_date.end_of_day }
  end

  describe '#time_period' do
    it { expect(quarter.time_period.begin).to eq (Time.use_zone(Time.zone) { "1982-04-01".to_date.beginning_of_day }) }
    it { expect(quarter.time_period.end).to eq (Time.use_zone(Time.zone) { "1982-06-30".to_date.end_of_day }) }
  end

  describe '#prev' do
    it { expect(quarter.prev).to eq prev_quarter }
    it { expect(described_class.new(year: 1982, quarter: 1).prev).to eq described_class.new(year: 1981, quarter: 4) }
  end

  describe '#next' do
    it { expect(quarter.next).to eq next_quarter }
    it { expect(described_class.new(year: 1982, quarter: 4).next).to eq described_class.new(year: 1983, quarter: 1) }
  end

  describe '#include?' do
    it { expect(quarter).to include "1982-05-15".to_date }
    it { expect(quarter).not_to include "1982-03-31".to_date }
  end

  describe '#to_date' do
    it { expect(quarter.to_date).to eq "1982-04-01".to_date }
  end

  describe '#inspect' do
    it { expect(quarter.inspect).to eq "Q2 1982" }
  end

  describe 'rangeability' do
    it { expect((prev_quarter .. next_quarter).to_a).to eq [prev_quarter, quarter, next_quarter] }
    it 'rolls over year boundaries' do
      q4 = described_class.new(year: 1982, quarter: 4)
      q1 = described_class.new(year: 1983, quarter: 1)
      expect((q4 .. q1).to_a).to eq [q4, q1]
    end
  end

  describe 'comparability' do
    it { expect(quarter).to eq described_class.new(year: 1982, quarter: 2) }
    it { expect(prev_quarter).to be < quarter }
    it { expect(next_quarter).to be > quarter }
  end

  describe 'computability' do
    it { expect(quarter + 3.months).to eq next_quarter }
    it { expect(quarter + 1).to eq next_quarter }
    it { expect(quarter - 3.months).to eq prev_quarter }
    it { expect(quarter - 1).to eq prev_quarter }
  end

  describe 'groupability' do
    let(:item_1) { double(:item, id: 1, period: described_class.new(year: 1982, quarter: 1)) }
    let(:item_2) { double(:item, id: 2, period: described_class.new(year: 1982, quarter: 2)) }
    let(:item_3) { double(:item, id: 3, period: described_class.new(year: 1982, quarter: 2)) }
    let(:item_4) { double(:item, id: 4, period: described_class.new(year: 1982, quarter: 3)) }

    let(:collection) { [item_1, item_2, item_3, item_4] }

    example do
      groups = collection.group_by(&:period)
      expect(groups[described_class.new(year: 1982, quarter: 2)]).to eq [item_2, item_3]
    end
  end

end
