class Wrangler < Formula
  desc "CLI tool for Cloudflare Workers"
  homepage "https://developers.cloudflare.com/workers/"
  url "https://registry.npmjs.org/wrangler/-/wrangler-4.177.0.tgz"
  sha256 "bca6e7097004930c85db9fff6fbbab12dd7422564423c060a58d69a65a8ca98e"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "4d96a85f77e0a56cb6e4e3c4f127af975f1644c035eba7b08ac93755152a9cfc"
    sha256 cellar: :any, arm64_golden_gate: "2ba283b4db063d926c984e68114f48d2e488bd10c4808b1d76876b5fe81585c0"
    sha256 cellar: :any, arm64_tahoe:       "2ba283b4db063d926c984e68114f48d2e488bd10c4808b1d76876b5fe81585c0"
    sha256 cellar: :any, arm64_sequoia:     "2ba283b4db063d926c984e68114f48d2e488bd10c4808b1d76876b5fe81585c0"
    sha256 cellar: :any, arm64_linux:       "cf3fc1fd147a6761b7f21a01417262565e6b10e4256b58036404269dc6a5f6a0"
    sha256 cellar: :any, x86_64_linux:      "7a39ef6811c294cf2145a9b17f5386ce6698572e97314d18f557c04614b5dc69"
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
