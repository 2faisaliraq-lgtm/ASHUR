function baghdadDateParts(date) {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: "Asia/Baghdad",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(date);
  const values = Object.fromEntries(
    parts.map(({ type, value }) => [type, value]),
  );
  return {
    year: Number(values.year),
    month: Number(values.month),
    day: Number(values.day),
  };
}

function baghdadDateKey(date) {
  const { year, month, day } = baghdadDateParts(date);
  return `${year}-${String(month).padStart(2, "0")}-${String(day).padStart(2, "0")}`;
}

function parseWarningDays(value) {
  let parsed = value;
  if (typeof parsed === "string") {
    try {
      parsed = JSON.parse(parsed);
    } catch (_error) {
      parsed = parsed.replace(/^\[/, "").replace(/\]$/, "").split(",");
    }
  }
  if (!Array.isArray(parsed)) return [1, 2, 3];
  return [
    ...new Set(
      parsed
        .map((day) => Number.parseInt(String(day).trim(), 10))
        .filter((day) => Number.isInteger(day) && day > 0),
    ),
  ];
}

function readPersonalWarningDays(settings, fallback) {
  const source = settings || {};
  const hasNewKey = Object.prototype.hasOwnProperty.call(
    source,
    "subscriptionWarningDays",
  );
  const hasLegacyKey = Object.prototype.hasOwnProperty.call(source, "warningDays");
  if (!hasNewKey && !hasLegacyKey) return fallback;
  const value = hasNewKey
    ? source.subscriptionWarningDays
    : source.warningDays;
  return value === null ? fallback : parseWarningDays(value);
}

// Keep the exact expiry clock time while shifting by whole days.
function momentOfDayMinusDays(endDate, days) {
  return new Date(endDate.getTime() - days * 24 * 60 * 60 * 1000);
}

function isReminderForCurrentExpiry(endDate, reminderAt, daysBefore) {
  if (
    !(endDate instanceof Date) ||
    !Number.isFinite(endDate.getTime()) ||
    !(reminderAt instanceof Date) ||
    !Number.isFinite(reminderAt.getTime()) ||
    !Number.isInteger(daysBefore) ||
    daysBefore <= 0
  ) {
    return false;
  }
  return Math.abs(
    momentOfDayMinusDays(endDate, daysBefore).getTime() - reminderAt.getTime(),
  ) <= 60 * 1000;
}

function scheduledReminderDate(value) {
  if (value && typeof value.toDate === "function") return value.toDate();
  if (value instanceof Date) return value;
  if (typeof value === "string" || typeof value === "number") {
    const parsed = new Date(value);
    if (Number.isFinite(parsed.getTime())) return parsed;
  }
  return null;
}

function shouldReplaceScheduledReminder(existing, desired, now = new Date()) {
  if (
    !existing ||
    existing.managedBy !== "subscription-expiry" ||
    existing.scheduled !== true
  ) {
    return false;
  }

  const existingSendAt = scheduledReminderDate(existing.sendAt);
  if (!existingSendAt || existingSendAt.getTime() <= now.getTime()) return false;
  if (!desired) return true;

  const desiredSendAt = scheduledReminderDate(desired.sendAt);
  if (
    typeof existing.organizationEmail !== "string" ||
    !existing.organizationEmail ||
    existing.organizationEmail !== desired.organizationEmail ||
    typeof existing.title !== "string" ||
    typeof existing.body !== "string"
  ) {
    return true;
  }
  if (
    !desiredSendAt ||
    existingSendAt.getTime() !== desiredSendAt.getTime()
  ) {
    return true;
  }

  const existingRecipients = new Set(
    Array.isArray(existing.recipients) ? existing.recipients : [],
  );
  const desiredRecipients = new Set(
    Array.isArray(desired.recipients) ? desired.recipients : [],
  );
  return (
    existingRecipients.size !== desiredRecipients.size ||
    [...existingRecipients].some((recipient) => !desiredRecipients.has(recipient))
  );
}

module.exports = {
  baghdadDateKey,
  parseWarningDays,
  readPersonalWarningDays,
  momentOfDayMinusDays,
  isReminderForCurrentExpiry,
  shouldReplaceScheduledReminder,
};
