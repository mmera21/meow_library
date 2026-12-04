class IncreaseTaxRatePrecision < ActiveRecord::Migration[7.2]
  TABLES = %i[provinces orders].freeze
  COLUMNS = %i[gst_rate pst_rate hst_rate].freeze

  def up
    TABLES.each do |table|
      COLUMNS.each { |column| change_column table, column, :decimal, precision: 6, scale: 5 }
    end
  end

  def down
    TABLES.each do |table|
      COLUMNS.each { |column| change_column table, column, :decimal, precision: 5, scale: 4 }
    end
  end
end