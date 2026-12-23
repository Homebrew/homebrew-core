class CloudflareCli < Formula
  desc "Official CLI for the Cloudflare API and developer platform"
  homepage "https://developers.cloudflare.com/cf/"
  url "https://registry.npmjs.org/cf/-/cf-1.3.0.tgz"
  sha256 "55db9f74243d0606c59734f736b5466b61023c7be60b4ba0ed0f12ced7932099"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "2b8352a160451fb33615cbe51fbbcdf9d331a496c98cf5ebfc72af2a32734941"
    sha256 cellar: :any, arm64_golden_gate: "bbf8558a3cb094334b2f4e044325339ef0094a4e0e5630f4aaf505d6eeb365c1"
    sha256 cellar: :any, arm64_tahoe:       "bbf8558a3cb094334b2f4e044325339ef0094a4e0e5630f4aaf505d6eeb365c1"
    sha256 cellar: :any, arm64_sequoia:     "bbf8558a3cb094334b2f4e044325339ef0094a4e0e5630f4aaf505d6eeb365c1"
    sha256 cellar: :any, arm64_linux:       "b9166815759042af50d56763ffee349810f9ccb46248202706ed57f65b8b24a6"
    sha256 cellar: :any, x86_64_linux:      "71ecea5ab24892d4296a2ac391119e6c49d50a973d5f618c683db1ed4254f78d"
  end

  depends_on "node"
  depends_on "workerd"

  conflicts_with "cf", "cloudfoundry-cli", because: "both install `cf` binaries"

  # The test runs local KV through `workerd` on localhost.
  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Use Homebrew's `workerd` instead of the prebuilt one from npm
    libexec.glob("lib/node_modules/cf/node_modules/@cloudflare/workerd-*/bin/workerd").each do |workerd|
      ln_sf (formula_opt_bin("workerd")/"workerd").relative_path_from(workerd.dirname), workerd
    end

    generate_completions_from_executable(bin/"cf", "complete", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cf --version")
    assert_match "/zones/{zone_id}/dns_records", shell_output("#{bin}/cf schema dns records list")

    # Local KV watches miniflare's dev registry: poll instead of using FSEvents,
    # which the `brew test` sandbox denies
    ENV["CHOKIDAR_USEPOLLING"] = "1" if OS.mac?
    namespace = "0123456789abcdef0123456789abcdef"
    system bin/"cf", "kv", "keys", "put", "--local", "--persist-to", "state",
           "--namespace-id", namespace, "greeting", "--body", "hello"
    assert_match '"name": "greeting"',
                 shell_output("#{bin}/cf kv keys list --local --persist-to state --namespace-id #{namespace}")

    (testpath/"wrangler.toml").write <<~TOML
      name = "brewtest"
      main = "src/index.js"
      compatibility_date = "2026-12-01"

      [vars]
      GREETING = "hello"
    TOML
    (testpath/"package.json").write <<~JSON
      { "name": "brewtest", "private": true, "devDependencies": { "cf": "#{version}" } }
    JSON

    system bin/"cf", "migrate"
    config = (testpath/"cloudflare.config.ts").read
    assert_match 'compatibilityDate: "2026-12-01"', config
    assert_match 'GREETING: bindings.text("hello")', config
  end
end
