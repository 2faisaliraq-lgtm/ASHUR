const test = require("node:test");
const assert = require("node:assert/strict");
const { normalizeOrganizationEmail } = require("./notification_utils");
const {
  baghdadDateKey,
  parseWarningDays,
  readPersonalWarningDays,
  momentOfDayMinusDays,
  isReminderForCurrentExpiry,
  shouldReplaceScheduledReminder,
} = require("./subscription_expiry_utils");
const fs = require("fs");
const path = require("path");

const today = new Date("2026-11-19T09:00:00.000Z");

test("normalizes organization email consistently with the app", () => {
  assert.equal(normalizeOrganizationEmail("a.hmed+shop@gmail.com"), "ahmed@gmail.com");
  assert.equal(normalizeOrganizationEmail("User@example.com"), "user@example.com");
});

test("uses Iraq local calendar day around UTC midnight", () => {
  assert.equal(baghdadDateKey(new Date("2026-11-19T21:30:00.000Z")), "2026-11-20");
  assert.equal(baghdadDateKey(today), "2026-11-19");
});

test("parses and deduplicates selected warning days", () => {
  assert.deepEqual(parseWarningDays("[3, 1, 3, 0, -1]"), [3, 1]);
  assert.deepEqual(parseWarningDays(["7", 2, "bad"]), [7, 2]);
});

test("prefers the current warning-days setting and supports the legacy key", () => {
  assert.deepEqual(
    readPersonalWarningDays({ subscriptionWarningDays: [5, 2] }, [1, 2, 3]),
    [5, 2],
  );
  assert.deepEqual(readPersonalWarningDays({ warningDays: [4] }, [1, 2]), [4]);
  assert.deepEqual(readPersonalWarningDays({}, [1, 2]), [1, 2]);
});

test("schedules at the same time of day before expiry", () => {
  const endDate = new Date("2026-11-22T14:30:00.000Z");
  assert.equal(
    momentOfDayMinusDays(endDate, 3).toISOString(),
    "2026-11-19T14:30:00.000Z",
  );
});

test("validates an expiring reminder against the configured days before expiry", () => {
  const endDate = new Date("2026-11-22T14:30:00.000Z");
  const reminderAt = new Date("2026-11-19T14:30:00.000Z");
  assert.equal(isReminderForCurrentExpiry(endDate, reminderAt, 3), true);
  assert.equal(
    isReminderForCurrentExpiry(
      endDate,
      new Date("2026-11-19T14:31:01.000Z"),
      3,
    ),
    false,
  );
  assert.equal(isReminderForCurrentExpiry(endDate, reminderAt, 2), false);
});

test("cancels a future schedule when its recipients are no longer enabled", () => {
  const now = new Date("2026-11-19T09:00:00.000Z");
  const existing = {
    managedBy: "subscription-expiry",
    scheduled: true,
    organizationEmail: "org@example.com",
    title: "اشتراك يقترب من الانتهاء",
    body: "تنبيه",
    sendAt: new Date("2026-11-22T09:00:00.000Z"),
    recipients: ["user-a", "user-b"],
  };
  assert.equal(shouldReplaceScheduledReminder(existing, null, now), true);
  assert.equal(
    shouldReplaceScheduledReminder(
      existing,
      {
        organizationEmail: "org@example.com",
        title: "اشتراك يقترب من الانتهاء",
        body: "تنبيه",
        sendAt: new Date("2026-11-22T09:00:00.000Z"),
        recipients: ["user-a"],
      },
      now,
    ),
    true,
  );
  assert.equal(
    shouldReplaceScheduledReminder(
      existing,
      {
        organizationEmail: "org@example.com",
        title: "اشتراك يقترب من الانتهاء",
        body: "تنبيه",
        sendAt: new Date("2026-11-22T09:00:00.000Z"),
        recipients: ["user-b", "user-a"],
      },
      now,
    ),
    false,
  );
});

