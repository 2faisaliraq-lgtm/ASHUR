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

test("subscription and date alerts are scheduled from Firestore writes", () => {
  const source = fs.readFileSync(path.join(__dirname, "index.js"), "utf8");
  const subscriptionStart = source.indexOf(
    "exports.scheduleSubscriptionAlertsOnWrite =",
  );
  const subscriptionEnd = source.indexOf(
    "async function rescheduleOrganizationSubscriptions",
    subscriptionStart,
  );
  const subscriptionHandler = source.slice(subscriptionStart, subscriptionEnd);
  assert(subscriptionHandler.includes("writeScheduledNotification"));
  assert(subscriptionHandler.includes('"subscription_alert_expired"'));
  assert(subscriptionHandler.includes('"subscription_alert_expiring_soon"'));
  assert(subscriptionHandler.includes('sourceAllowedStatuses: ["active", "expired"]'));
  assert(subscriptionHandler.includes("readPersonalWarningDays"));
  assert(subscriptionHandler.includes('.where("subscriptionId", "==", subscriptionId)'));
  assert(subscriptionHandler.includes('status: "cancelled"'));

  assert(source.includes('dateFields: ["dueDate", "scheduledDate"]'));
  assert(source.includes('dateFields: ["endDate", "dueDate"]'));
  assert(source.includes('dateFields: ["date", "dueDate"]'));
  assert(source.includes("rescheduleSubscriptionAlertsOnUserSettingsWrite"));
  assert(source.includes("rescheduleSubscriptionAlertsOnOrganizationSettingsWrite"));

  const cancelStart = source.indexOf(
    "exports.cancelSelfFirebaseNotification =",
  );
  const cancelEnd = source.indexOf(
    "exports.sendOrganizationNotification =",
    cancelStart,
  );
  const cancelHandler = source.slice(cancelStart, cancelEnd);
  assert(cancelHandler.includes("scheduleId"));
  assert(cancelHandler.includes("scheduledFirebaseNotifications"));
  assert(cancelHandler.includes("deleteScheduleMetadata()"));
});

test("scheduled notification delivery uses Cloud Tasks instead of periodic scans", () => {
  const source = fs.readFileSync(path.join(__dirname, "index.js"), "utf8");
  assert(source.includes('getFunctions().taskQueue("deliverScheduledFirebaseNotification")'));
  assert(source.includes("exports.deliverScheduledFirebaseNotification = onTaskDispatched("));
  assert(source.includes("enqueueScheduledNotificationTask(snapshot.ref.path, sendAt.getTime())"));
  assert(source.includes("getCurrentAlertRecipients("));
  assert(source.includes("schedule.recipientUserIds"));
  assert(source.includes("status: \"processing\""));
  assert(source.includes("sourceIsStillValid(schedule)"));
  assert(source.includes("...(settings.system || {})"));
  assert(!source.includes("exports.processScheduledFirebaseNotifications ="));
  assert(!source.includes("exports.processPeriodicFirebaseNotifications ="));
  assert(!source.includes("exports.sendDailySubscriptionExpiryNotifications ="));
});

test("pending records and schedules are backfilled once per organization", () => {
  const source = fs.readFileSync(path.join(__dirname, "index.js"), "utf8");
  const start = source.indexOf("async function ensureNotificationTaskBackfill");
  const end = source.indexOf("async function getCurrentAlertRecipients", start);
  const backfill = source.slice(start, end);
  assert(backfill.includes('doc("eventDrivenBackfill")'));
  assert(backfill.includes('status: "complete"'));
  assert(backfill.includes("handler.run("));
  assert(backfill.includes('where("status", "==", "pending")'));
  assert(backfill.includes("enqueueScheduledNotificationTask"));
});

test("scheduled user notifications recheck current preferences and device tokens", () => {
  const source = fs.readFileSync(path.join(__dirname, "index.js"), "utf8");
  const start = source.indexOf("async function resolveScheduledRecipients");
  const end = source.indexOf("async function writeScheduledNotification", start);
  const resolver = source.slice(start, end);
  assert(resolver.includes('"enableNotifications"'));
  assert(resolver.includes('"enablePushNotifications"'));
  assert(resolver.includes("currentTokens"));
  assert(resolver.includes("schedule.notificationKey"));

  const clientSource = fs.readFileSync(
    path.join(
      __dirname,
      "..",
      "lib",
      "core",
      "services",
      "notifications",
      "firebase_notification_service.dart",
    ),
    "utf8",
  );
  assert(
    clientSource.includes(
      "httpsCallable('cancelSubscriptionExpirySchedulesForDevice')",
    ),
  );
});
