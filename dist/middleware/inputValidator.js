"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.validateLogin = exports.validateRegister = void 0;
const joi_1 = __importDefault(require("joi"));
const registerSchema = joi_1.default.object({
    username: joi_1.default.string().min(3).required(),
    password: joi_1.default.string().min(6).required(),
    role: joi_1.default.string().valid("farmer", "customer").required(),
    name: joi_1.default.string().required(),
    address: joi_1.default.string().required(),
    phone_no: joi_1.default.string().required(),
    gender: joi_1.default.string().valid("male", "female", "other").required(),
    dob: joi_1.default.date().required(),
    farm_name: joi_1.default.string().when("role", {
        is: "farmer",
        then: joi_1.default.required(),
        otherwise: joi_1.default.optional().allow(null),
    }),
    farmer_registration_no: joi_1.default.string().when("role", {
        is: "farmer",
        then: joi_1.default.required(),
        otherwise: joi_1.default.optional().allow(null),
    }),
    alt_contact_no: joi_1.default.string().optional().allow(null),
});
const loginSchema = joi_1.default.object({
    username: joi_1.default.string().required(),
    password: joi_1.default.string().min(6).required(),
});
const validateRegister = (req, res, next) => {
    const { error } = registerSchema.validate(req.body);
    if (error) {
        return res.status(400).json({
            status: 400,
            message: error.details[0].message,
        });
    }
    next();
};
exports.validateRegister = validateRegister;
const validateLogin = (req, res, next) => {
    const { error } = loginSchema.validate(req.body);
    if (error) {
        return res.status(400).json({
            status: 400,
            message: error.details[0].message,
        });
    }
    next();
};
exports.validateLogin = validateLogin;
