require 'spec_helper'

describe DatePeriod::Week do

  subject(:prev_week) { described_class.new(year: 1982, week: 6) }
  subject(:week) { described_class.new(year: 1982, week: 7) }
  subject(:next_week) { described_class.new(year: 1982, week: 8) }

  describe '.including' do
    it { expect(described_class.including "1982-02-14").to eq prev_week }
    it { expect(described_class.including "1982-02-15").to eq week }
    it { expect(described_class.including "1982-02-22").to eq next_week }
  end

  describe '.current' do
    it { expect(described_class.current).to include Date.current }
  end

  describe '.load' do
    it { expect(described_class.load '{"year":1982,"week":7}').to eq week }
  end

  describe '.dump' do
    it { expect(described_class.dump week).to eq '{"year":1982,"week":7}' }
  end

  describe '#first_day' do
    it { expect(week.first_day).to eq "1982-02-15".to_date }
  end

  describe '#last_day' do
    it { expect(week.last_day).to eq "1982-02-21".to_date }
  end

  describe '#date_period' do
    it { expect(week.date_period).to eq ("1982-02-15".to_date .. "1982-02-21".to_date) }
  end

  describe '#first_moment' do
    it { expect(week.first_moment).to eq "1982-02-15".to_date.beginning_of_day }
  end

  describe '#last_moment' do
    it { expect(week.last_moment).to eq "1982-02-21".to_date.end_of_day }
  end

  describe '#time_period' do
    it { expect(week.time_period.begin).to eq (Time.use_zone(Time.zone) { "1982-02-15".to_date.beginning_of_day }) }
    it { expect(week.time_period.end).to eq (Time.use_zone(Time.zone) { "1982-02-21".to_date.end_of_day }) }
  end

  describe '#prev' do
    it { expect(week.prev).to eq prev_week }
    it { expect(described_class.new(year: 2021, week: 1).prev).to eq described_class.new(year: 2020, week: 53) }
  end

  describe '#next' do
    it { expect(week.next).to eq next_week }
    it { expect(described_class.new(year: 2020, week: 53).next).to eq described_class.new(year: 2021, week: 1) }
  end

  describe '#include?' do
    it { expect(week).to include "1982-02-18".to_date }
    it { expect(week).not_to include "1982-02-14".to_date }
  end

  describe '#to_date' do
    it { expect(week.to_date).to eq "1982-02-15".to_date }
  end

  describe '#inspect' do
    it { expect(week.inspect).to eq "1982-W07" }
  end

  describe 'rangeability' do
    it { expect((prev_week .. next_week).to_a).to eq [prev_week, week, next_week] }
  end

  describe 'comparability' do
    it { expect(week).to eq described_class.new(year: 1982, week: 7) }
    it { expect(prev_week).to be < week }
    it { expect(next_week).to be > week }
  end

  describe 'computability' do
    it { expect(week + 1.week).to eq next_week }
    it { expect(week + 1).to eq next_week }
    it { expect(week - 1.week).to eq prev_week }
    it { expect(week - 1).to eq prev_week }
  end

  describe 'groupability' do
    let(:item_1) { double(:item, id: 1, period: described_class.new(year: 1982, week: 6)) }
    let(:item_2) { double(:item, id: 2, period: described_class.new(year: 1982, week: 7)) }
    let(:item_3) { double(:item, id: 3, period: described_class.new(year: 1982, week: 7)) }
    let(:item_4) { double(:item, id: 4, period: described_class.new(year: 1982, week: 8)) }

    let(:collection) { [item_1, item_2, item_3, item_4] }

    example do
      groups = collection.group_by(&:period)
      expect(groups[described_class.new(year: 1982, week: 7)]).to eq [item_2, item_3]
    end
  end

end
