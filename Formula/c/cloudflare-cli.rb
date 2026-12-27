class CloudflareCli < Formula
  desc "Official CLI for the Cloudflare API and developer platform"
  homepage "https://developers.cloudflare.com/cf/"
  url "https://registry.npmjs.org/cf/-/cf-1.4.0.tgz"
  sha256 "a7a2f64e0043575a95d843e843a4d09d23a216852ddc2ff5123383733ea90ec5"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "9443c13c04208d27ffbd17d1f79da3b4d1d7e6823d7229d0b414cfc87501bef7"
    sha256 cellar: :any, arm64_golden_gate: "aa8c1b2980ef5dcac59bdfff7282e2dba3cb7198926b5f16a7c9f580391fb79b"
    sha256 cellar: :any, arm64_tahoe:       "aa8c1b2980ef5dcac59bdfff7282e2dba3cb7198926b5f16a7c9f580391fb79b"
    sha256 cellar: :any, arm64_sequoia:     "aa8c1b2980ef5dcac59bdfff7282e2dba3cb7198926b5f16a7c9f580391fb79b"
    sha256 cellar: :any, arm64_linux:       "86a91ce523a69ad51710437e52b75efe72886a8ef9019882cf5f462f829f32c0"
    sha256 cellar: :any, x86_64_linux:      "0e17c1ae47a95e4ec5d296a7478b0a1901187ab5e127a7f1867f9ff4de4199e3"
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
