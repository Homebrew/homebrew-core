class Wrangler < Formula
  desc "CLI tool for Cloudflare Workers"
  homepage "https://developers.cloudflare.com/workers/"
  url "https://registry.npmjs.org/wrangler/-/wrangler-4.176.1.tgz"
  sha256 "215db10dd747cb33e5b945a2554febe4eaa602afde8d3eeeb1f20b2934ecd2bb"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "6454dffd706971e3165cd9c8636ba7b0671d198448216630d0b8028ec1536c41"
    sha256 cellar: :any, arm64_golden_gate: "a439ec6bc98710f2982ef2325a3e70f71d70570159b772a71863e20b89830060"
    sha256 cellar: :any, arm64_tahoe:       "a439ec6bc98710f2982ef2325a3e70f71d70570159b772a71863e20b89830060"
    sha256 cellar: :any, arm64_sequoia:     "a439ec6bc98710f2982ef2325a3e70f71d70570159b772a71863e20b89830060"
    sha256 cellar: :any, arm64_linux:       "5a24797fb031c2de2c2fb2431a9c3dd9ea9c45ec1ca9e5ccfc50929c55714b87"
    sha256 cellar: :any, x86_64_linux:      "d540700cdb4a7664225b5e6c9ff672f0335c0a13c735a3fe754638c9d38a8979"
  end

  depends_on "node"
  depends_on "workerd"

  # The test runs a Worker through `workerd` on localhost.
  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir["#{libexec}/bin/wrangler*"]

    node_modules = libexec/"lib/node_modules/wrangler/node_modules"
    deuniversalize_machos node_modules/"fsevents/fsevents.node" if OS.mac?

    # Use Homebrew's `workerd` instead of the prebuilt one from npm
    node_modules.glob("@cloudflare/workerd-*/bin/workerd").each do |workerd|
      ln_sf (formula_opt_bin("workerd")/"workerd").relative_path_from(workerd.dirname), workerd
    end

    generate_completions_from_executable(bin/"wrangler", "complete", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/wrangler -v")
    assert_match "Required Worker name missing", shell_output("#{bin}/wrangler secret list 2>&1", 1)

    (testpath/"index.js").write <<~JS
      export default {
        async fetch() {
          return new Response("Hello from wrangler!");
        }
      };
    JS
    # Without a compatibility date `wrangler dev` uses its default, which `workerd` must support.
    port = free_port
    pid = spawn bin/"wrangler", "dev", "index.js", "--ip", "127.0.0.1", "--port", port.to_s
    begin
      assert_equal "Hello from wrangler!", shell_output("curl --silent --retry 15 --retry-connrefused " \
                                                        "--retry-delay 1 http://127.0.0.1:#{port}")
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
