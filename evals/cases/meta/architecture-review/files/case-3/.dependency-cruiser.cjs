module.exports = {
  forbidden: [
    {
      name: "no-domain-to-infra",
      from: { path: "^src/domain" },
      to: { path: "^src/infra" },
    },
    {
      name: "no-circular",
      from: {},
      to: { circular: true },
    },
  ],
};
