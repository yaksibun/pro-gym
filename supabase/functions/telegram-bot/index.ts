// Pro Gym Telegram bot — Supabase Edge Function.
//
//   POST /telegram-bot            Telegram updates (checks the webhook secret)
//   POST /telegram-bot/reminders  daily cron job   (checks x-cron-secret)
//
// A member shares their phone number, the bot finds them by that number,
// remembers the chat and sends their QR code with the VIP status.
// Before VIP ends (3 days before and on the last day) it sends a reminder.

import { createClient } from "npm:@supabase/supabase-js@2";
import QRCode from "npm:qrcode@1.5.4";

const BOT_TOKEN = Deno.env.get("TELEGRAM_BOT_TOKEN") ?? "";
const WEBHOOK_SECRET = Deno.env.get("TELEGRAM_WEBHOOK_SECRET") ?? "";
const CRON_SECRET = Deno.env.get("CRON_SECRET") ?? "";
const GYM_TIME_ZONE = "Asia/Tashkent";

// Service role: the bot works for members who have no admin account.
const db = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  { auth: { persistSession: false } },
);

type Lang = "uz" | "ru";

interface TgUser {
  id: number;
  language_code?: string;
}

interface TgMessage {
  chat: { id: number; type: string };
  from?: TgUser;
  text?: string;
  contact?: { phone_number: string; user_id?: number };
}

interface MemberRow {
  id: string;
  full_name: string;
  code: string;
  member_no: number;
}

// ───────────────────────── Texts ─────────────────────────

const MONTHS: Record<Lang, string[]> = {
  uz: ["yanvar", "fevral", "mart", "aprel", "may", "iyun", "iyul", "avgust", "sentabr", "oktabr", "noyabr", "dekabr"],
  ru: ["января", "февраля", "марта", "апреля", "мая", "июня", "июля", "августа", "сентября", "октября", "ноября", "декабря"],
};

/** "2026-12-24" → "24-dekabr" / "24 декабря". */
function formatDay(iso: string, lang: Lang): string {
  const [, month, day] = iso.split("-").map(Number);
  return lang === "ru" ? `${day} ${MONTHS.ru[month - 1]}` : `${day}-${MONTHS.uz[month - 1]}`;
}

function ruDays(n: number): string {
  const m10 = n % 10;
  const m100 = n % 100;
  if (m10 === 1 && m100 !== 11) return "день";
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return "дня";
  return "дней";
}

const TEXT = {
  uz: {
    welcome:
      "Assalomu alaykum! Bu Pro Gym boti.\n\nQR kodingizni olish uchun pastdagi tugma orqali telefon raqamingizni yuboring.",
    shareButton: "Telefon raqamni yuborish",
    notOwn: "Iltimos, oʻz raqamingizni pastdagi tugma orqali yuboring.",
    notFound: "Bu raqam bilan aʼzo topilmadi. Zal administratoriga murojaat qiling.",
    linked:
      "Tayyor! QR kodingiz quyida. Uni istalgan vaqtda /qr buyrugʻi bilan qayta olasiz. Obuna tugashidan oldin shu yerga eslatma keladi.",
    notLinked: "Avval telefon raqamingizni yuboring: /start",
    plan: (type: string | null) => (type === "monthly" ? "Oylik" : "VIP"),
    vipLeft: (plan: string, n: number, until: string) => `${plan} · ${n} kun qoldi (${until} gacha)`,
    vipLastDay: (plan: string) => `${plan} · bugun oxirgi kun`,
    vipExpired: (plan: string, on: string) => `${plan} tugagan (${on})`,
    daily: "Kunlik aʼzo",
    caption: (name: string, no: number, status: string) =>
      `${name}\nAʼzo raqami: № ${no}\n${status}\n\nZalga kirishda shu QR kodni koʻrsating yoki kioskda raqamingizni tering.`,
    remind3: (name: string, plan: string, until: string) =>
      `${name}, ${plan} obunangiz 3 kundan keyin (${until}) tugaydi. Uzaytirish uchun zal administratoriga murojaat qiling.`,
    remind0: (name: string, plan: string) =>
      `${name}, ${plan} obunangiz bugun tugaydi. Ertadan boshlab kunlik toʻlov boʻladi yoki obunani uzaytiring.`,
  },
  ru: {
    welcome: "Здравствуйте! Это бот Pro Gym.\n\nЧтобы получить свой QR-код, отправьте номер телефона кнопкой ниже.",
    shareButton: "Отправить номер телефона",
    notOwn: "Пожалуйста, отправьте свой номер кнопкой ниже.",
    notFound: "Клиент с этим номером не найден. Обратитесь к администратору зала.",
    linked:
      "Готово! Ваш QR-код ниже. Получить его снова можно командой /qr. Перед окончанием абонемента сюда придёт напоминание.",
    notLinked: "Сначала отправьте номер телефона: /start",
    plan: (type: string | null) => (type === "monthly" ? "Месячный" : "VIP"),
    vipLeft: (plan: string, n: number, until: string) => `${plan} · осталось ${n} ${ruDays(n)} (до ${until})`,
    vipLastDay: (plan: string) => `${plan} · сегодня последний день`,
    vipExpired: (plan: string, on: string) => `${plan} закончился (${on})`,
    daily: "Разовые посещения",
    caption: (name: string, no: number, status: string) =>
      `${name}\nНомер клиента: № ${no}\n${status}\n\nПокажите этот QR-код при входе в зал или наберите свой номер в киоске.`,
    remind3: (name: string, plan: string, until: string) =>
      `${name}, ваш абонемент «${plan}» заканчивается через 3 дня (${until}). Чтобы продлить, обратитесь к администратору зала.`,
    remind0: (name: string, plan: string) =>
      `${name}, ваш абонемент «${plan}» заканчивается сегодня. С завтрашнего дня — разовая оплата, или продлите абонемент.`,
  },
};

