import express from "express";
import { authMiddleware } from "../middleware/authMiddleware";
import { 
    createCropPlanning, 
    getCropPlanning, 
    deleteCropPlanning,
    createTask, 
    getTasksCalendar, 
    getCropLibrary, 
    updateTaskStatus, 
    deleteTask, 
    getTasksByPlanningId 
} from "../controllers/farmerController";

const router = express.Router();

// Allow all authenticated users to manage crops and plans
router.use(authMiddleware);

router.get("/get_crop_list", getCropLibrary);
router.post("/planning", createCropPlanning);
router.get("/planning", getCropPlanning);
router.delete("/planning/:planning_id", deleteCropPlanning);
router.post("/tasks", createTask);
router.get("/tasks/calendar", getTasksCalendar);
router.get("/tasks/:planning_id/tasks", getTasksByPlanningId);
router.patch("/tasks/:task_id", updateTaskStatus);
router.delete("/tasks/:task_id", deleteTask);

export default router;

