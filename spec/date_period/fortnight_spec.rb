require 'spec_helper'

describe DatePeriod::Fortnight do

  subject(:prev_fortnight) { described_class.new(year: 1982, fortnight: 3) }
  subject(:fortnight) { described_class.new(year: 1982, fortnight: 4) }
  subject(:next_fortnight) { described_class.new(year: 1982, fortnight: 5) }

  it 'inherits from DatePeriod::BiWeek' do
    expect(described_class).to be < DatePeriod::BiWeek
  end

  describe '.including' do
    it { expect(described_class.including "1982-02-14").to eq prev_fortnight }
    it { expect(described_class.including "1982-02-15").to eq fortnight }
    it { expect(described_class.including "1982-03-01").to eq next_fortnight }
  end

  describe '.current' do
    it { expect(described_class.current).to include Date.current }
  end

  describe '.load' do
    it { expect(described_class.load '{"year":1982,"fortnight":4}').to eq fortnight }
  end

  describe '.dump' do
    it { expect(described_class.dump fortnight).to eq '{"year":1982,"fortnight":4}' }
  end

  describe '#first_day' do
    it { expect(fortnight.first_day).to eq "1982-02-15".to_date }
  end

  describe '#last_day' do
    it { expect(fortnight.last_day).to eq "1982-02-28".to_date }
  end

  describe '#date_period' do
    it { expect(fortnight.date_period).to eq ("1982-02-15".to_date .. "1982-02-28".to_date) }
  end

  describe '#first_moment' do
    it { expect(fortnight.first_moment).to eq "1982-02-15".to_date.beginning_of_day }
  end

  describe '#last_moment' do
    it { expect(fortnight.last_moment).to eq "1982-02-28".to_date.end_of_day }
  end

  describe '#time_period' do
    it { expect(fortnight.time_period.begin).to eq (Time.use_zone(Time.zone) { "1982-02-15".to_date.beginning_of_day }) }
    it { expect(fortnight.time_period.end).to eq (Time.use_zone(Time.zone) { "1982-02-28".to_date.end_of_day }) }
  end

  describe '#prev' do
    it { expect(fortnight.prev).to eq prev_fortnight }
    it { expect(fortnight.prev).to be_a described_class }
  end

  describe '#next' do
    it { expect(fortnight.next).to eq next_fortnight }
    it { expect(fortnight.next).to be_a described_class }
  end

  describe '#include?' do
    it { expect(fortnight).to include "1982-02-20".to_date }
    it { expect(fortnight).not_to include "1982-02-14".to_date }
  end

  describe '#to_date' do
    it { expect(fortnight.to_date).to eq "1982-02-15".to_date }
  end

  describe '#inspect' do
    it { expect(fortnight.inspect).to eq "1982-FN04" }
  end

  describe 'rangeability' do
    it { expect((prev_fortnight .. next_fortnight).to_a).to eq [prev_fortnight, fortnight, next_fortnight] }
  end

  describe 'comparability' do
    it { expect(fortnight).to eq described_class.new(year: 1982, fortnight: 4) }
    it { expect(prev_fortnight).to be < fortnight }
    it { expect(next_fortnight).to be > fortnight }
  end

  describe 'computability' do
    it { expect(fortnight + 2.weeks).to eq next_fortnight }
    it { expect(fortnight + 1).to eq next_fortnight }
    it { expect(fortnight - 2.weeks).to eq prev_fortnight }
    it { expect(fortnight - 1).to eq prev_fortnight }
  end

  describe 'groupability' do
    let(:item_1) { double(:item, id: 1, period: described_class.new(year: 1982, fortnight: 3)) }
    let(:item_2) { double(:item, id: 2, period: described_class.new(year: 1982, fortnight: 4)) }
    let(:item_3) { double(:item, id: 3, period: described_class.new(year: 1982, fortnight: 4)) }
    let(:item_4) { double(:item, id: 4, period: described_class.new(year: 1982, fortnight: 5)) }

    let(:collection) { [item_1, item_2, item_3, item_4] }

    example do
      groups = collection.group_by(&:period)
      expect(groups[described_class.new(year: 1982, fortnight: 4)]).to eq [item_2, item_3]
    end
  end

end
