(function (E, $) {
    class ChangeModeModal {
      constructor($element, options) {
        this.$element = $element;
        this.modalOptions = options;
      }
  
      init() {
        this.modal = this.$element.modal(this.modalOptions);
        this.$element.modal("hide");
        this.bindEvents();
      }
  
      bindEvents() {
        this.$element.find("[data-validate]").on('click', () => {
            this.changeSetupMode()
        })
      }

      changeSetupMode(){
        $('.map').removeData('selected-ids')
        $('.action.delete-all').click()
        const mode = this.$element.data('mode')
        $("[data-js-init-map-panel]").attr('data-active-mode', null);
        $(`[data-js-setup-mode='${mode}']`).trigger('click')
        this.$element.modal("hide");
      }
    }
  
    E.onDomReady(function () {
      const options = { backdrop: "static", keyboard: false };
      const $element = $("#change-mode-modal");
  
      if ($element.length == 0) {
        return;
      }
  
      new ChangeModeModal($element, options).init();
    });
  })(ekylibre, jQuery);
  