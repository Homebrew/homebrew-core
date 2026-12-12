class CloudflareCli < Formula
  desc "Official CLI for the Cloudflare API and developer platform"
  homepage "https://developers.cloudflare.com/cf/"
  url "https://registry.npmjs.org/cf/-/cf-1.0.0.tgz"
  sha256 "05ec9bdfff58e45071ad28f0687f98b20b6b10be8f086b12bcf5b093121372c7"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "1e8cf06c4f723260e2f50ad41f3e39635517c019ec639f0cdf64aa0a2859201a"
    sha256 cellar: :any, arm64_golden_gate: "fdffdab97d37ef3ac267000cc1a6b28ceceb573a0207189173306ba61b6f785f"
    sha256 cellar: :any, arm64_tahoe:       "fdffdab97d37ef3ac267000cc1a6b28ceceb573a0207189173306ba61b6f785f"
    sha256 cellar: :any, arm64_sequoia:     "fdffdab97d37ef3ac267000cc1a6b28ceceb573a0207189173306ba61b6f785f"
    sha256 cellar: :any, arm64_linux:       "03b911805ffc97d406d8ce769d562eaef1bdc816d83bb6a849e10e914bbf5643"
    sha256 cellar: :any, x86_64_linux:      "e076617ec908c090618385cbbc4ffdc2217cd70a58f369c0b06601002a57e245"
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
