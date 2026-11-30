# TIPS: restart server on update
module HajimariHelper
  def delete_shape_modal
    render partial: 'shape_deletion_modal'
  end

  def map_editor_explanation_modal
    render partial: 'map_editor_explanation_modal'
  end

  def help_zone(n = nil, map_present = true)
    render partial: 'help_zone', locals: { notice: n, map_present: map_present }
  end

  def file_slice_tag(options = {})
    render partial: 'file_slice', locals: options
  end

  def information_panel
    render 'information_panel'
  end

  # Lexicon picture (activity family, production, variety) or the fallback
  # image. The path is built by hand: the :domain segment of the core
  # lexicon_picture route clashes with the url_for `domain` option, so the
  # route helper (and the core lexicon_image_tag) cannot build it.
  def hajimari_lexicon_image_tag(domain, name, fallback: nil, **options)
    if MasterAgriculturalPicture.extension_for(domain: domain, name: name)
      image_tag("/lexicon/pictures/#{ERB::Util.url_encode(domain)}/#{ERB::Util.url_encode(name)}", **options)
    elsif fallback
      begin
        image_tag(fallback, **options)
      rescue StandardError
        ''.html_safe
      end
    else
      ''.html_safe
    end
  end

  def hajimari_resources_counter(resources, model, area: true)
    count = resources.count
    inner_html = []
    inner_html << [(count.zero? ? nil : count), model.model_name.human(count: count)].compact.join(' ')
    inner_html << resources.map(&:area).reject(&:zero?).sum.l(precision: 2) if area
    inner_html.join(', ')
  end

  def hajimari_current_campaign
    current_year = Time.zone.now.year
    current_year += 1 if Time.zone.now >= Time.new(Time.zone.now.year, 10, 1)

    [:campaign.tl, current_year].join(' ')
  end

  def hajimari_map_options
    {
      box: { width: '100%', height: 'inherit' },
      controls: {
        home: false
      },
      controlLayers: {
        position: 'topright'
      }
    }
  end

  def hajimari_geocoding_input(country:)
    data = { address_autocomplete: true }
    data[:country]= country if country
    form_for(:geolocation) do |f|
      f.text_field(:address,
                   id: 'user-input-autocomplete-address',
                   placeholder: :address.tl,
                   data: data)
    end
  end
end
