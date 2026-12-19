package vn.gotogether.notifications.service;

/** Một thông báo vừa lưu, chờ gửi đẩy. */
record NotificationCreated(long id, long userId, String body, String route) {}
