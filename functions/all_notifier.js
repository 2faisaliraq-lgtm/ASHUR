const admin = require("firebase-admin");

const FIRESTORE_PAGE_SIZE = 10;
const NOTIFICATION_SCHEDULES_COLLECTION = "notificationSchedules";
const SUBSCRIPTION_WARNING_DAYS_KEY = "subscriptionWarningDays";
const LEGACY_WARNING_DAYS_KEY = "warningDays";
const MAX_WARNING_DAYS = 7;

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function normalizeOrganizationEmail(email) {
  if (typeof email !== "string") return "";
  const parts = email.trim().toLowerCase().split("@");
  if (parts.length !== 2 || !parts[0] || !parts[1]) return "";
  const [local, domain] = parts;
  let normalizedLocal = local;
  if (["gmail.com", "googlemail.com"].includes(domain)) {
    normalizedLocal = normalizedLocal.replace(/\./g, "");
  }
  if (
    [
      "gmail.com",
      "googlemail.com",
      "outlook.com",
      "hotmail.com",
      "live.com",
      "yahoo.com",
      "icloud.com",
      "me.com",
    ].includes(domain)
  ) {
    normalizedLocal = normalizedLocal.split("+")[0];
  }
  return `${normalizedLocal}@${domain}`;
}

function toDate(value) {
  if (value && typeof value.toDate === "function") return value.toDate();
  if (value instanceof Date) return value;
  if (typeof value === "string" || typeof value === "number") {
    const date = new Date(value);
    return Number.isNaN(date.getTime()) ? null : date;
  }
  return null;
}

