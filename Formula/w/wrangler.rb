class Wrangler < Formula
  desc "CLI tool for Cloudflare Workers"
  homepage "https://developers.cloudflare.com/workers/"
  url "https://registry.npmjs.org/wrangler/-/wrangler-4.176.2.tgz"
  sha256 "7ea17ca7a99244c2cc28ee3657131e6beaa9b670caf19932a53993dfba594647"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "688e79f9b1aa4cf01afb9f372981e5ef6c3659b9ab01635f24cf605452c20be2"
    sha256 cellar: :any, arm64_golden_gate: "f3cf1854e00b6757e03c7f7ae8207f2a31a8e32f83d16a10b3b82062b722ff01"
    sha256 cellar: :any, arm64_tahoe:       "f3cf1854e00b6757e03c7f7ae8207f2a31a8e32f83d16a10b3b82062b722ff01"
    sha256 cellar: :any, arm64_sequoia:     "f3cf1854e00b6757e03c7f7ae8207f2a31a8e32f83d16a10b3b82062b722ff01"
    sha256 cellar: :any, arm64_linux:       "a7d50827031d2a4948ff4d2f7a651affc96d7389dfbc7d196f9ba8bdfdbe368a"
    sha256 cellar: :any, x86_64_linux:      "984cd7e9e4c5c153e4d58108379ce4f3f7df6123516eb6703390422ef9516a80"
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
