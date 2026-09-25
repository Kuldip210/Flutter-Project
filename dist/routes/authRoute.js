"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = __importDefault(require("express"));
const inputValidator_1 = require("../middleware/inputValidator");
const authController_1 = require("../controllers/authController");
const authMiddleware_1 = require("../middleware/authMiddleware");
const router = express_1.default.Router();
router.post("/register", inputValidator_1.validateRegister, authController_1.registerUser);
router.post("/login", inputValidator_1.validateLogin, authController_1.loginUser);
router.get("/me", authMiddleware_1.authMiddleware, authController_1.getCurrentUser);
exports.default = router;
