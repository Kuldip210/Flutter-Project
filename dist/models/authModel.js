"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.getUserByIdService = exports.createUserService = exports.getUserByUsernameService = void 0;
const database_1 = __importDefault(require("../config/database"));
const getUserByUsernameService = async (username) => {
    const result = await database_1.default.query("SELECT * FROM users WHERE username=$1", [username]);
    return result.rows[0] || null;
};
exports.getUserByUsernameService = getUserByUsernameService;
const createUserService = async (user) => {
    const { username, password, role, name, address, phone_no, gender, dob, farm_name, farmer_registration_no, alt_contact_no } = user;
    const result = await database_1.default.query(`INSERT INTO users (
      username, password, role, name, address, phone_no, gender, dob,
      farm_name, farmer_registration_no, alt_contact_no
    ) VALUES (
      $1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11
    )
    RETURNING id, username, role, name, address, phone_no, gender, dob, farm_name, 
        farmer_registration_no, alt_contact_no, created_at, updated_at`, [
        username,
        password,
        role,
        name,
        address,
        phone_no,
        gender,
        dob,
        role === "farmer" ? farm_name : null,
        role === "farmer" ? farmer_registration_no : null,
        alt_contact_no || null
    ]);
    return result.rows[0];
};
exports.createUserService = createUserService;
const getUserByIdService = async (id) => {
    const result = await database_1.default.query(`SELECT id, username, role, name, address, phone_no, gender, dob,
            farm_name, farmer_registration_no, alt_contact_no, created_at, updated_at
     FROM users WHERE id=$1`, [id]);
    return result.rows[0] || null;
};
exports.getUserByIdService = getUserByIdService;
