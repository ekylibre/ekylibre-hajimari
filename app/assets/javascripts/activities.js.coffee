((E, $) ->
  'use strict'

  $(document).on "click", ".activity-branch *[data-select-activity]", ()->
    activity = $(this)
    branch = activity.closest('.activity-branch')
    input = branch.find("*[name='" + activity.data("select-activity") + "']")
    if input?
      if input.val() == "1"
        activity.removeClass("selected")
        branch.removeClass("selected")
        input.val("0")
      else
        activity.addClass("selected")
        branch.addClass("selected")
        input.val("1")
    return false

  return false

) ekylibre, jQuery
