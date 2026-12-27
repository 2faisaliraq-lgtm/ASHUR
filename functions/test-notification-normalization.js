const assert = require("assert");
const fs = require("fs");
const path = require("path");
const {
  normalizeOrganizationEmail,
  getRecipientPlayerIds,
  canPerformNotificationAction,
  canPerformActingNotificationAction,
  isSettingEnabled,
  notificationCategoryPreferenceKey,
  notificationPreferenceKeyForType,
  personalAlertPreferenceKey,
} = require("./notification_utils");
const {
  eligiblePlayerIds: allNotifierRecipients,
  notificationPreferenceAliases: allNotifierAliases,
} = require("./all_notifier");
const {
  eligiblePlayerIds: queuedRecipients,
  isDeliveredNotificationHistory,
  notificationPreferenceAliases: queuedAliases,
  notificationPreferenceKeysByType: queuedPreferenceKeys,
} = require("./queue_processor");

assert.strictEqual(isDeliveredNotificationHistory({ receiversCount: 0 }), true);
assert.strictEqual(isDeliveredNotificationHistory({ deliveryStatus: "sent" }), true);
assert.strictEqual(isDeliveredNotificationHistory({ deliveryStatus: "pending" }), false);

const allowedNotificationTypes = new Set([
  "invoice_created", "invoice_updated", "invoice_deleted", "invoice_paid",
  "invoice_cash", "customer_cash_invoice", "inventory_product_created",
  "inventory_product_deleted", "inventory_quantity_updated", "customer_created",
  "customer_updated", "customer_deleted", "customer_zero_balance",
  "maintenance_created", "maintenance_updated", "maintenance_deleted",
  "maintenance_completed", "rental_created", "rental_updated", "rental_deleted",
  "rental_returned", "expense_created", "expense_updated", "expense_deleted",
  "subscription_created", "subscription_updated", "subscription_deleted",
  "subscription_renewed", "user_created", "user_updated", "user_deleted",
  "user_status_changed",
]);
const preferenceKeys = {
  invoice_created: "invoice_notify_new", invoice_updated: "invoice_notify_updated",
  invoice_deleted: "invoice_notify_deleted", invoice_paid: "invoice_notify_paid",
  invoice_cash: "invoice_notify_cash", customer_cash_invoice: "customer_notify_cash_invoice",
  inventory_product_created: "inventory_notify_new", inventory_product_deleted: "inventory_notify_deleted",
  inventory_quantity_updated: "inventory_notify_quantity_update", customer_created: "customer_notify_new",
  customer_updated: "customer_notify_updated", customer_deleted: "customer_notify_deleted",
  customer_zero_balance: "customer_notify_zero_balance", maintenance_created: "maintenance_notify_new",
  maintenance_updated: "maintenance_notify_updated", maintenance_deleted: "maintenance_notify_deleted",
  maintenance_completed: "maintenance_notify_completed", rental_created: "rental_notify_new",
  rental_updated: "rental_notify_updated", rental_deleted: "rental_notify_deleted",
  rental_returned: "rental_notify_returned", expense_created: "expenses_notify_new",
  expense_updated: "expenses_notify_updated", expense_deleted: "expenses_notify_deleted",
  subscription_created: "subscription_notify_new", subscription_updated: "subscription_notify_updated",
  subscription_deleted: "subscription_notify_deleted", subscription_renewed: "subscription_notify_renewed",
  user_created: "user_notify_new", user_updated: "user_notify_updated",
  user_deleted: "user_notify_deleted", user_status_changed: "user_notify_status",
};
const emittedTypes = [
  "invoice_created", "invoice_updated", "invoice_deleted", "invoice_paid",
  "invoice_cash", "customer_cash_invoice", "customer_updated", "customer_deleted",
  "subscription_created", "subscription_deleted",
  "subscription_renewed", "expense_created", "expense_updated", "expense_deleted",
  "inventory_product_created", "inventory_product_deleted", "inventory_quantity_updated",
  "maintenance_created", "maintenance_updated", "maintenance_deleted", "rental_created",
  "rental_updated", "rental_deleted", "user_created", "user_updated", "user_deleted",
  "user_status_changed",
];
assert(emittedTypes.every((type) => allowedNotificationTypes.has(type)));
assert(emittedTypes.every((type) => preferenceKeys[type]));
assert([...allowedNotificationTypes].every((type) => preferenceKeys[type]));
assert.strictEqual(notificationPreferenceKeyForType("customer"), "customer_notify_new");
assert.strictEqual(notificationPreferenceKeyForType("user"), "user_notify_new");
assert.strictEqual(notificationPreferenceKeyForType("invoice_overdue"), "invoice_alert_overdue");
assert.strictEqual(notificationPreferenceKeyForType("expense_pending"), "expenses_alert_pending");
console.log("Notification type and preference mapping checks passed.");