const langOf = (user?: TgUser): Lang => (user?.language_code?.startsWith("ru") ? "ru" : "uz");

// ───────────────────────── Helpers ─────────────────────────

/** Today's date at the gym as "YYYY-MM-DD". */
function todayAtGym(): string {
  return new Intl.DateTimeFormat("en-CA", {
    timeZone: GYM_TIME_ZONE,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(new Date());
}

function daysBetween(fromIso: string, toIso: string): number {
  return Math.round((Date.parse(`${toIso}T00:00:00Z`) - Date.parse(`${fromIso}T00:00:00Z`)) / 86_400_000);
}

/** Same rule as the app: 9 digits or 998 + 9 digits. */
function normalizePhone(raw: string): string | null {
  const digits = raw.replace(/\D/g, "");
  if (digits.length === 9) return `998${digits}`;
  if (digits.length === 12 && digits.startsWith("998")) return digits;
  return null;
}

async function telegram(method: string, payload: Record<string, unknown>): Promise<void> {
  const res = await fetch(`https://api.telegram.org/bot${BOT_TOKEN}/${method}`, {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify(payload),
  });
  if (!res.ok) console.error(method, res.status, await res.text());
}

async function sendPhoto(chatId: number, png: Uint8Array, caption: string): Promise<void> {
  const form = new FormData();
  form.append("chat_id", String(chatId));
  form.append("caption", caption);
  form.append("photo", new Blob([png], { type: "image/png" }), "pro-gym-qr.png");
  const res = await fetch(`https://api.telegram.org/bot${BOT_TOKEN}/sendPhoto`, { method: "POST", body: form });
  if (!res.ok) console.error("sendPhoto", res.status, await res.text());
}

async function statusLine(memberId: string, lang: Lang): Promise<string> {
  const t = TEXT[lang];
  const { data, error } = await db
    .from("subscriptions")
    .select("end_date, plans(type)")
    .eq("member_id", memberId)
    .order("end_date", { ascending: false })
    .limit(1);
  if (error) throw error;
  if (!data?.length) return t.daily;
  const end = data[0].end_date as string;
  const plan = t.plan((data[0].plans as { type?: string } | null)?.type ?? null);
  const left = daysBetween(todayAtGym(), end);
  if (left < 0) return t.vipExpired(plan, formatDay(end, lang));
  if (left === 0) return t.vipLastDay(plan);
  return t.vipLeft(plan, left, formatDay(end, lang));
}

/** The card the app rendered (logo, QR, name), or null if it has none yet. */
async function storedCard(memberId: string): Promise<Uint8Array | null> {
  const { data, error } = await db.storage.from("member-cards").download(`${memberId}.png`);
  if (error || !data) return null;
  return new Uint8Array(await data.arrayBuffer());
}

async function sendMemberQr(chatId: number, member: MemberRow, lang: Lang): Promise<void> {
  const png = (await storedCard(member.id)) ??
    // Members added before cards existed: a plain QR still works at the door.
    (await QRCode.toBuffer(member.code, { type: "png", width: 640, margin: 3, errorCorrectionLevel: "M" }));
  await sendPhoto(chatId, png, TEXT[lang].caption(member.full_name, member.member_no, await statusLine(member.id, lang)));
}

function askForPhone(chatId: number, lang: Lang, text: string): Promise<void> {
  return telegram("sendMessage", {
    chat_id: chatId,
    text,
    reply_markup: {
      keyboard: [[{ text: TEXT[lang].shareButton, request_contact: true }]],
      resize_keyboard: true,
      one_time_keyboard: true,
    },
  });
}

// ───────────────────────── Bot flow ─────────────────────────

async function onContact(msg: TgMessage, lang: Lang): Promise<void> {
  const chatId = msg.chat.id;
  const t = TEXT[lang];
  const contact = msg.contact!;

  // Only your own number: otherwise anyone could fetch someone else's QR.
  if (!contact.user_id || contact.user_id !== msg.from?.id) {
    return askForPhone(chatId, lang, t.notOwn);
  }

  const phone = normalizePhone(contact.phone_number);
  const { data, error } = phone
    ? await db.from("members").select("id, full_name, code, member_no").eq("phone", phone)
    : { data: [] as MemberRow[], error: null };
  if (error) throw error;
  const members = (data ?? []) as MemberRow[];

  if (members.length === 0) {
    return telegram("sendMessage", { chat_id: chatId, text: t.notFound, reply_markup: { remove_keyboard: true } });
  }

  const { error: linkError } = await db
    .from("members")
    .update({ telegram_chat_id: chatId, telegram_lang: lang })
    .in("id", members.map((m) => m.id));
  if (linkError) throw linkError;

  await telegram("sendMessage", { chat_id: chatId, text: t.linked, reply_markup: { remove_keyboard: true } });
  // A shared family number can belong to several members: send every card.
  for (const member of members) await sendMemberQr(chatId, member, lang);
}

async function onQrCommand(chatId: number, lang: Lang): Promise<void> {
  const { data, error } = await db.from("members").select("id, full_name, code, member_no").eq("telegram_chat_id", chatId);
  if (error) throw error;
  const members = (data ?? []) as MemberRow[];
  if (members.length === 0) return askForPhone(chatId, lang, TEXT[lang].notLinked);
  for (const member of members) await sendMemberQr(chatId, member, lang);
}

async function handleUpdate(update: { message?: TgMessage }): Promise<void> {
  const msg = update.message;
  if (!msg || msg.chat.type !== "private") return;
  const lang = langOf(msg.from);

  if (msg.contact) return onContact(msg, lang);
  if ((msg.text ?? "").trim().startsWith("/qr")) return onQrCommand(msg.chat.id, lang);
  return askForPhone(msg.chat.id, lang, TEXT[lang].welcome);
}

// ───────────────────────── Reminders ─────────────────────────

interface ReminderRow {
  member_id: string;
  full_name: string;
  chat_id: number;
  lang: string | null;
  ends: string;
  days_left: number;
  plan_type: string | null;
}

async function sendReminders(): Promise<number> {
  const { data, error } = await db.rpc("vip_reminder_targets");
  if (error) throw error;

  let sent = 0;
  for (const row of (data ?? []) as ReminderRow[]) {
    const kind = row.days_left === 0 ? "vip_last_day" : "vip_3_days";
    // The primary key makes a second insert fail: already reminded.
    const { error: duplicate } = await db
      .from("telegram_notifications")
      .insert({ member_id: row.member_id, kind, for_date: row.ends });
    if (duplicate) continue;

    const lang: Lang = row.lang === "ru" ? "ru" : "uz";
    const t = TEXT[lang];
    const plan = t.plan(row.plan_type);
    const text = row.days_left === 0
      ? t.remind0(row.full_name, plan)
      : t.remind3(row.full_name, plan, formatDay(row.ends, lang));
    await telegram("sendMessage", { chat_id: row.chat_id, text });
    sent++;
  }
  return sent;
}

// ───────────────────────── Entry point ─────────────────────────

Deno.serve(async (req) => {
  if (req.method !== "POST") return new Response("Pro Gym bot");

  if (new URL(req.url).pathname.endsWith("/reminders")) {
    if (!CRON_SECRET || req.headers.get("x-cron-secret") !== CRON_SECRET) {
      return new Response("forbidden", { status: 403 });
    }
    try {
      return Response.json({ sent: await sendReminders() });
    } catch (e) {
      console.error("reminders", e);
      return new Response("error", { status: 500 });
    }
  }

  if (!WEBHOOK_SECRET || req.headers.get("x-telegram-bot-api-secret-token") !== WEBHOOK_SECRET) {
    return new Response("forbidden", { status: 403 });
  }
  try {
    await handleUpdate(await req.json());
  } catch (e) {
    console.error("update", e);
  }
  // Always 200, or Telegram keeps re-sending the same update.
  return new Response("ok");
});
