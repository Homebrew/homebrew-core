class CloudflareCli < Formula
  desc "Official CLI for the Cloudflare API and developer platform"
  homepage "https://developers.cloudflare.com/cf/"
  url "https://registry.npmjs.org/cf/-/cf-1.1.0.tgz"
  sha256 "c182ed45982e23f50ee88f0c75602b8a40d775a6b847f2b7c4f05fe78dc1e081"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "7d40695ffce8ff3b718c2f7fe1bdfd6b1af983ab61127cad0bd628eba055ffad"
    sha256 cellar: :any, arm64_golden_gate: "244c40aa2b52b6c32d3948c17e9b1b2880c375f4b4c342a56e467682cd711014"
    sha256 cellar: :any, arm64_tahoe:       "244c40aa2b52b6c32d3948c17e9b1b2880c375f4b4c342a56e467682cd711014"
    sha256 cellar: :any, arm64_sequoia:     "244c40aa2b52b6c32d3948c17e9b1b2880c375f4b4c342a56e467682cd711014"
    sha256 cellar: :any, arm64_linux:       "fe202cce63b37f9f1e709c418eb53f563824bd0bcd23a0b85f3835370017efeb"
    sha256 cellar: :any, x86_64_linux:      "860cbd8246fff915ea6864d409e40c6594f7cee2da253e9a72663ee6eca5ee52"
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