assert.strictEqual(
  normalizeOrganizationEmail(" A.Hmed+work@Gmail.com "),
  "ahmed@gmail.com",
);
assert.strictEqual(
  normalizeOrganizationEmail("User+team@outlook.com"),
  "user@outlook.com",
);
assert.strictEqual(
  normalizeOrganizationEmail("user.name@example.com"),
  "user.name@example.com",
);
assert.strictEqual(normalizeOrganizationEmail("not-an-email"), "");
console.log("Organization email normalization checks passed.");

const recipients = getRecipientPlayerIds([
  { id: "actor", data: { fcmToken: "actor-old", fcmTokens: ["actor-old", "actor-new"] } },
  { id: "switchedActor", data: { fcmTokens: ["role-device"] } },
  { id: "enabled", data: { fcmToken: "recipient-device" } },
  { id: "optedOut", data: { fcmTokens: ["disabled-device"], notificationEnabled: false } },
], new Set(["actor", "switchedActor"]), new Set(["optedOut"]));
assert.deepStrictEqual([...recipients].sort(), ["recipient-device"]);
const optedOutAndActor = getRecipientPlayerIds([
  { id: "actor", data: { fcmTokens: ["actor-device"], notificationEnabled: false } },
  { id: "recipient", data: { fcmToken: "recipient-device" } },
], new Set(), new Set(["actor"]));
assert.deepStrictEqual([...optedOutAndActor], ["recipient-device"]);
assert.deepStrictEqual(
  [...getRecipientPlayerIds([
    { id: "actor", data: { fcmToken: "only-device" } },
  ], new Set(["actor"]))],
  [],
);
console.log("Recipient filtering checks passed.");

const roles = new Map([
  ["cashier", { isActive: true, permissions: ["invoices_cash_manage"] }],
  ["disabled-role", { isActive: false, permissions: ["customers_delete"] }],
]);
assert.strictEqual(canPerformNotificationAction({ roleIds: ["cashier"] }, roles, ["invoices_cash_manage"]), true);
assert.strictEqual(canPerformNotificationAction({ roleIds: ["cashier"] }, roles, ["customers_delete"]), false);
assert.strictEqual(canPerformNotificationAction({ roleIds: ["disabled-role"] }, roles, ["customers_delete"]), false);
assert.strictEqual(canPerformNotificationAction({ customPermissions: ["customers_edit"] }, roles, ["customers_edit"]), true);
assert.strictEqual(canPerformActingNotificationAction(
  { roleIds: ["cashier"] }, { roleIds: ["cashier"] }, roles,
  ["invoices_cash_manage"], true,
), true);
assert.strictEqual(canPerformActingNotificationAction(
  { roleIds: ["cashier"] }, { roleIds: ["disabled-role"] }, roles,
  ["invoices_cash_manage"], true,
), false);
assert.strictEqual(canPerformActingNotificationAction(
  { roleIds: ["cashier"] }, { roleIds: ["disabled-role"] }, roles,
  ["invoices_cash_manage"], false,
), true);
assert.strictEqual(isSettingEnabled({ toggle: "false" }, "toggle", true), false);
assert.strictEqual(isSettingEnabled({}, "missing", true), true);
assert.strictEqual(notificationCategoryPreferenceKey("customer_created"), "enableCustomerEventNotifications");
assert.strictEqual(notificationCategoryPreferenceKey("user_status_changed"), "enableUserEventNotifications");
assert.strictEqual(notificationCategoryPreferenceKey("invoice_created"), null);
assert.strictEqual(personalAlertPreferenceKey("customer_high_debt"), "customer_alert_high_debt");
assert.strictEqual(personalAlertPreferenceKey("inventory_low_stock"), "inventory_alert_low_stock");