test("replaces a legacy schedule without tenant-bound notification metadata", () => {
  assert.equal(
    shouldReplaceScheduledReminder(
      {
        managedBy: "subscription-expiry",
        scheduled: true,
        sendAt: new Date("2026-11-22T09:00:00.000Z"),
        recipients: ["user-a"],
      },
      {
        organizationEmail: "org@example.com",
        title: "اشتراك يقترب من الانتهاء",
        body: "تنبيه",
        sendAt: new Date("2026-11-22T09:00:00.000Z"),
        recipients: ["user-a"],
      },
      new Date("2026-11-19T09:00:00.000Z"),
    ),
    true,
  );
});

test("does not cancel a schedule whose send time has already arrived", () => {
  assert.equal(
    shouldReplaceScheduledReminder(
      {
        managedBy: "subscription-expiry",
        scheduled: true,
        sendAt: new Date("2026-11-19T08:59:00.000Z"),
        recipients: ["user-a"],
      },
      null,
      new Date("2026-11-19T09:00:00.000Z"),
    ),
    false,
  );
});

test("server persists OneSignal schedule IDs and reconciles changed preferences", () => {
  const source = fs.readFileSync(path.join(__dirname, "index.js"), "utf8");
  const handlerStart = source.indexOf(
    "exports.sendDailySubscriptionExpiryNotifications =",
  );
  const handlerEnd = source.indexOf("exports.sendTestNotification =", handlerStart);
  const handler = source.slice(handlerStart, handlerEnd);
  assert(handler.includes('managedBy: "subscription-expiry"'));
  assert(handler.includes("oneSignalIds"));
  assert(handler.includes("cancelScheduledMessage(messageId.trim())"));
  assert(handler.includes("cancelFutureSubscriptionSchedules(organizationEmail)"));
  assert(handler.includes("isReminderForCurrentExpiry("));
  assert(handler.includes("daysBefore: entry.daysBefore"));
  assert(handler.includes("subscriptionId: subscriptionDoc.id"));
  assert(handler.includes("subscription_id: reminder.subscriptionId"));
  assert(handler.includes("title: reminder.title"));
  assert(handler.includes("body: reminder.body"));
  assert(handler.includes("daysBefore: reminder.daysBefore ?? null"));
  assert(handler.includes("toDateValue(currentSubscription.endDate)"));
  assert(handler.includes("organizationEmail,"));
  assert(handler.includes("organization_email: organizationEmail"));
  assert(handler.includes("baghdadDateKey(remindAt) !== baghdadDateKey(now)"));
  const cancelStart = source.indexOf(
    "exports.cancelSelfOneSignalNotification =",
  );
  const cancelEnd = source.indexOf(
    "exports.sendOrganizationNotification =",
    cancelStart,
  );
  const cancelHandler = source.slice(cancelStart, cancelEnd);
  assert(cancelHandler.includes('.where("messageId", "==", messageId)'));
  assert(cancelHandler.includes("deleteScheduleMetadata()"));
});

test("sign-out cancels grouped expiry reminders that still target the device", () => {
  const source = fs.readFileSync(path.join(__dirname, "index.js"), "utf8");
  const handlerStart = source.indexOf(
    "exports.cancelSubscriptionExpirySchedulesForDevice =",
  );
  const handlerEnd = source.indexOf(
    "exports.sendOrganizationNotification =",
    handlerStart,
  );
  const handler = source.slice(handlerStart, handlerEnd);
  assert(handler.includes('.where("recipients", "array-contains", subscriptionId)'));
  assert(handler.includes('schedule.managedBy !== "subscription-expiry"'));
  assert(handler.includes("schedule.oneSignalIds"));
  assert(handler.includes("remainingRecipients"));
  assert(handler.includes("oneSignalIds: replacementMessageIds"));
  assert(handler.includes('"subscription_expired", "subscription_expiring"'));
  assert(handler.includes("toDateValue(subscriptionData.endDate)"));
  assert(handler.includes("replacementBody = daysBefore === null"));
  assert(handler.includes("scheduleDoc.ref.delete()"));

  const clientSource = fs.readFileSync(
    path.join(
      __dirname,
      "..",
      "lib",
      "core",
      "services",
      "notifications",
      "one_signal_notification_service.dart",
    ),
    "utf8",
  );
  assert(
    clientSource.includes(
      "httpsCallable('cancelSubscriptionExpirySchedulesForDevice')",
    ),
  );
});
