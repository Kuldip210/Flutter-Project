"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.getCurrentUser = exports.loginUser = exports.registerUser = void 0;
const bcrypt_1 = __importDefault(require("bcrypt"));
const jsonwebtoken_1 = __importDefault(require("jsonwebtoken"));
const dotenv_1 = __importDefault(require("dotenv"));
const authModel_1 = require("../models/authModel");
dotenv_1.default.config();
const handleResponse = (res, status, message, data = null) => {
    res.status(status).json({ status, message, data });
};
const registerUser = async (req, res, next) => {
    const { username, password, role, name, address, phone_no, gender, dob, farm_name, farmer_registration_no, alt_contact_no, } = req.body;
    try {
        const existingUser = await (0, authModel_1.getUserByUsernameService)(username);
        if (existingUser)
            return handleResponse(res, 400, "Username already registered");
        if (role === "farmer" && (!farm_name || !farmer_registration_no)) {
            return handleResponse(res, 400, "Farmer details required (farm_name and farmer_registration_no)");
        }
        const passwordHash = await bcrypt_1.default.hash(password, 10);
        const newUser = await (0, authModel_1.createUserService)({
            username,
            password: passwordHash,
            role,
            name,
            address,
            phone_no,
            gender,
            dob: new Date(dob),
            farm_name: farm_name || null,
            farmer_registration_no: farmer_registration_no || null,
            alt_contact_no: alt_contact_no || null,
        });
        handleResponse(res, 201, "User registered successfully", newUser);
    }
    catch (error) {
        next(error);
    }
};
exports.registerUser = registerUser;
const loginUser = async (req, res, next) => {
    const { username, password } = req.body;
    try {
        const user = await (0, authModel_1.getUserByUsernameService)(username);
        if (!user)
            return handleResponse(res, 401, "Invalid credentials");
        const match = await bcrypt_1.default.compare(password, user.password || "");
        if (!match)
            return handleResponse(res, 401, "Invalid credentials");
        const token = jsonwebtoken_1.default.sign({ userId: user.id, role: user.role }, process.env.JWT_SECRET || "secret123", { expiresIn: "7d" });
        handleResponse(res, 200, "Login successful", {
            token,
            user: {
                id: user.id,
                username: user.username,
                role: user.role,
                name: user.name,
            },
        });
    }
    catch (err) {
        next(err);
    }
};
exports.loginUser = loginUser;
const getCurrentUser = async (req, res, next) => {
    try {
        const user = await (0, authModel_1.getUserByIdService)(req.user.userId);
        if (!user)
            return handleResponse(res, 404, "User not found");
        handleResponse(res, 200, "User fetched successfully", user);
    }
    catch (err) {
        next(err);
    }
};
exports.getCurrentUser = getCurrentUser;