const categoryTestUsers = [
  { id: "member-1", data: { fcmToken: "player-1" } },
];
const baseCategorySettings = {
  enableNotifications: true,
  enablePushNotifications: true,
  customerAlertOverdueCreditEnabled: true,
  user_notify_new: true,
};
for (const recipientFilter of [allNotifierRecipients, queuedRecipients]) {
  assert.strictEqual(
    recipientFilter(
      categoryTestUsers,
      new Map([
        ["member-1", { ...baseCategorySettings, enableCustomerEventNotifications: false }],
      ]),
      "customer_alert_high_debt",
    ).size,
    0,
  );
  assert.strictEqual(
    recipientFilter(
      categoryTestUsers,
      new Map([
        ["member-1", { ...baseCategorySettings, enableUserEventNotifications: false }],
      ]),
      "user_created",
    ).size,
    0,
  );
}

const alertPreferenceAliases = {
  invoice_overdue: "invoice_alert_overdue",
  invoice_unpaid: "invoice_alert_unpaid",
  customer_alert_credit_limit: "customer_alert_credit_limit",
  customer_alert_high_debt: "customer_alert_high_debt",
  inventory_alert_out_of_stock: "inventory_alert_out_of_stock",
  inventory_alert_low_stock: "inventory_alert_low_stock",
  subscription_alert_expired: "subscription_alert_expired",
  subscription_alert_expiring_soon: "subscription_alert_expiring_soon",
  maintenance_alert_urgent: "maintenance_alert_urgent",
  maintenance_alert_overdue: "maintenance_alert_overdue",
  rental_alert_expired: "rental_alert_expired",
  rental_alert_expiring_soon: "rental_alert_expiring_soon",
  expenses_alert_pending: "expenses_alert_pending",
};
for (const [type, preferenceKey] of Object.entries(preferenceKeys)) {
  const missingPreferenceSettings = { ...baseCategorySettings };
  delete missingPreferenceSettings[preferenceKey];
  assert.strictEqual(queuedPreferenceKeys[type], preferenceKey);
  assert.strictEqual(
    queuedRecipients(
      categoryTestUsers,
      new Map([["member-1", missingPreferenceSettings]]),
      type,
    ).size,
    0,
    `${type} must remain disabled when its personal preference is absent`,
  );
  assert.strictEqual(
    queuedRecipients(
      categoryTestUsers,
      new Map([["member-1", { ...baseCategorySettings, [preferenceKey]: true }]]),
      type,
    ).size,
    1,
    `${type} must honor its personal preference`,
  );
}
for (const [type, preferenceKey] of Object.entries(alertPreferenceAliases)) {
  assert.strictEqual(allNotifierAliases[type], preferenceKey, `${type} all-notifier preference`);
  assert.strictEqual(queuedAliases[type], preferenceKey, `${type} queue preference`);
  for (const recipientFilter of [allNotifierRecipients, queuedRecipients]) {
    const recipientType =
      recipientFilter === queuedRecipients ? queuedAliases[type] || type : type;
    assert.strictEqual(
      recipientFilter(
        categoryTestUsers,
        new Map([["member-1", baseCategorySettings]]),
        recipientType,
      ).size,
      0,
      `${type} must remain disabled when its personal preference is absent`,
    );
    assert.strictEqual(
      recipientFilter(
        categoryTestUsers,
        new Map([["member-1", { ...baseCategorySettings, [preferenceKey]: true }]]),
        recipientType,
      ).size,
      1,
      `${type} must respect its enabled personal preference`,
    );
  }
}

