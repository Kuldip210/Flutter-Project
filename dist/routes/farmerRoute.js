"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = __importDefault(require("express"));
const authMiddleware_1 = require("../middleware/authMiddleware");
const farmerController_1 = require("../controllers/farmerController");
const router = express_1.default.Router();
// Allow all authenticated users to manage crops and plans
router.use(authMiddleware_1.authMiddleware);
router.get("/get_crop_list", farmerController_1.getCropLibrary);
router.post("/planning", farmerController_1.createCropPlanning);
router.get("/planning", farmerController_1.getCropPlanning);
router.delete("/planning/:planning_id", farmerController_1.deleteCropPlanning);
router.post("/tasks", farmerController_1.createTask);
router.get("/tasks/calendar", farmerController_1.getTasksCalendar);
router.get("/tasks/:planning_id/tasks", farmerController_1.getTasksByPlanningId);
router.patch("/tasks/:task_id", farmerController_1.updateTaskStatus);
router.delete("/tasks/:task_id", farmerController_1.deleteTask);
exports.default = router;
