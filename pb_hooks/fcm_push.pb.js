// Place this file in your BosBase / PocketBase pb_hooks directory as fcm_push.pb.js
// Required server environment variables:
//   FCM_WEBHOOK_URL    = https://your-webhook-url.com/notify
//   FCM_WEBHOOK_SECRET = same value as WEBHOOK_SECRET on server.js
console.log("FCM HOOK LOADED OK");
function getStaffFcmTokens() {
  var tokens = [];
  try {
    var records = $app.findRecordsByFilter("staff_users", "fcmToken != ''", "", 200, 0);
    for (var i = 0; i < records.length; i++) {
      var token = (records[i].getString("fcmToken") || "").trim();
      if (token && tokens.indexOf(token) === -1) {
        tokens.push(token);
      }
    }
  } catch (err) {
    console.log("FCM hook: failed to load staff_users.fcmToken:", err);
  }
  return tokens;
}

function sendFcmWebhook(payload) {
  var url = ($os.getenv("FCM_WEBHOOK_URL") || "").trim();
  var secret = ($os.getenv("FCM_WEBHOOK_SECRET") || "").trim();
  if (!url || !secret) {
    console.log("FCM hook: FCM_WEBHOOK_URL or FCM_WEBHOOK_SECRET not set");
    return;
  }

  var tokens = getStaffFcmTokens();
  if (tokens.length === 0) {
    console.log("FCM hook skipped: no staff_users.fcmToken found");
    return;
  }

  payload.fcm_tokens = tokens;

  try {
    var res = $http.send({
      url: url,
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "x-webhook-secret": secret,
      },
      body: JSON.stringify(payload),
      timeout: 10,
    });
    console.log("FCM webhook status:", res.statusCode, res.raw);
  } catch (err) {
    console.log("FCM webhook error:", err);
  }
}

onRecordAfterCreateSuccess(function (e) {
  var rec = e.record;
  var status = (rec.getString("status") || "").trim().toUpperCase();
  if (status === "WAITING_AGENT") {
    sendFcmWebhook({
      collection: "support_tickets",
      ticket_id: rec.id,
      ticket_number: rec.getString("ticketNumber") || "",
      sender_name: rec.getString("requesterName") || "Customer",
      status: status,
    });
  }
  e.next();
}, "support_tickets");

onRecordAfterCreateSuccess(function (e) {
  var rec = e.record;
  var senderRole = (rec.getString("senderRole") || "").trim().toUpperCase();
  if (senderRole !== "SUPPORT" && senderRole !== "SYSTEM") {
    var msg =
      rec.getString("messageText") ||
      rec.getString("message") ||
      rec.getString("body") ||
      rec.getString("text") ||
      "New customer message";

    sendFcmWebhook({
      collection: "support_chats",
      ticket_id: rec.getString("ticket") || rec.getString("ticketId") || "",
      ticket_number: rec.getString("ticketNumber") || "",
      sender_name: rec.getString("senderName") || "Customer",
      sender_role: senderRole,
      message: msg,
    });
  }
  e.next();
}, "support_chats");
