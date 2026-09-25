"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = __importDefault(require("express"));
const multer_1 = __importDefault(require("multer"));
const path_1 = __importDefault(require("path"));
const fs_1 = __importDefault(require("fs"));
const form_data_1 = __importDefault(require("form-data"));
const axios_1 = __importDefault(require("axios"));
const csv_parser_1 = __importDefault(require("csv-parser"));
const cors_1 = __importDefault(require("cors"));
const dotenv_1 = __importDefault(require("dotenv"));
const database_1 = __importDefault(require("./config/database"));
const authRoute_1 = __importDefault(require("./routes/authRoute"));
const farmerRoute_1 = __importDefault(require("./routes/farmerRoute"));
const errorHandler_1 = __importDefault(require("./middleware/errorHandler"));
dotenv_1.default.config();
const app = (0, express_1.default)();
const port = process.env.PORT || 6070;
const upload = (0, multer_1.default)({ dest: "uploads/" });
app.use(express_1.default.json());
app.use((0, cors_1.default)());
app.use("/uploads", express_1.default.static(path_1.default.join(__dirname, "uploads")));
app.use("/api/auth", authRoute_1.default);
app.use("/api/farmer", farmerRoute_1.default);
// Disease Detection endpoint
app.post("/predict", upload.single("image"), async (req, res) => {
    if (!req.file) {
        return res.status(400).json({ error: "No file uploaded" });
    }
    const imagePath = path_1.default.resolve(req.file.path);
    try {
        const formData = new form_data_1.default();
        const fileStream = fs_1.default.createReadStream(imagePath);
        formData.append("image", fileStream, { filename: req.file.originalname || "image.jpg" });
        if (req.body && req.body.crop) {
            formData.append("crop", req.body.crop);
        }
        const response = await axios_1.default.post("http://127.0.0.1:4000/predict", formData, {
            headers: formData.getHeaders(),
        });
        res.json(response.data);
    }
    catch (error) {
        res.status(500).json({ error: error.message });
    }
    finally {
        if (fs_1.default.existsSync(imagePath)) {
            try {
                fs_1.default.unlinkSync(imagePath);
            }
            catch (e) {
                // ignore
            }
        }
    }
});
// API to fetch crop, stage and soil types names from CSV
app.get("/api/dropdowns", async (req, res) => {
    const possibleCsvPaths = [
        path_1.default.resolve(__dirname, "fertilizer_recommendation_dataset.csv"),
        path_1.default.resolve(__dirname, "../src/fertilizer_recommendation_dataset.csv"),
        path_1.default.resolve(process.cwd(), "src/fertilizer_recommendation_dataset.csv"),
        path_1.default.resolve(process.cwd(), "fertilizer_recommendation_dataset.csv"),
    ];
    const csvFilePath = possibleCsvPaths.find(p => fs_1.default.existsSync(p)) || possibleCsvPaths[0];
    const crops = new Set();
    const stages = new Set();
    const soilTypes = new Set();
    fs_1.default.createReadStream(csvFilePath)
        .pipe((0, csv_parser_1.default)())
        .on("data", (row) => {
        crops.add(row.Crop);
        stages.add(row.Stage);
        soilTypes.add(row.Soil_Type);
    })
        .on("end", () => {
        res.json({
            crops: Array.from(crops),
            stages: Array.from(stages),
            soilTypes: Array.from(soilTypes),
        });
    })
        .on("error", (error) => {
        res.status(500).json({ error: error.message });
    });
});
// Fertilizer Prediction endpoint
app.post("/predict_fertilizer", async (req, res) => {
    // Validate the request body
    const { crop, stage, soil_type, N, P, K, pH, organic_carbon, temp, rainfall } = req.body;
    if (!crop || !stage || !soil_type || !N || !P || !K || !pH || !organic_carbon || !temp || !rainfall) {
        return res.status(400).json({ error: "Missing required fields" });
    }
    try {
        // Prepare data to send to Flask API
        const payload = {
            crop,
            stage,
            soil_type,
            N,
            P,
            K,
            pH,
            organic_carbon,
            temp,
            rainfall,
        };
        // Send POST request to Flask API running on http://127.0.0.1:5000/predict_fertilizer
        const response = await axios_1.default.post("http://127.0.0.1:5000/predict_fertilizer", payload, {
            headers: { "Content-Type": "application/json" },
        });
        // Return the prediction result from Flask API
        res.json(response.data);
    }
    catch (error) {
        res.status(500).json({ error: error.message });
    }
});
app.use(errorHandler_1.default);
database_1.default.connect()
    .then(() => console.log("Connected to Postgres"))
    .catch(err => console.log("DB connection error", err));
app.listen(port, () => {
    console.log(`Server is running on http://localhost:${port}`);
});
