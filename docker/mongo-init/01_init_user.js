// Create an app user rather than run as root admin
db.createUser({
  user: "app_user",
  pwd: "AppPassword123",
  roles: [
    {
      role: "readWrite",
      db: "lingua_franca",
    },
  ],
});
