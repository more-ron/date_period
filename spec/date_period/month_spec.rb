require 'spec_helper'

describe DatePeriod::Month do

  subject(:prev_month) { described_class.new(year: 1982, month: 1) }
  subject(:month) { described_class.new(year: 1982, month: 2) }
  subject(:next_month) { described_class.new(year: 1982, month: 3) }

  describe '.including' do
    it { expect(DatePeriod::Month.including "1982-01-15").to eq prev_month }
    it { expect(DatePeriod::Month.including "1982-02-15").to eq month }
  end

  describe '.current' do
    it { expect(DatePeriod::Month.current).to include Date.current }
  end

  describe '.load' do
    it { expect(DatePeriod::Month.load '{"year":1982,"month":2}').to eq month }
  end

  describe '.dump' do
    it { expect(DatePeriod::Month.dump month).to eq '{"year":1982,"month":2}' }
  end

  describe '#first_day' do
    it { expect(month.first_day).to eq "1982-02-01".to_date }
  end

  describe '#last_day' do
    it { expect(month.last_day).to eq "1982-02-28".to_date }
  end

  describe '#date_period' do
    it { expect(month.date_period).to eq ("1982-02-01".to_date .. "1982-02-28".to_date) }
  end

  describe '#first_moment' do
    it { expect(month.first_moment).to eq "1982-02-01".to_date.beginning_of_day }
  end

  describe '#last_moment' do
    it { expect(month.last_moment).to eq "1982-02-28".to_date.end_of_day }
  end

  describe '#time_period' do
    it { expect(month.time_period.begin).to eq (Time.use_zone(Time.zone) { "1982-02-01".to_date.beginning_of_day }) }
    it { expect(month.time_period.end).to eq (Time.use_zone(Time.zone) { "1982-02-28".to_date.end_of_day }) }
  end

  describe '#prev' do
    it { expect(month.prev).to eq prev_month }
  end

  describe '#next' do
    it { expect(month.next).to eq next_month }
  end

  describe '#include?' do
    it { expect(month).to include "1982-02-15".to_date }
    it { expect(month).not_to include "1982-01-15".to_date }
  end

  describe '#to_date' do
    it { expect(month.to_date).to eq "1982-02-01".to_date }
  end

  describe '#date_period' do
    it { expect(month.date_period).to eq ("1982-02-01".to_date .. "1982-02-28".to_date) }
  end

  describe 'rangeability' do
    it { expect { prev_month .. next_month }.to_not raise_error }
  end

  describe 'comparability' do
    it { expect(month).to eq described_class.new(year: 1982, month: 2) }
  end

  describe 'computability' do
    it { expect(month + 1.month).to eq next_month }
    it { expect(month + 1).to eq next_month }
    it { expect(month - 1.month).to eq prev_month }
    it { expect(month - 1).to eq prev_month }
  end

  describe 'groupability' do
    let(:item_1) { double(:item, id: 1, month: DatePeriod::Month.new(year: 1982, month: 1)) }
    let(:item_2) { double(:item, id: 2, month: DatePeriod::Month.new(year: 1982, month: 1)) }
    let(:item_3) { double(:item, id: 3, month: DatePeriod::Month.new(year: 1982, month: 2)) }
    let(:item_4) { double(:item, id: 4, month: DatePeriod::Month.new(year: 1982, month: 2)) }
    let(:item_5) { double(:item, id: 5, month: DatePeriod::Month.new(year: 1982, month: 3)) }
    let(:item_6) { double(:item, id: 6, month: DatePeriod::Month.new(year: 1982, month: 3)) }
    
    let(:collection) {[
      item_1,
      item_2,
      item_3,
      item_4,
      item_5,
      item_6,
    ]}
    
    example {
      groups = collection.group_by(&:month)
      expect(groups[DatePeriod::Month.new(year: 1982, month: 2)]).not_to include item_2
      expect(groups[DatePeriod::Month.new(year: 1982, month: 2)]).to include item_3
      expect(groups[DatePeriod::Month.new(year: 1982, month: 2)]).to include item_4
      expect(groups[DatePeriod::Month.new(year: 1982, month: 2)]).not_to include item_5
    }
  end

  context 'with a custom mid-month seed_day' do
    let(:seed_day) { "2026-01-15".to_date }
    let(:jan_period) { described_class.new(seed_day) }
    let(:feb_period) { described_class.new(seed_day, year: 2026, month: 2) }
    let(:dec_prev_year) { described_class.new(seed_day, year: 2025, month: 12) }

    it 'computes boundaries across calendar months' do
      expect(jan_period.first_day).to eq "2026-01-15".to_date
      expect(jan_period.last_day).to eq "2026-02-14".to_date
      expect(jan_period.date_period).to eq("2026-01-15".to_date .. "2026-02-14".to_date)
    end

    it 'navigates with prev, next, +, and - across year boundaries' do
      expect(jan_period.next).to eq feb_period
      expect(jan_period.prev).to eq dec_prev_year
      expect(jan_period.prev.year).to eq 2025
      expect(jan_period.prev.month).to eq 12
      expect(dec_prev_year.next).to eq jan_period
      expect(dec_prev_year.next.year).to eq 2026
      expect(dec_prev_year.next.month).to eq 1

      expect(jan_period + 1).to eq feb_period
      expect(jan_period + 1.month).to eq feb_period
      expect(jan_period - 1).to eq dec_prev_year
      expect(jan_period - 1.month).to eq dec_prev_year
    end

    it 'supports Range iteration across year boundaries' do
      expect((dec_prev_year..feb_period).to_a).to eq [dec_prev_year, jan_period, feb_period]
    end

    it 'checks #include? against actual period boundaries' do
      expect(jan_period).not_to include "2026-01-14".to_date
      expect(jan_period).to include "2026-01-15".to_date
      expect(jan_period).to include "2026-02-14".to_date
      expect(jan_period).not_to include "2026-02-15".to_date
    end

    it 'finds the right period with .including' do
      expect(described_class.including("2026-01-14", seed_day: seed_day)).to eq dec_prev_year
      expect(described_class.including("2026-01-15", seed_day: seed_day)).to eq jan_period
      expect(described_class.including("2026-02-14", seed_day: seed_day)).to eq jan_period
      expect(described_class.including("2026-02-15", seed_day: seed_day)).to eq feb_period
    end

    it 'distinguishes custom periods from calendar months in equality and hashing' do
      calendar_jan = described_class.new(year: 2026, month: 1)
      expect(jan_period).not_to eq calendar_jan
      expect(jan_period).not_to eql calendar_jan
      expect(calendar_jan < jan_period).to be true

      hash = { calendar_jan => :calendar, jan_period => :custom }
      expect(hash[calendar_jan]).to eq :calendar
      expect(hash[jan_period]).to eq :custom
    end

    it 'round-trips through .dump and .load' do
      dumped = described_class.dump(feb_period)
      loaded = described_class.load(dumped)
      expect(loaded).to eq feb_period
      expect(loaded.seed_day).to eq seed_day
    end

    it 'formats #inspect with the full date range' do
      expect(jan_period.inspect).to eq "Jan 15, 2026..Feb 14, 2026"
    end
  end

  context 'with an end-of-month seed_day (31st)' do
    let(:seed_day) { "2026-01-31".to_date }
    let(:jan_period) { described_class.new(seed_day) }
    let(:feb_period) { jan_period.next }
    let(:mar_period) { feb_period.next }
    let(:apr_period) { mar_period.next }

    it 'stays contiguous without gaps or drift across short months' do
      expect(jan_period.date_period).to eq("2026-01-31".to_date .. "2026-02-27".to_date)
      expect(feb_period.date_period).to eq("2026-02-28".to_date .. "2026-03-30".to_date)
      expect(mar_period.date_period).to eq("2026-03-31".to_date .. "2026-04-29".to_date)
      expect(apr_period.date_period).to eq("2026-04-30".to_date .. "2026-05-30".to_date)
    end

    it 'advances accurately with + 1.month from a clamped short month' do
      expect(feb_period + 1.month).to eq mar_period
      expect(mar_period - 1.month).to eq feb_period
    end

    it 'finds the right period with .including around clamped boundaries' do
      expect(described_class.including("2026-02-27", seed_day: seed_day)).to eq jan_period
      expect(described_class.including("2026-02-28", seed_day: seed_day)).to eq feb_period
      expect(described_class.including("2026-03-30", seed_day: seed_day)).to eq feb_period
      expect(described_class.including("2026-03-31", seed_day: seed_day)).to eq mar_period
    end
  end

end