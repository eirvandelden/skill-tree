// Import and register all your controllers from the importmap via controllers/**/*_controller
import { application } from "controllers/application"
import { eagerLoadControllersFrom } from "@hotwired/stimulus-loading"
eagerLoadControllersFrom("controllers", application)

// appkit's own controllers are pinned under appkit/controllers/*, a separate
// importmap namespace from our local controllers/*, so eagerLoadControllersFrom
// above won't find them - register the ones we use explicitly.
import PushController from "appkit/controllers/push_controller"
application.register("push", PushController)

import ThemeController from "appkit/controllers/theme_controller"
application.register("theme", ThemeController)

import AutoSubmitController from "appkit/controllers/auto_submit_controller"
application.register("auto-submit", AutoSubmitController)
