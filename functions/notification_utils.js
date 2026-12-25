function normalizeOrganizationEmail(email) {
  if (typeof email !== "string") return "";
  const parts = email.trim().toLowerCase().split("@");
  if (parts.length !== 2) return "";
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

function playerIdsFor(userData) {
  const ids = new Set();
  const legacyId = userData.oneSignalPlayerId;
  if (typeof legacyId === "string" && legacyId.trim()) ids.add(legacyId.trim());
  if (Array.isArray(userData.oneSignalPlayerIds)) {
    for (const playerId of userData.oneSignalPlayerIds) {
      if (typeof playerId === "string" && playerId.trim()) {
        ids.add(playerId.trim());
      }
    }
  }
  return ids;
}

function getRecipientPlayerIds(
  users,
  excludedUserIds = new Set(),
  optedOutUserIds = new Set(),
) {
  const excludedPlayerIds = new Set();
  for (const user of users) {
    const data = user.data || {};
    if (
      excludedUserIds.has(user.id) ||
      optedOutUserIds.has(user.id) ||
      data.notificationEnabled === false ||
      data.isActive === false
    ) {
      for (const playerId of playerIdsFor(data)) excludedPlayerIds.add(playerId);
    }
  }

  const recipients = new Set();
  for (const user of users) {
    const data = user.data || {};
    if (
      excludedUserIds.has(user.id) ||
      optedOutUserIds.has(user.id) ||
      data.notificationEnabled === false ||
      data.isActive === false
    ) continue;
    for (const playerId of playerIdsFor(data)) {
      if (!excludedPlayerIds.has(playerId)) recipients.add(playerId);
    }
  }
  return recipients;
}

function resolveUserPermissions(userData, rolesById) {
  const customPermissions = Array.isArray(userData.customPermissions)
    ? userData.customPermissions
    : Array.isArray(userData.additionalPermissions)
      ? userData.additionalPermissions
      : [];
  if (customPermissions.length > 0) return new Set(customPermissions);

  const roleIds = Array.isArray(userData.roleIds) && userData.roleIds.length > 0
    ? userData.roleIds
    : typeof userData.accessCode === "string" && userData.accessCode.trim()
      ? [userData.accessCode.trim()]
      : [];
  const permissions = new Set();
  for (const roleId of roleIds) {
    const role = rolesById.get(roleId);
    if (role && role.isActive !== false && Array.isArray(role.permissions)) {
      for (const permission of role.permissions) permissions.add(permission);
    }
  }
  return permissions;
}

function canPerformNotificationAction(userData, rolesById, allowedPermissions) {
  const permissions = resolveUserPermissions(userData, rolesById);
  return permissions.has("admin") || permissions.has("super_admin") ||
    allowedPermissions.some((permission) => permissions.has(permission));
}

function canPerformActingNotificationAction(
  actorData,
  authenticatedData,
  rolesById,
  allowedPermissions,
  isSwitchedActor,
) {
  if (!canPerformNotificationAction(actorData, rolesById, allowedPermissions)) {
    return false;
  }
  return !isSwitchedActor ||
    canPerformNotificationAction(authenticatedData, rolesById, allowedPermissions);
}

function isSettingEnabled(settings, key, defaultValue) {
  if (!settings || settings[key] === undefined || settings[key] === null) return defaultValue;
  return settings[key] === true || String(settings[key]).toLowerCase() === "true";
}

function notificationCategoryPreferenceKey(type) {
  if (typeof type !== "string") return null;
  if (type.startsWith("customer_")) return "enableCustomerEventNotifications";
  if (type.startsWith("user_")) return "enableUserEventNotifications";
  return null;
}

const notificationPreferenceKeysByType = {
  invoice_notify_new: "invoice_notify_new",
  invoice_created: "invoice_notify_new",
  invoice: "invoice_notify_new",
  invoice_notify_paid: "invoice_notify_paid",
  invoice_paid: "invoice_notify_paid",
  invoice_notify_updated: "invoice_notify_updated",
  invoice_updated: "invoice_notify_updated",
  invoice_notify_deleted: "invoice_notify_deleted",
  invoice_deleted: "invoice_notify_deleted",
  invoice_notify_cash: "invoice_notify_cash",
  invoice_cash: "invoice_notify_cash",
  invoice_alert_overdue: "invoice_alert_overdue",
  invoice_overdue: "invoice_alert_overdue",
  invoice_alert_unpaid: "invoice_alert_unpaid",
  invoice_unpaid: "invoice_alert_unpaid",
  customer_notify_new: "customer_notify_new",
  customer_created: "customer_notify_new",
  customer: "customer_notify_new",
  customer_notify_zero_balance: "customer_notify_zero_balance",
  customer_zero_balance: "customer_notify_zero_balance",
  customer_notify_updated: "customer_notify_updated",
  customer_updated: "customer_notify_updated",
  customer_notify_deleted: "customer_notify_deleted",
  customer_deleted: "customer_notify_deleted",
  customer_notify_cash_invoice: "customer_notify_cash_invoice",
  customer_cash_invoice: "customer_notify_cash_invoice",
  customer_alert_credit_limit: "customer_alert_credit_limit",
  customer_credit_limit: "customer_alert_credit_limit",
  customer_alert_high_debt: "customer_alert_high_debt",
  customer_high_debt: "customer_alert_high_debt",
  user_notify_new: "user_notify_new",
  user_created: "user_notify_new",
  user: "user_notify_new",
  user_notify_updated: "user_notify_updated",
  user_updated: "user_notify_updated",
  user_notify_deleted: "user_notify_deleted",
  user_deleted: "user_notify_deleted",
  user_notify_status: "user_notify_status",
  user_status_changed: "user_notify_status",
  inventory_notify_new: "inventory_notify_new",
  inventory_product_created: "inventory_notify_new",
  inventory: "inventory_notify_new",
  inventory_notify_deleted: "inventory_notify_deleted",
  inventory_product_deleted: "inventory_notify_deleted",
  inventory_notify_quantity_update: "inventory_notify_quantity_update",
  inventory_quantity_updated: "inventory_notify_quantity_update",
  inventory_alert_out_of_stock: "inventory_alert_out_of_stock",
  inventory_out_of_stock: "inventory_alert_out_of_stock",
  inventory_alert_low_stock: "inventory_alert_low_stock",
  inventory_low_stock: "inventory_alert_low_stock",
  subscription_notify_new: "subscription_notify_new",
  subscription_created: "subscription_notify_new",
  subscription: "subscription_notify_new",
  subscription_notify_updated: "subscription_notify_updated",
  subscription_updated: "subscription_notify_updated",
  subscription_notify_renewed: "subscription_notify_renewed",
  subscription_renewed: "subscription_notify_renewed",
  subscription_notify_deleted: "subscription_notify_deleted",
  subscription_deleted: "subscription_notify_deleted",
  subscription_alert_expired: "subscription_alert_expired",
  subscription_alert_expiring_soon: "subscription_alert_expiring_soon",
  maintenance_notify_new: "maintenance_notify_new",
  maintenance_created: "maintenance_notify_new",
  maintenance: "maintenance_notify_new",
  maintenance_notify_updated: "maintenance_notify_updated",
  maintenance_updated: "maintenance_notify_updated",
  maintenance_notify_deleted: "maintenance_notify_deleted",
  maintenance_deleted: "maintenance_notify_deleted",
  maintenance_notify_completed: "maintenance_notify_completed",
  maintenance_completed: "maintenance_notify_completed",
  maintenance_alert_urgent: "maintenance_alert_urgent",
  maintenance_urgent: "maintenance_alert_urgent",
  maintenance_alert_overdue: "maintenance_alert_overdue",
  maintenance_overdue: "maintenance_alert_overdue",
  rental_notify_new: "rental_notify_new",
  rental_created: "rental_notify_new",
  rental: "rental_notify_new",
  rental_notify_updated: "rental_notify_updated",
  rental_updated: "rental_notify_updated",
  rental_notify_deleted: "rental_notify_deleted",
  rental_deleted: "rental_notify_deleted",
  rental_notify_returned: "rental_notify_returned",
  rental_returned: "rental_notify_returned",
  rental_alert_expired: "rental_alert_expired",
  rental_expired: "rental_alert_expired",
  rental_alert_expiring_soon: "rental_alert_expiring_soon",
  rental_expiring_soon: "rental_alert_expiring_soon",
  expenses_notify_new: "expenses_notify_new",
  expense_created: "expenses_notify_new",
  expenses: "expenses_notify_new",
  expenses_notify_updated: "expenses_notify_updated",
  expense_updated: "expenses_notify_updated",
  expenses_notify_deleted: "expenses_notify_deleted",
  expense_deleted: "expenses_notify_deleted",
  expense_pending: "expenses_alert_pending",
  expenses_alert_pending: "expenses_alert_pending",
  test_notification: "enableNotifications",
};

function notificationPreferenceKeyForType(type) {
  if (typeof type !== "string") return "";
  return notificationPreferenceKeysByType[type] || type;
}

function personalAlertPreferenceKey(type) {
  const preferenceKeys = {
    invoice_overdue: "invoice_alert_overdue",
    invoice_unpaid: "invoice_alert_unpaid",
    customer_credit_limit: "customer_alert_credit_limit",
    customer_high_debt: "customer_alert_high_debt",
    inventory_out_of_stock: "inventory_alert_out_of_stock",
    inventory_low_stock: "inventory_alert_low_stock",
    maintenance_urgent: "maintenance_alert_urgent",
    maintenance_overdue: "maintenance_alert_overdue",
    rental_expired: "rental_alert_expired",
    rental_expiring_soon: "rental_alert_expiring_soon",
    expense_pending: "expenses_alert_pending",
  };
  return preferenceKeys[type] || null;
}

module.exports = {
  normalizeOrganizationEmail,
  playerIdsFor,
  getRecipientPlayerIds,
  resolveUserPermissions,
  canPerformNotificationAction,
  canPerformActingNotificationAction,
  isSettingEnabled,
  notificationCategoryPreferenceKey,
  notificationPreferenceKeyForType,
  personalAlertPreferenceKey,
};
