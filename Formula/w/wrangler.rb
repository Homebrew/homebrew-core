class Wrangler < Formula
  desc "CLI tool for Cloudflare Workers"
  homepage "https://developers.cloudflare.com/workers/"
  url "https://registry.npmjs.org/wrangler/-/wrangler-4.176.0.tgz"
  sha256 "bacd464276fa4966c583b70280bcccc02f746b9aaf339d6c29cb14b64d447356"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "f555f3ea7d1e29f398d0cdaf16b54401af7ba09015f509ddc2891a12fcff154d"
    sha256 cellar: :any, arm64_golden_gate: "d5676a23aa0f0f4a43260edbe264cc86b6a20ef6e7ce832d3e05ab3dc0cf2845"
    sha256 cellar: :any, arm64_tahoe:       "d5676a23aa0f0f4a43260edbe264cc86b6a20ef6e7ce832d3e05ab3dc0cf2845"
    sha256 cellar: :any, arm64_sequoia:     "d5676a23aa0f0f4a43260edbe264cc86b6a20ef6e7ce832d3e05ab3dc0cf2845"
    sha256 cellar: :any, arm64_linux:       "a14ddb4b9c5bd5d720fa5335341140ccac9b65554b7bbcb70beec41824fdb9ea"
    sha256 cellar: :any, x86_64_linux:      "73d7e7507a6bf8a7ada6b05fb5ca84cabe8575f3ef73cb54f0efa8071e642c31"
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