// Keep the client-side alert gates aligned with the deployed server mapping.
const clientAlertPreferenceKeys = {
  invoice_overdue: "invoiceAlertOverdueEnabled",
  invoice_unpaid: "invoiceAlertUnpaidEnabled",
  customer_credit_limit: "customerAlertCreditLimitEnabled",
  customer_high_debt: "customerAlertOverdueCreditEnabled",
  inventory_out_of_stock: "inventoryAlertOutOfStockEnabled",
  inventory_low_stock: "inventoryAlertLowStockEnabled",
  maintenance_urgent: "maintenanceAlertUpcomingEnabled",
  maintenance_overdue: "maintenanceAlertOverdueEnabled",
  rental_expired: "rentalAlertOverdueEnabled",
  rental_expiring_soon: "rentalAlertExpiringEnabled",
  expense_pending: "expenses_alert_pending",
};
const functionSource = fs.readFileSync(path.join(__dirname, "index.js"), "utf8");
const organizationNotificationSource = functionSource.slice(
  functionSource.indexOf("exports.sendOrganizationNotification ="),
  functionSource.indexOf("exports.sendDailySubscriptionExpiryNotifications ="),
);
assert(
  !organizationNotificationSource.includes("data.scheduleKey.startsWith(\"system_\")"),
  "Client-supplied schedule keys must not grant system notification privileges",
);
assert(
  !organizationNotificationSource.includes("data?.respectUserSettings !== false"),
  "Client-supplied preferences must not bypass notification authorization",
);
assert(
  organizationNotificationSource.includes("canPerformActingNotificationAction("),
  "Organization notification sends must always check actor permissions",
);
assert(
  organizationNotificationSource.includes("actorDoc.id"),
  "A verified switched actor must not receive their own organization event notification",
);
const firebaseClientSource = fs.readFileSync(
  path.join(__dirname, "..", "lib", "core", "services", "notifications", "firebase_notification_service.dart"),
  "utf8",
);
const firebaseWebWorkerSource = fs.readFileSync(
  path.join(__dirname, "..", "web", "firebase-messaging-sw.js"),
  "utf8",
);
assert(
  firebaseWebWorkerSource.includes("firebase.initializeApp(") &&
    firebaseWebWorkerSource.includes("firebase.messaging();"),
  "Web background notifications must initialize Firebase Messaging in a service worker",
);
assert(
  firebaseClientSource.includes("serviceWorkerScriptPath: _webMessagingServiceWorker"),
  "Web token registration must use the Firebase Messaging service worker",
);
const notificationNavigationSource = fs.readFileSync(
  path.join(
    __dirname,
    "..",
    "lib",
    "core",
    "services",
    "notifications",
    "notification_navigation_service.dart",
  ),
  "utf8",
);
assert(
  organizationNotificationSource.includes(
    "notificationData.organization_email = organizationEmail",
  ),
  "Organization notification payloads must carry the server-verified organization",
);
assert(
  notificationNavigationSource.includes("data['organization_email']") &&
    notificationNavigationSource.includes("EmailNormalizationService().areEqual("),
  "Notification clicks must be rejected when they belong to another organization",
);
assert(
  firebaseClientSource.includes("'actorEmail':") &&
    firebaseClientSource.includes("switchedUid?.isNotEmpty") &&
    firebaseClientSource.includes("'actorUid': switchedUid"),
  "Role-switched organization events must send the switched member identity",
);
const selfNotificationSource = functionSource.slice(
  functionSource.indexOf("exports.sendSelfFirebaseNotification ="),
  functionSource.indexOf("exports.cancelSelfFirebaseNotification ="),
);
assert(
  selfNotificationSource.includes("selfOrganizationPreferenceByType") &&
    selfNotificationSource.includes("organizationPreference.category") &&
    selfNotificationSource.includes("notificationKey !== expectedNotificationKey"),
  "Self notifications must enforce organization preferences and reject mismatched preference keys",
);
assert(
  selfNotificationSource.includes("organization_email: organizationEmail"),
  "Self notification payloads must carry their authenticated organization",
);
for (const preferenceKey of [
  "invoiceAlertOverdueEnabled",
  "customerAlertCreditLimitEnabled",
  "inventoryAlertOutOfStockEnabled",
  "subscriptionAlertExpiredEnabled",
  "invoice_notify_new",
  "customer_notify_new",
  "user_notify_new",
]) {
  assert(
    selfNotificationSource.includes(`key: "${preferenceKey}"`),
    `Self notification gate must include ${preferenceKey}`,
  );
}

