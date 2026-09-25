"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.farmerOnly = exports.authMiddleware = void 0;
const jsonwebtoken_1 = __importDefault(require("jsonwebtoken"));
const dotenv_1 = __importDefault(require("dotenv"));
dotenv_1.default.config();
const authMiddleware = (req, res, next) => {
    const header = req.headers.authorization;
    if (!header)
        return res.status(401).json({ status: 401, message: "Missing token" });
    const token = header.split(" ")[1];
    try {
        const decoded = jsonwebtoken_1.default.verify(token, process.env.JWT_SECRET || "secret123");
        req.user = decoded;
        next();
    }
    catch (_a) {
        return res.status(401).json({ status: 401, message: "Invalid token" });
    }
};
exports.authMiddleware = authMiddleware;
const farmerOnly = (req, res, next) => {
    var _a;
    if (((_a = req.user) === null || _a === void 0 ? void 0 : _a.role) !== "farmer") {
        return res.status(403).json({ message: "Farmer access only" });
    }
    next();
};
exports.farmerOnly = farmerOnly;
