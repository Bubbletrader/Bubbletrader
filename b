import express from "express";
import fetch from "node-fetch";
import TelegramBot from "node-telegram-bot-api";

const TOKEN = "8202628297:AAH-_kY8LyEqP0sg8WT-0mCsXWarSyv0ZpY";
const CHANNEL1 = "harat_dollar_price";
const CHANNEL2 = "justounce";
const DEST_CHANNEL = "@bubble_trade_mr";

const app = express();
const bot = new TelegramBot(TOKEN, { polling: true });

// تابع برای گرفتن آخرین پست از کانال
async function getLastNumber(channel) {
  try {
    const res = await fetch(`https://t.me/s/${channel}`);
    const text = await res.text();
    const numbers = text.match(/\d+(\.\d+)?/g);
    if (numbers && numbers.length > 0) {
      return parseFloat(numbers[numbers.length - 1]);
    }
  } catch (e) {
    console.log("خطا در خواندن", channel);
  }
  return null;
}

// تابع محاسبه و ارسال
async function calcAndSend() {
  const n1 = await getLastNumber(CHANNEL1);
  const n2 = await getLastNumber(CHANNEL2);
  if (n1 && n2) {
    const result = (n1 * n2) / 9.572;
    const msg = `📊 نتیجه:\n${n1} × ${n2} ÷ 9.572 = ${result.toFixed(2)}`;
    await bot.sendMessage(DEST_CHANNEL, msg);
    console.log("✅ ارسال شد:", msg);
  } else {
    console.log("❌ عددها یافت نشد");
  }
}

// چک خودکار هر ۳۰ ثانیه
setInterval(calcAndSend, 1);

// endpoint برای فعال نگه داشتن پروژه
app.get("/", (req, res) => res.send("Bot is running!"));
app.listen(3000, () => console.log("Server started"));
