defmodule Newton.MixProject do
  use Mix.Project

  def project do
    [
      app: :newton,
      version: "0.1.0",
      elixir: "~> 1.15",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      compilers: [:phoenix_live_view, :seo_jsonld] ++ Mix.compilers(),
      listeners: [Phoenix.CodeReloader],
      # precommit runs in :test, so Dialyzer also sees the mix task and the
      # ExUnit-based test support files — add both apps to the PLT.
      dialyzer: [
        plt_add_apps: [:mix, :ex_unit],
        ignore_warnings: ".dialyzer_ignore.exs",
        list_unused_filters: true
      ]
    ]
  end

  # Configuration for the OTP application.
  #
  # Type `mix help compile.app` for more information.
  def application do
    [
      mod: {Newton.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  def cli do
    [
      preferred_envs: [precommit: :test]
    ]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # Specifies your project dependencies.
  #
  # Type `mix help deps` for examples and options.
  defp deps do
    [
      {:error_tracker, "~> 0.9"},
      {:tidewave, "~> 0.6", only: [:dev]},
      {:bcrypt_elixir, "~> 4.0"},
      {:phoenix, "~> 1.8.5"},
      {:phoenix_ecto, "~> 4.5"},
      {:ecto_sql, "~> 3.13"},
      {:postgrex, ">= 0.0.0"},
      {:phoenix_html, "~> 4.1"},
      {:phoenix_live_reload, "~> 1.2", only: :dev},
      {:phoenix_live_view, "~> 1.2.13"},
      {:lazy_html, ">= 0.1.0", only: :test},
      {:phoenix_live_dashboard, "~> 0.9.0"},
      {:esbuild, "~> 0.10", runtime: Mix.env() == :dev},
      {:tailwind, "~> 0.3", runtime: Mix.env() == :dev},
      {:heroicons,
       github: "tailwindlabs/heroicons",
       tag: "v2.2.0",
       sparse: "optimized",
       app: false,
       compile: false,
       depth: 1},
      {:swoosh, "~> 1.16"},
      {:req, "~> 0.5"},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.0"},
      {:gettext, "~> 1.0"},
      {:jason, "~> 1.2"},
      {:mdex, "~> 0.16"},
      {:mdex_native, "~> 0.5"},
      {:image, "~> 1.3"},
      {:dns_cluster, "~> 0.3.1"},
      {:bandit, "~> 1.5"},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false},
      {:wax_, "~> 0.7"},
      {:lumis, "~> 0.10"},
      {:lumis_wasm_bundle_web, "~> 0.1"},
      {:lumis_wasm_bash, "~> 0.26.0"},
      {:lumis_wasm_c, "~> 0.26.0"},
      {:lumis_wasm_comment, "~> 0.26.0"},
      {:lumis_wasm_elixir, "~> 0.26.0"},
      {:lumis_wasm_ruby, "~> 0.26.0"},
      {:lumis_wasm_vim, "~> 0.26.0"},
      {:phoenix_seo, "~> 0.3.0-rc.0"},
      {:xml_builder, "~> 2.4"},
      {:prom_ex, "~> 1.12"},
      # PromEx's standalone metrics server (prod, port 9091) serves via
      # Plug.Cowboy, not Bandit — an optional dep PromEx resolves at runtime,
      # so nothing fails at compile time without it.
      {:plug_cowboy, "~> 2.7"},
      {:tzdata, "~> 1.1"},
      {:anubis_mcp, "~> 2.0"}
    ]
  end

  # Aliases are shortcuts or tasks specific to the current project.
  # For example, to install project dependencies and perform other setup tasks, run:
  #
  #     $ mix setup
  #
  # See the documentation for `Mix` for more info on aliases.
  defp aliases do
    [
      setup: ["deps.get", "ecto.setup", "assets.setup", "assets.build"],
      "ecto.setup": ["ecto.create", "ecto.migrate", "run priv/repo/seeds.exs"],
      "ecto.reset": ["ecto.drop", "ecto.setup"],
      test: ["ecto.create --quiet", "ecto.migrate --quiet", "test"],
      "assets.setup": ["tailwind.install --if-missing", "esbuild.install --if-missing"],
      "assets.build": ["compile", "tailwind newton", "esbuild newton"],
      "assets.deploy": [
        "tailwind newton --minify",
        "esbuild newton --minify",
        "phx.digest"
      ],
      precommit: [
        "compile --warnings-as-errors",
        "deps.unlock --unused",
        "format",
        "credo --strict",
        "test",
        "cmd --cd assets pnpm format",
        "cmd --cd assets pnpm lint",
        "cmd --cd assets pnpm test",
        "dialyzer"
      ]
    ]
  end
end
