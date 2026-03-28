require 'test_helper'

class PassUiFirstRun < CapybaraIntegrationTest
  setup do
    # Need to go on page to set tenant
    I18n.locale = @locale = ENV['LOCALE'] || I18n.default_locale
    @telepac_file_path = Rails.root.join('plugins', 'hajimari', 'test', 'fixtures', 'telepac_file.xml')
    @telepac_file = TelepacFile.find_or_initialize
    visit("/authentication/sign_in?locale=#{@locale}")
    resize_window(1366, 768)
    shoot_screen 'authentication/sign_in'
    login_as(users(:users_001), scope: :user)
    visit('/first-run/')
    wait_for_ajax
  end

  teardown do
    Warden.test_reset!
  end

  test "should pass 'welcome' step" do
    visit '/first-run/welcome'
    assert_equal 'actions.hajimari/welcomes.show'.t, find('#title').text, 'Not on the welcome step'
    shoot_screen 'welcome_step'
    click_link(:next.tl)
    wait_for_ajax
    shoot_screen 'telepac_step'
    assert_equal 'actions.hajimari/telepac_files.edit'.t, find('#title').text, 'Not redirected to the next step'
  end

  test "should pass 'telepac' step" do
    visit '/first-run/telepac/edit'
    assert_equal 'actions.hajimari/telepac_files.edit'.t, find('#title').text, 'Not on the telepac step'
    attach_file 'telepac_file', @telepac_file_path
    wait_for_ajax

    @telepac_file = TelepacFile.find_or_initialize

    assert @telepac_file.valid?

    geometries = @telepac_file.as_geojson(of: :land_parcels)
    assert geometries.present?, 'cap file seems to be empty'

    infos = @telepac_file.infos

    producteurs = infos[:producteurs][:producteur]
    producteurs = [infos[:producteurs][:producteur]] unless producteurs.is_a?(Array)

    producteurs.each_with_index do |producteur, index|
      assert_equal producteur[:numero_pacage], find(:xpath, "//*[@id='upload']//*[@class='productor'][#{index + 1}]/dl[1]/dd[1]").text,
                   'No matching between cap file and displayed infos'
      assert_equal producteur[:rpg][:ilot].count,
                   find(:xpath, "//*[@id='upload']//*[@class='productor'][#{index + 1}]/dl[4]/dd[1]").text.to_i,
                   'No matching between islets count and displayed infos'
    end

    assert_not_nil first('div', '#map'), 'No map seems to be found'

    shoot_screen 'telepac_upload'

    click_link :next.tl
    wait_for_ajax
    assert_equal 'actions.hajimari/global_settings.edit'.t, find('#title').text, 'Not redirected to the next step'
  end

  test "should pass 'global settings' step" do
    visit '/first-run/global-settings/edit'
    assert_equal 'actions.hajimari/global_settings.edit'.t, find('#title').text, 'Not on the global settings step'
    wait_for_ajax

    name = FFaker::Name.name
    address = FFaker::AddressFR.street_address
    city = FFaker::AddressFR.postal_code + ' ' + FFaker::AddressFR.city
    phone = FFaker::PhoneNumberFR.phone_number
    country = Onoma::Country[:fr].human_name
    language = Onoma::Language[:fra].human_name
    currency = Onoma::Currency[:EUR].human_name

    fill_in 'company[name]', with: name
    fill_in 'company[mail_line_4]', with: address
    fill_in 'company[mail_line_6]', with: city
    fill_in 'company[phone]', with: phone

    select country, from: 'preferences[country]'
    select language, from: 'preferences[language]'
    select currency, from: 'preferences[currency]'

    shoot_screen 'global_settings_step'

    click_link_or_button(:next.tl)
    wait_for_ajax
    assert_equal 'actions.hajimari/activities.edit'.t, find('#title').text, 'Not redirected to the next step'

    manifest = Hajimari.load_manifest
    assert_equal 'fr', manifest[:preferences][:country], 'No matching country in the manifest'
    assert_equal 'fra', manifest[:preferences][:language], 'No matching language in the manifest'
    assert_equal 'EUR', manifest[:preferences][:currency], 'No matching currency in the manifest'
  end

  test "should pass 'activities' step" do
    visit '/first-run/activities/edit'
    assert_equal 'actions.hajimari/activities.edit'.t, find('#title').text, 'Not on the activities step'
    wait_for_ajax

    manifest = Hajimari.load_manifest
    activities = manifest[:company][:activities]

    table = all(:xpath, "//table[@id='activities_table']//tr[position()>1]")

    # assert_equal activities.count, table.count

    # select 'plant_farming', from: 'activity[family]'

    # find_link('a', href: '#activity_variety').click
    # find(:xpath, "//ul[@class='items-list']/li[1]").click
    # wait_for_ajax
    #
    # click_button(:add.tl)
    #
    # shoot_screen 'activities_step'
    #
    # new_table = all(:xpath, "//table[@id='activities_table']//tr[position()>1]")
    # manifest = Hajimari::load_manifest
    # activities = manifest[:company][:activities]
    # assert_equal activities.count, new_table.count
    # assert_equal table.count+1, new_table.count

    click_link_or_button(:next.tl)
    wait_for_ajax
    assert_equal 'actions.hajimari/cultivable_zones.edit'.t, find('#title').text, 'Not redirected to the next step'
  end
end
