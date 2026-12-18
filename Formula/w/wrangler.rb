class Wrangler < Formula
  desc "CLI tool for Cloudflare Workers"
  homepage "https://developers.cloudflare.com/workers/"
  url "https://registry.npmjs.org/wrangler/-/wrangler-4.176.0.tgz"
  sha256 "bacd464276fa4966c583b70280bcccc02f746b9aaf339d6c29cb14b64d447356"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "1055b7d4c6c2f92648da2e300a03f2ddc5a79344014e7fac8df68ce4f87d56d5"
    sha256 cellar: :any, arm64_golden_gate: "9126344a2b182be3e23f09d9edc33ce078777b70a6ecef9629fb5de737088ad9"
    sha256 cellar: :any, arm64_tahoe:       "9126344a2b182be3e23f09d9edc33ce078777b70a6ecef9629fb5de737088ad9"
    sha256 cellar: :any, arm64_sequoia:     "9126344a2b182be3e23f09d9edc33ce078777b70a6ecef9629fb5de737088ad9"
    sha256 cellar: :any, arm64_linux:       "005efa22cf48b57a6ac6063043767f26d0960c11b9fc024a8332fd533dfce0ab"
    sha256 cellar: :any, x86_64_linux:      "4789e98072df6145ecc4f07b868d897f0b4c4cdf20a992fb0aae6889024fcaf1"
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
