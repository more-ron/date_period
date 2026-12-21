require 'spec_helper'

describe DatePeriod::Century do

  subject(:prev_century) { described_class.new(century: 19) }
  subject(:century) { described_class.new(century: 20) }
  subject(:next_century) { described_class.new(century: 21) }

  describe '.including' do
    it { expect(described_class.including "1900-12-31").to eq prev_century }
    it { expect(described_class.including "1901-01-01").to eq century }
    it { expect(described_class.including "2000-12-31").to eq century }
    it { expect(described_class.including "2001-01-01").to eq next_century }
  end

  describe '.current' do
    it { expect(described_class.current).to include Date.current }
  end

  describe '.load' do
    it { expect(described_class.load '{"century":20}').to eq century }
  end

  describe '.dump' do
    it { expect(described_class.dump century).to eq '{"century":20}' }
  end

  describe '#first_day' do
    it { expect(century.first_day).to eq "1901-01-01".to_date }
  end

  describe '#last_day' do
    it { expect(century.last_day).to eq "2000-12-31".to_date }
  end

  describe '#date_period' do
    it { expect(century.date_period).to eq ("1901-01-01".to_date .. "2000-12-31".to_date) }
  end

  describe '#first_moment' do
    it { expect(century.first_moment).to eq "1901-01-01".to_date.beginning_of_day }
  end

  describe '#last_moment' do
    it { expect(century.last_moment).to eq "2000-12-31".to_date.end_of_day }
  end

  describe '#time_period' do
    it { expect(century.time_period.begin).to eq (Time.use_zone(Time.zone) { "1901-01-01".to_date.beginning_of_day }) }
    it { expect(century.time_period.end).to eq (Time.use_zone(Time.zone) { "2000-12-31".to_date.end_of_day }) }
  end

  describe '#prev' do
    it { expect(century.prev).to eq prev_century }
  end

  describe '#next' do
    it { expect(century.next).to eq next_century }
  end

  describe '#include?' do
    it { expect(century).to include "1982-02-15".to_date }
    it { expect(century).not_to include "2001-01-01".to_date }
  end

  describe '#to_date' do
    it { expect(century.to_date).to eq "1901-01-01".to_date }
  end

  describe '#inspect' do
    it { expect(century.inspect).to eq "20th century" }
  end

  describe 'rangeability' do
    it { expect((prev_century .. next_century).to_a).to eq [prev_century, century, next_century] }
  end

  describe 'comparability' do
    it { expect(century).to eq described_class.new(century: 20) }
    it { expect(prev_century).to be < century }
    it { expect(next_century).to be > century }
  end

  describe 'computability' do
    it { expect(century + 100.years).to eq next_century }
    it { expect(century + 1).to eq next_century }
    it { expect(century - 100.years).to eq prev_century }
    it { expect(century - 1).to eq prev_century }
  end

  describe 'groupability' do
    let(:item_1) { double(:item, id: 1, period: described_class.new(century: 19)) }
    let(:item_2) { double(:item, id: 2, period: described_class.new(century: 20)) }
    let(:item_3) { double(:item, id: 3, period: described_class.new(century: 20)) }
    let(:item_4) { double(:item, id: 4, period: described_class.new(century: 21)) }

    let(:collection) { [item_1, item_2, item_3, item_4] }

    example do
      groups = collection.group_by(&:period)
      expect(groups[described_class.new(century: 20)]).to eq [item_2, item_3]
    end
  end

end
