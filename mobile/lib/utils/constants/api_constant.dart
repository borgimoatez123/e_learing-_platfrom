//for emulator android
//for emulator android
//const url = 'http://localhost:5000/api/'; //for localhost testing
//const url = 'http://10.0.2.2:5000/api/'; //for emulator
//(cmd==>ipconfig ==>Carte réseau sans fil Wi-Fi :  Adresse IPv4: 172.16.137.108)
const url = 'http://10.153.209.96:5000/api/';

// Auth routes - Updated to match your server
const register = "${url}users"; // Changed from auth/registration to users
const login = "${url}auth/login";

// User routes
const users = "${url}users";
const userProfile = "${url}users/profile";

// Class routes
const classes = "${url}classes";

// Course routes
const courses = "${url}courses";

// Assignment routes
const assignments = "${url}assignments";

// Quiz routes
const quizzes = "${url}quizzes";

// Notice board routes
const noticeboard = "${url}noticeboard";
const noticeboardByClass = "${url}noticeboard/class"; // Add this new endpoint

// Timetable routes
const timetables = "${url}timetables";

// Sensor routes
const sensorsRecent = "${url}sensors/recent?limit=1";

// LED control routes
const ledControl = "${url}led";

// Upload routes
const uploads = "http://10.0.2.2:5000/uploads/";
//const uploads = "http://172.16.137.108:5000/uploads/";
