(function (E) {
  const activityFamillyToVariety = {
    "animal_farming": "bos_taurus",
    "tool_maintaining": "equipment",
    "administering": "service"
  }

  const activityFamilySelector = {
    removeSelectedClass: function(activitySubFamily){
      if (!$(this).hasClass("activity-selected")) {
        this.unselectActivities(activitySubFamily);
        activitySubFamilySelector.hideList();
      }
    },

    unselectActivities: function(activitySubFamily){
      const selectedActivities = document.getElementsByClassName("activity-selected")
      if (selectedActivities.length !== 0) {
        for (let item of selectedActivities) {
          item.classList.remove("activity-selected")
          activitySubFamily.classList.add('hide')
        }
      }
    },

    select: function(activitySubFamily, activityFamily){
      activityForm.resetInputsValues()
      if (activitySubFamily.className === 'hide') {
        activitySubFamilySelector.resetAndSelectActivityList (activitySubFamily, activityFamily);
      }
    }
  }

  const activitySubFamilySelector = {
    hideList: function(){
      const selectedActivitiesToCollapse = document.getElementsByClassName("show")
      if (selectedActivitiesToCollapse.length !== 0) {
        for (let item of selectedActivitiesToCollapse) {
          item.classList.remove('show')
          item.classList.add('hide')
        }
      }
    },

    unselectPreviousElement: function(activity){
      this.removeSelectedClass(activity);
      activityForm.autoAffectValueToInputs(activity);
    },

    removeSelectedClass: function(activity){
      if (!$(this).hasClass("activity-selected")) {
        const activitiesWithActivitySelectedClass = document.querySelectorAll(`.${activity.className}`)
        
        if (activitiesWithActivitySelectedClass.length !== 0) {
          for (let item of activitiesWithActivitySelectedClass) {
            item.classList.remove("activity-selected")
          }
        }
      }
    },

    resetAndSelectActivityList: function(activitySubFamily, activityFamily){
      activitySubFamily.classList.remove("hide")
      activitySubFamily.classList.add('show')
      document.querySelector(`[data-toggle=${activityFamily}]`).classList.add("activity-selected")
      $("#activity_family").val(activityFamily)
    }
  
  }

  const activityForm = {
    displayInputs: function() {
      document.querySelector("[for=activity_variety]").closest('.control-group').classList.remove('hide');
      document.querySelector("#activity_name").closest('.display-input').classList.remove('hide');
      document.querySelector("#submit-other-activities").closest('.form-actions').classList.remove('hide');
    },

    handleVarietyInputVisibility: function(activityFamily){
      if (activityFamily === 'animal_farming') {
        document.querySelector('[for="activity_variety"]').parentNode.classList.remove('hide')
      } else {
        document.querySelector('[for="activity_variety"]').parentNode.classList.add('hide')
      }   
    },
  
    resetInputsValues: function(){
      $('#activity_variety').val('')
      $('[name="activity[variety]"]').val('')
      $('#activity_name').val('')
    },

    autoAffectValueToInputs: function(activity){
      $('#activity_name').val(activity.dataset.translationName)
      $('#production_reference_name').val(activity.id)
      document.getElementById(activity.id).classList.add("activity-selected")
      activityFamilly = activity.classList[0]
      $('#activity_variety').first().selector('value', activityFamillyToVariety[activityFamilly])
    }
  }


  E.onDomReady(function () {
    document.querySelectorAll(".hajimari .activity-collapse").forEach(function (element) {
      element.addEventListener('click', function () {
        const activityFamily = this.dataset.toggle.toString()
        const activitySubFamily = document.getElementById(activityFamily)

        activityForm.displayInputs();
        activityForm.handleVarietyInputVisibility(activityFamily);
        activityFamilySelector.removeSelectedClass(activitySubFamily);
        activityFamilySelector.unselectActivities(activitySubFamily);
        activityFamilySelector.select(activitySubFamily, activityFamily);
      })
    })

    let activitiesClassToSelect = ['.animal_farming', '.processing', '.wine_making', '.tool_maintaining', '.service_delivering', '.administering'].map( (className ) => ".hajimari " + className  )
    document.querySelectorAll(activitiesClassToSelect.join(',')).forEach(function (element) {
      element.addEventListener('click', function () {
        activitySubFamilySelector.unselectPreviousElement(this)
      })
    })
  });

})(ekylibre);