function baghdadDateParts(date) {
  if (!(date instanceof Date) || Number.isNaN(date.getTime())) {
    throw new TypeError("Expected a valid Date");
  }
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

function utcDay(date) {
  const { year, month, day } = baghdadDateParts(date);
  return Date.UTC(year, month - 1, day);
}

function asBool(value, fallback = false) {
  if (value === undefined || value === null) return fallback;
  return value === true || String(value).toLowerCase() === "true";
}

function parseWarningDays(value, fallback = [1, 2, 3]) {
  if (value === undefined) return [...fallback];
  if (value === null) return [];
  let parsed = value;
  if (typeof parsed === "string") {
    try {
      parsed = JSON.parse(parsed);
    } catch (_error) {
      parsed = parsed.replace(/^\[/, "").replace(/\]$/, "").split(",");
    }
  }
  if (!Array.isArray(parsed)) return [...fallback];
  return [
    ...new Set(
      parsed
        .map((day) => Number.parseInt(String(day).trim(), 10))
        .filter((day) => Number.isInteger(day) && day > 0),
    ),
  ];
}

const notificationPreferenceAliases = {
  invoice_overdue: "invoice_alert_overdue",
  invoice_unpaid: "invoice_alert_unpaid",
  inventory_alert_out_of_stock: "inventory_alert_out_of_stock",
  inventory_alert_low_stock: "inventory_alert_low_stock",
  inventory_out_of_stock: "inventory_alert_out_of_stock",
  inventory_low_stock: "inventory_alert_low_stock",
  subscription_alert_expired: "subscription_alert_expired",
  subscription_alert_expiring_soon: "subscription_alert_expiring_soon",
  customer_alert_high_debt: "customer_alert_high_debt",
  customer_alert_credit_limit: "customer_alert_credit_limit",
  maintenance_alert_overdue: "maintenance_alert_overdue",
  maintenance_alert_urgent: "maintenance_alert_urgent",
  rental_alert_expired: "rental_alert_expired",
  rental_alert_expiring_soon: "rental_alert_expiring_soon",
  expenses_alert_pending: "expenses_alert_pending",
};

function eligiblePlayerIds(users, userSettingsById, typeKey) {
  const ids = new Set();
  for (const user of users) {
    const data = user.data || {};
    if (data.isActive === false || data.notificationEnabled === false) continue;
    const settings = userSettingsById.get(user.id) || {};
    // ⚠️ الإصلاح: الإشعارات الشخصية معطلة افتراضياً (false) — كان الافتراضي
    // true يسبب إرسال إشعارات لمستخدمين معطلين أو لم يفعلوها أبداً.
    if (
      !asBool(settings.enableNotifications, false) ||
      !asBool(settings.enablePushNotifications, false)
    )
      continue;
    const categoryPreferenceKey = typeKey.startsWith("customer_")
      ? "enableCustomerEventNotifications"
      : typeKey.startsWith("user_")
        ? "enableUserEventNotifications"
        : null;
    if (
      categoryPreferenceKey &&
      !asBool(settings[categoryPreferenceKey], true)
    ) {
      continue;
    }
    const preferenceKey = notificationPreferenceAliases[typeKey] || typeKey;
    const preferredValue = settings[preferenceKey] ?? settings[typeKey];
    if (!asBool(preferredValue, false)) continue;
    const single = data.fcmToken;
    if (typeof single === "string" && single.trim()) ids.add(single.trim());
    if (Array.isArray(data.fcmTokens)) {
      for (const id of data.fcmTokens) {
        if (typeof id === "string" && id.trim()) ids.add(id.trim());
      }
    }
  }
  return ids;
}

async function sendFirebase(ids, notification, _apiKey, sendAfter) {
  const allIds = Array.from(ids);
  if (allIds.length === 0) return;
  const orgEmail = notification.data?.organization_email;
  if (sendAfter && orgEmail) {
    const type = notification.data?.type || "notification";
    const entityId = notification.data?.subscription_id || "scheduled";
    const scheduleId = `all_${type}_${entityId}_${sendAfter.getTime()}`;
    await admin.firestore()
      .collection(orgEmail)
      .doc("system")
      .collection(NOTIFICATION_SCHEDULES_COLLECTION)
      .doc(scheduleId)
      .set({
        status: "pending",
        scheduled: true,
        recipients: allIds,
        title: notification.title,
        body: notification.body,
        type,
        data: notification.data,
        scheduledAt: admin.firestore.Timestamp.fromDate(sendAfter),
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      }, { merge: true });
    return;
  }
  for (let index = 0; index < allIds.length; index += 500) {
    const batch = allIds.slice(index, index + 500);
    await admin.messaging().sendEachForMulticast({
      tokens: batch,
      notification: { title: notification.title, body: notification.body },
      data: Object.fromEntries(Object.entries(notification.data || {}).map(([key, value]) => [key, String(value)])),
      android: { priority: "high", notification: { channelId: "ashur_notifications", sound: "default" } },
      apns: { payload: { aps: { sound: "default" } } },
    });
    await sleep(1000);
  }
}

const userSettingsCache = new Map();

async function readUsersAndSettings(db, organizationEmail) {
  const cached = userSettingsCache.get(organizationEmail);
  if (cached) return cached;

  const snapshot = await db
    .collection(organizationEmail)
    .doc("users")
    .collection("users")
    .get();
  const users = snapshot.docs.map((doc) => ({ id: doc.id, data: doc.data() }));
  const settingsById = new Map();
  const usersCollection = db
    .collection(organizationEmail)
    .doc("users")
    .collection("users");
  for (let index = 0; index < users.length; index += 10) {
    const userBatch = users.slice(index, index + 10);
    const settingsDocs = await Promise.all(
      userBatch.map((user) =>
        usersCollection
          .doc(user.id)
          .collection("notification_settings")
          .doc("settings")
          .get(),
      ),
    );
    settingsDocs.forEach((settingsDoc, offset) => {
      if (settingsDoc.exists)
        settingsById.set(userBatch[offset].id, settingsDoc.data());
    });
    await sleep(1000);
  }
  const result = { users, settingsById };
  userSettingsCache.set(organizationEmail, result);
  return result;
}

async function getPlayerIds(db, orgEmail, typeKey) {
  const { users, settingsById } = await readUsersAndSettings(db, orgEmail);
  return eligiblePlayerIds(users, settingsById, typeKey);
}

async function sendOncePerDay(db, orgEmail, itemId, type, dateKey, send) {
  const scheduleRef = db
    .collection(orgEmail)
    .doc("system")
    .collection(NOTIFICATION_SCHEDULES_COLLECTION)
    .doc(`${type}_${itemId}_${dateKey}`);
  const claimed = await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(scheduleRef);
    if (snapshot.exists) return false;
    transaction.create(scheduleRef, {
      type,
      status: "sending",
      startedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return true;
  });
  if (!claimed) return false;
  try {
    await send();
    await scheduleRef.set(
      {
        type,
        status: "sent",
        sentAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
    return true;
  } catch (error) {
    await scheduleRef.delete();
    throw error;
  }
}

async function processSubscriptions(
  db,
  orgEmail,
  users,
  settingsById,
  apiKey,
  totals,
) {
  const organizationSettingsSnapshot = await db
    .collection(orgEmail)
    .doc("settings")
    .collection("settings")
    .get();
  const organizationSettings = {};
  for (const settingDoc of organizationSettingsSnapshot.docs) {
    const setting = settingDoc.data();
    if (setting.category === "subscriptions" && setting.key) {
      organizationSettings[setting.key] = setting.value;
    }
  }
  const organizationWarningDays = parseWarningDays(
    organizationSettings[SUBSCRIPTION_WARNING_DAYS_KEY],
  );
  const alertsEnabled = asBool(
    organizationSettings.subscriptionAlertsEnabled,
    true,
  );
  const renewalEnabled = asBool(
    organizationSettings.subscriptionAlertRenewalEnabled,
    true,
  );
  const expiredEnabled = asBool(
    organizationSettings.subscriptionAlertExpiredEnabled,
    true,
  );
  const latestAlertsEnabled = alertsEnabled;
  const latestRenewalEnabled = renewalEnabled;
  const latestExpiredEnabled = expiredEnabled;
  const latestPushEnabled = asBool(
    organizationSettings.subscriptionAlertPushEnabled,
    true,
  );
  const latestWarningDays = organizationWarningDays;
  const latestUsersSnapshot = await db
    .collection(orgEmail)
    .doc("users")
    .collection("users")
    .get();
  const latestSettingsById = new Map();
  for (const userDoc of latestUsersSnapshot.docs) {
    const settingsDoc = await userDoc.ref
      .collection("notification_settings")
      .doc("settings")
      .get();
    if (settingsDoc.exists) {
      latestSettingsById.set(userDoc.id, settingsDoc.data() || {});
    }
  }

  let lastDocument = null;
  while (true) {
    let query = db.collectionGroup("subscriptions").limit(FIRESTORE_PAGE_SIZE);
    if (lastDocument) query = query.startAfter(lastDocument);
    const page = await query.get();
    if (page.empty) break;
    lastDocument = page.docs[page.docs.length - 1];

    for (const doc of page.docs) {
      const item = doc.data();
      if (normalizeOrganizationEmail(item.organizationEmail || "") !== orgEmail)
        continue;
      try {
        const endDate = toDate(item.endDate);
        if (
          !endDate ||
          ["cancelled", "suspended", "pending"].includes(item.status)
        )
          continue;
        const daysRemaining = Math.round(
          (utcDay(endDate) - utcDay(new Date())) / 86400000,
        );
        // ✅ الحساب بالساعة والدقيقة: لحظة التذكير = وقت الانتهاء - أيام
        // التحذير (نفس الساعة والدقيقة)، والإشعار يُرسل عبر send_after.
        const remindMomentFor = (daysBefore) =>
          new Date(endDate.getTime() - daysBefore * 86400000);
        const dateKey = utcDay(new Date()).toString();
        if (endDate.getTime() <= Date.now() || item.status === "expired") {
          // ✅ لا يُرسل إشعار الانتهاء قبل بلوغ لحظة الاستحقاق نفسها
          // (الحالة هنا تعني أن اللحظة بلوغت أو تجاوزت).
          if (
            !latestAlertsEnabled ||
            !latestPushEnabled ||
            !latestExpiredEnabled
          ) continue;
          const latestUsers = latestUsersSnapshot.docs.map((userDoc) => ({
            id: userDoc.id,
            data: userDoc.data(),
          }));
          const recipients = eligiblePlayerIds(
            latestUsers,
            latestSettingsById,
            "subscription_alert_expired",
          );
          if (recipients.size === 0) continue;
          await sendOncePerDay(
            db,
            orgEmail,
            doc.id,
            "subscription_alert_expired",
            dateKey,
            () =>
              sendFirebase(
                recipients,
                {
                  title: "انتهى الاشتراك",
                  body: `انتهى اشتراك ${item.customerName || "المشترك"} (${item.name || ""}). يرجى مراجعة التجديد.`,
                  data: {
                    type: "subscription_alert_expired",
                    subscription_id: doc.id || "",
                    organization_email: orgEmail,
                  },
                },
                apiKey,
              ),
          );
        } else if (
          latestAlertsEnabled &&
          latestPushEnabled &&
          latestRenewalEnabled &&
          item.status === "active"
        ) {
          const recipients = new Set();
          // لحظة التذكير الدقيقة لهذا الاشتراك (إن حان وقتها مستقبلاً).
          let remindMoment = null;
          let remindDaysBefore = null;
          const latestUsers = latestUsersSnapshot.docs.map((userDoc) => ({
            id: userDoc.id,
            data: userDoc.data(),
          }));
          for (const user of latestUsers) {
            const userSettings = latestSettingsById.get(user.id) || {};
            if (
              user.data?.isActive === false ||
              user.data?.notificationEnabled === false ||
              !asBool(userSettings.enableNotifications, false) ||
              !asBool(userSettings.enablePushNotifications, false) ||
              !asBool(userSettings.subscription_alert_expiring_soon, false)
            ) {
              continue;
            }
            const hasNewPersonalDays = Object.prototype.hasOwnProperty.call(
              userSettings,
              SUBSCRIPTION_WARNING_DAYS_KEY,
            );
            const hasLegacyPersonalDays = Object.prototype.hasOwnProperty.call(
              userSettings,
              LEGACY_WARNING_DAYS_KEY,
            );
            const personalDays = hasNewPersonalDays
              ? userSettings[SUBSCRIPTION_WARNING_DAYS_KEY]
              : hasLegacyPersonalDays
                ? userSettings[LEGACY_WARNING_DAYS_KEY]
                : undefined;
            const userDays = parseWarningDays(
              personalDays,
              latestWarningDays,
            );
            const momentForUser = (daysBefore) => {
              const moment = remindMomentFor(daysBefore);
              return moment.getTime() > Date.now() ? moment : null;
            };
            // التذكير عند أقرب لحظة تذكير مستقبلية تطابق أيام المستخدم.
            let userMoment = null;
            let userDay = null;
            for (const daysBefore of userDays) {
              const moment = momentForUser(daysBefore);
              if (!moment) continue;
              if (!userMoment || moment < userMoment) {
                userMoment = moment;
                userDay = daysBefore;
              }
            }
            if (!userMoment) continue;
            if (
              !remindMoment ||
              userMoment.getTime() < remindMoment.getTime()
            ) {
              remindMoment = userMoment;
              remindDaysBefore = userDay;
            }
            const deviceIds = [
              ...(typeof user.data.fcmToken === "string"
                ? [user.data.fcmToken.trim()]
                : []),
              ...(Array.isArray(user.data.fcmTokens)
                ? user.data.fcmTokens
                    .filter((playerId) => typeof playerId === "string")
                    .map((playerId) => playerId.trim())
                : []),
            ];
            for (const playerId of deviceIds) {
              if (playerId) recipients.add(playerId);
            }
          }
          if (recipients.size === 0 || !remindMoment) continue;
          // ✅ مفتاح فريد لكل لحظة تذكير دقيقة (ساعة/دقيقة) بدل المفتاح
          // اليومي، حتى يُجدول التذكير عند اللحظة نفسها بالضبط ولا يُرسل
          // مبكراً في يوم سابق. لو جُدّد الاشتراك يتغير وقت الانتهاء فيختفي
          // المفتاح القديم وتُحسب لحظة جديدة.
          const momentKey = remindMoment.toISOString();
          await sendOncePerDay(
            db,
            orgEmail,
            doc.id,
            "subscription_alert_expiring_soon",
            momentKey,
            () =>
              sendFirebase(
                recipients,
                {
                  title: "تذكير بانتهاء الاشتراك",
                  body: `باقي ${remindDaysBefore} يوم على انتهاء اشتراك ${item.customerName || "المشترك"} (${item.name || ""}).`,
                  data: {
                    type: "subscription_alert_expiring_soon",
                    subscription_id: doc.id || "",
                    organization_email: orgEmail,
                  },
                },
                apiKey,
                remindMoment,
              ),
          );
        }
        totals.scanned++;
      } catch (error) {
        console.error(`Failed subscription ${doc.ref.path}:`, error.message);
        totals.errors++;
      }
    }
    await sleep(1000);
    if (page.size < FIRESTORE_PAGE_SIZE) break;
  }
}

async function processCustomers(
  db,
  orgEmail,
  users,
  settingsById,
  apiKey,
  totals,
) {
  let lastDocument = null;
  while (true) {
    let query = db.collectionGroup("customers").limit(FIRESTORE_PAGE_SIZE);
    if (lastDocument) query = query.startAfter(lastDocument);
    const page = await query.get();
    if (page.empty) break;
    lastDocument = page.docs[page.docs.length - 1];

    for (const doc of page.docs) {
      const item = doc.data();
      if (normalizeOrganizationEmail(item.organizationEmail || "") !== orgEmail)
        continue;
      try {
        const creditLimit = item.creditLimit;
        const totalDebt = item.totalDebt || 0;
        if (
          totalDebt > 0 &&
          creditLimit != null &&
          creditLimit > 0 &&
          totalDebt > creditLimit
        ) {
          const recipients = eligiblePlayerIds(
            users,
            settingsById,
            "customer_alert_credit_limit",
          );
          await sendOncePerDay(
            db,
            orgEmail,
            doc.id,
            "customer_alert_credit_limit",
            utcDay(new Date()).toString(),
            () =>
              sendFirebase(
                recipients,
                {
                  title: "تجاوز حد الائتمان",
                  body: `العميل "${item.name || item.customerName || ""}" تجاوز حد الائتمان (${creditLimit}). إجمالي الدين: ${totalDebt.toFixed(0)} د.ع`,
                  data: {
                    type: "customer_alert_credit_limit",
                    customer_id: doc.id || "",
                    organization_email: orgEmail,
                  },
                },
                apiKey,
              ),
          );
        } else if (totalDebt > 0) {
          const recipients = eligiblePlayerIds(
            users,
            settingsById,
            "customer_alert_high_debt",
          );
          await sendOncePerDay(
            db,
            orgEmail,
            doc.id,
            "customer_alert_high_debt",
            utcDay(new Date()).toString(),
            () =>
              sendFirebase(
                recipients,
                {
                  title: "ديون عميل مرتفعة",
                  body: `العميل "${item.name || item.customerName || ""}" عليه ديون بقيمة ${totalDebt.toFixed(0)} د.ع`,
                  data: {
                    type: "customer_alert_high_debt",
                    customer_id: doc.id || "",
                    organization_email: orgEmail,
                  },
                },
                apiKey,
              ),
          );
        }
        totals.scanned++;
      } catch (error) {
        console.error(`Failed customer ${doc.ref.path}:`, error.message);
        totals.errors++;
      }
    }
    await sleep(1000);
    if (page.size < FIRESTORE_PAGE_SIZE) break;
  }
}

async function processMaintenance(
  db,
  orgEmail,
  users,
  settingsById,
  apiKey,
  totals,
) {
  let lastDocument = null;
  while (true) {
    let query = db.collectionGroup("maintenance").limit(FIRESTORE_PAGE_SIZE);
    if (lastDocument) query = query.startAfter(lastDocument);
    const page = await query.get();
    if (page.empty) break;
    lastDocument = page.docs[page.docs.length - 1];

    for (const doc of page.docs) {
      const item = doc.data();
      if (normalizeOrganizationEmail(item.organizationEmail || "") !== orgEmail)
        continue;
      try {
        const dueDate = toDate(item.dueDate || item.scheduledDate);
        if (!dueDate) continue;
        const daysRemaining = Math.round(
          (utcDay(dueDate) - utcDay(new Date())) / 86400000,
        );
        const type =
          daysRemaining < 0
            ? "maintenance_alert_overdue"
            : "maintenance_alert_urgent";
        if (daysRemaining < 0 || daysRemaining <= MAX_WARNING_DAYS) {
          const recipients = eligiblePlayerIds(users, settingsById, type);
          await sendOncePerDay(
            db,
            orgEmail,
            doc.id,
            type,
            utcDay(new Date()).toString(),
            () =>
              sendFirebase(
                recipients,
                {
                  title: daysRemaining < 0 ? "صيانة متأخرة" : "صيانة قادمة",
                  body:
                    daysRemaining < 0
                      ? `طلب الصيانة "${item.title || ""}" للعميل ${item.customerName || ""} متأخر عن موعده المحدد`
                      : `طلب الصيانة "${item.title || ""}" للعميل ${item.customerName || ""} سيستحق خلال ${daysRemaining} يوم`,
                  data: {
                    type,
                    maintenance_id: doc.id || "",
                    organization_email: orgEmail,
                  },
                },
                apiKey,
              ),
          );
        }
        totals.scanned++;
      } catch (error) {
        console.error(`Failed maintenance ${doc.ref.path}:`, error.message);
        totals.errors++;
      }
    }
    await sleep(1000);
    if (page.size < FIRESTORE_PAGE_SIZE) break;
  }
}

async function processRentals(
  db,
  orgEmail,
  users,
  settingsById,
  apiKey,
  totals,
) {
  let lastDocument = null;
  while (true) {
    let query = db.collectionGroup("rentals").limit(FIRESTORE_PAGE_SIZE);
    if (lastDocument) query = query.startAfter(lastDocument);
    const page = await query.get();
    if (page.empty) break;
    lastDocument = page.docs[page.docs.length - 1];

    for (const doc of page.docs) {
      const item = doc.data();
      if (normalizeOrganizationEmail(item.organizationEmail || "") !== orgEmail)
        continue;
      try {
        const endDate = toDate(item.endDate || item.dueDate);
        if (!endDate) continue;
        const daysRemaining = Math.round(
          (utcDay(endDate) - utcDay(new Date())) / 86400000,
        );
        const type =
          daysRemaining < 0
            ? "rental_alert_expired"
            : "rental_alert_expiring_soon";
        if (daysRemaining < 0 || daysRemaining <= MAX_WARNING_DAYS) {
          const recipients = eligiblePlayerIds(users, settingsById, type);
          await sendOncePerDay(
            db,
            orgEmail,
            doc.id,
            type,
            utcDay(new Date()).toString(),
            () =>
              sendFirebase(
                recipients,
                {
                  title:
                    daysRemaining < 0
                      ? "تأجير متأخر"
                      : "قرب انتهاء عقد التأجير",
                  body:
                    daysRemaining < 0
                      ? `عقد تأجير "${item.itemName || ""}" للمستأجر "${item.renterName || item.customerName || ""}" متأخر عن موعد الإرجاع`
                      : `عقد تأجير "${item.itemName || ""}" للمستأجر "${item.renterName || item.customerName || ""}" سينتهي خلال ${daysRemaining} يوم`,
                  data: {
                    type,
                    rental_id: doc.id || "",
                    organization_email: orgEmail,
                  },
                },
                apiKey,
              ),
          );
        }
        totals.scanned++;
      } catch (error) {
        console.error(`Failed rental ${doc.ref.path}:`, error.message);
        totals.errors++;
      }
    }
    await sleep(1000);
    if (page.size < FIRESTORE_PAGE_SIZE) break;
  }
}

async function processExpenses(
  db,
  orgEmail,
  users,
  settingsById,
  apiKey,
  totals,
) {
  let lastDocument = null;
  while (true) {
    let query = db.collectionGroup("expenses").limit(FIRESTORE_PAGE_SIZE);
    if (lastDocument) query = query.startAfter(lastDocument);
    const page = await query.get();
    if (page.empty) break;
    lastDocument = page.docs[page.docs.length - 1];

    for (const doc of page.docs) {
      const item = doc.data();
      if (normalizeOrganizationEmail(item.organizationEmail || "") !== orgEmail)
        continue;
      try {
        const dueDate = toDate(item.date || item.dueDate);
        if (!dueDate) continue;
        const daysRemaining = Math.round(
          (utcDay(dueDate) - utcDay(new Date())) / 86400000,
        );
        if (daysRemaining <= MAX_WARNING_DAYS) {
          const recipients = eligiblePlayerIds(
            users,
            settingsById,
            "expenses_alert_pending",
          );
          await sendOncePerDay(
            db,
            orgEmail,
            doc.id,
            "expenses_alert_pending",
            utcDay(new Date()).toString(),
            () =>
              sendFirebase(
                recipients,
                {
                  title: daysRemaining < 0 ? "مصروف متأخر" : "مصروف مستحق",
                  body:
                    daysRemaining < 0
                      ? `مصروف "${item.title || item.category || ""}" بقيمة ${(item.amount || 0).toFixed(0)} د.ع متأخر عن موعده`
                      : `مصروف "${item.title || item.category || ""}" بقيمة ${(item.amount || 0).toFixed(0)} د.ع مستحق خلال ${daysRemaining} يوم`,
                  data: {
                    type: "expenses_alert_pending",
                    expense_id: doc.id || "",
                    organization_email: orgEmail,
                  },
                },
                apiKey,
              ),
          );
        }
        totals.scanned++;
      } catch (error) {
        console.error(`Failed expense ${doc.ref.path}:`, error.message);
        totals.errors++;
      }
    }
    await sleep(1000);
    if (page.size < FIRESTORE_PAGE_SIZE) break;
  }
}

async function run() {
  if (!admin.apps.length)
    admin.initializeApp({ credential: admin.credential.applicationDefault() });
  const db = admin.firestore();
  const today = new Date();

  let grandTotals = {
    scanned: 0,
    sent: 0,
    skipped: 0,
    no_recipients: 0,
    duplicate: 0,
    errors: 0,
  };

  const orgEmails = new Set();

  const sectionProcessors = [
    {
      name: "subscriptions",
      fn: processSubscriptions,
      typeKeys: [
        "subscription_alert_expired",
        "subscription_alert_expiring_soon",
      ],
    },
    {
      name: "customers",
      fn: processCustomers,
      typeKeys: ["customer_alert_high_debt", "customer_alert_credit_limit"],
    },
    {
      name: "maintenance",
      fn: processMaintenance,
      typeKeys: ["maintenance_alert_overdue", "maintenance_alert_urgent"],
    },
    {
      name: "rentals",
      fn: processRentals,
      typeKeys: ["rental_alert_expired", "rental_alert_expiring_soon"],
    },
    {
      name: "expenses",
      fn: processExpenses,
      typeKeys: ["expenses_alert_pending"],
    },
  ];

  for (const section of sectionProcessors) {
    let lastDocument = null;
    while (true) {
      let query = db.collectionGroup(section.name).limit(FIRESTORE_PAGE_SIZE);
      if (lastDocument) query = query.startAfter(lastDocument);
      const page = await query.get();
      if (page.empty) break;
      lastDocument = page.docs[page.docs.length - 1];

      for (const doc of page.docs) {
        const item = doc.data();
        const oe = normalizeOrganizationEmail(item.organizationEmail || "");
        if (!oe.includes("@")) continue;
        orgEmails.add(oe);
      }

      await sleep(1000);
      if (page.size < FIRESTORE_PAGE_SIZE) break;
    }
  }

  for (const orgEmail of orgEmails) {
    await sleep(5000);
    const { users, settingsById } = await readUsersAndSettings(db, orgEmail);
    const totals = {
      scanned: 0,
      sent: 0,
      skipped: 0,
      no_recipients: 0,
      duplicate: 0,
      errors: 0,
    };

    for (const section of sectionProcessors) {
      await section.fn(db, orgEmail, users, settingsById, null, totals);
    }

    grandTotals.scanned += totals.scanned;
    grandTotals.errors += totals.errors;
  }

  console.log("All notifications run completed", grandTotals);
}

if (require.main === module) {
  run().catch((error) => {
    console.error("All notifications job failed:", error);
    process.exitCode = 1;
  });
}

module.exports = {
  normalizeOrganizationEmail,
  toDate,
  utcDay,
  asBool,
  eligiblePlayerIds,
  notificationPreferenceAliases,
};
