const { GoogleGenerativeAI } = require('@google/generative-ai');
const genAI = new GoogleGenerativeAI("AIzaSyB3Eu8wgDDXl9Jn6x4hQ3uLEoTGwzeIqxU");

async function run() {
  try {
    const response = await fetch("https://generativelanguage.googleapis.com/v1beta/models?key=AIzaSyB3Eu8wgDDXl9Jn6x4hQ3uLEoTGwzeIqxU");
    const data = await response.json();
    console.log(data);
  } catch (e) {
    console.error(e);
  }
}
run();
