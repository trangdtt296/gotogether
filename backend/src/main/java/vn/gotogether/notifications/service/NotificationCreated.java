package vn.gotogether.notifications.service;

import vn.gotogether.notifications.api.NotificationApi.Category;

/** Một thông báo vừa lưu, chờ gửi đẩy. */
record NotificationCreated(
    long id, long userId, String type, Category category, String body, String route) {}