const testNotificationSource = functionSource.slice(
  functionSource.indexOf("exports.sendTestNotification ="),
);
assert(
  testNotificationSource.includes("doc.id === context.auth.uid") &&
    testNotificationSource.includes("!callerDoc || callerDoc.data()?.isActive === false"),
  "Test notifications must require an active authenticated organization member",
);
assert(
  testNotificationSource.includes("const otherUserIds = new Set(") &&
    testNotificationSource.includes(
      "getRecipientPlayerIds(allUsers, otherUserIds)",
    ),
  "Test notifications must target only the authenticated member's devices",
);

const allowedTypesMatch = functionSource.match(
  /const allowedTypes = new Set\(\[([\s\S]*?)\n    \]\);/,
);
assert(allowedTypesMatch, "Server notification allowlist must exist");
const serverAllowedTypes = new Set(
  [...allowedTypesMatch[1].matchAll(/"([^"]+)"/g)].map((match) => match[1]),
);
for (const type of emittedTypes) {
  assert(serverAllowedTypes.has(type), `${type} must be accepted by the server`);
}
const typeAliasesMatch = functionSource.match(
  /const typeAliases = \{([\s\S]*?)\n    \};/,
);
assert(typeAliasesMatch, "Server notification type aliases must exist");
const serverTypeAliases = Object.fromEntries(
  [...typeAliasesMatch[1].matchAll(/(\w+): "([^"]+)"/g)].map((match) => [
    match[1],
    match[2],
  ]),
);
for (const [alias, type] of Object.entries({
  user_notify_new: "user_created",
  user_notify_updated: "user_updated",
  user_notify_deleted: "user_deleted",
  user_notify_status: "user_status_changed",
})) {
  assert.strictEqual(serverTypeAliases[alias], type, `${alias} alias`);
}
const preferenceMapMatch = functionSource.match(
  /const typePreferenceKey = \{([\s\S]*?)\n    \};/,
);
assert(preferenceMapMatch, "Server alert preference mapping must exist");
const serverAlertPreferenceKeys = Object.fromEntries(
  [...preferenceMapMatch[1].matchAll(/(\w+): "([^"]+)"/g)].map((match) => [
    match[1],
    match[2],
  ]),
);
for (const [type, key] of Object.entries(clientAlertPreferenceKeys)) {
  assert.strictEqual(serverAlertPreferenceKeys[type], key, `${type} preference mapping`);
}
for (const [type, key] of Object.entries({
  user_created: "user_notify_new",
  user_updated: "user_notify_updated",
  user_deleted: "user_notify_deleted",
  user_status_changed: "user_notify_status",
})) {
  assert.strictEqual(serverAlertPreferenceKeys[type], key, `${type} preference mapping`);
}
const sectionMapMatch = functionSource.match(
  /const sectionForType = \{([\s\S]*?)\n    \};/,
);
assert(sectionMapMatch, "Server notification section mapping must exist");
for (const type of [
  "user_created",
  "user_updated",
  "user_deleted",
  "user_status_changed",
]) {
  assert(
    new RegExp(`${type}: "users"`).test(sectionMapMatch[1]),
    `${type} must be routed through user notification settings`,
  );
}
console.log("Permission resolution and settings parsing checks passed.");

const activeOnlyRecipients = getRecipientPlayerIds([
  { id: "active", data: { fcmToken: "active-device" } },
  { id: "inactive", data: { fcmToken: "inactive-device", isActive: false } },
], new Set());
assert.deepStrictEqual([...activeOnlyRecipients], ["active-device"]);

