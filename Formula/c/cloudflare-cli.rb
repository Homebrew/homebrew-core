class CloudflareCli < Formula
  desc "Official CLI for the Cloudflare API and developer platform"
  homepage "https://developers.cloudflare.com/cf/"
  url "https://registry.npmjs.org/cf/-/cf-1.2.0.tgz"
  sha256 "ac12d50a31fe51359c298632cf9a74670194366dbf414bcfb2c304b99907a951"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "c05742c157376a641cf7b326930224d088b7b75a305bbc7b3c4a8d9e0076e291"
    sha256 cellar: :any, arm64_golden_gate: "24340e9c12fb783af9797ed2c2eb1cce4874ae90ef83b0d1f035072bc41fa889"
    sha256 cellar: :any, arm64_tahoe:       "24340e9c12fb783af9797ed2c2eb1cce4874ae90ef83b0d1f035072bc41fa889"
    sha256 cellar: :any, arm64_sequoia:     "24340e9c12fb783af9797ed2c2eb1cce4874ae90ef83b0d1f035072bc41fa889"
    sha256 cellar: :any, arm64_linux:       "f27dd105d49589dfca32eb10ef86d47130fb5855fa2d0ee2266347337b6a9ee5"
    sha256 cellar: :any, x86_64_linux:      "f38e3687424475ade413526bfd6258a2b2a2564533d64eee1d062ca4116d13ab"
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
