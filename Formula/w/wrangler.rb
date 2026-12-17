class Wrangler < Formula
  desc "CLI tool for Cloudflare Workers"
  homepage "https://developers.cloudflare.com/workers/"
  url "https://registry.npmjs.org/wrangler/-/wrangler-4.174.0.tgz"
  sha256 "c2f7264015a103b2ad212a44b3af9374a2c9a8bc211090514e0544403447fc74"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "51b94b64a9e6e78610a60c576b19acef68a391139e37c3a10da0293e4c629600"
    sha256 cellar: :any, arm64_golden_gate: "813a5ce123a80b107ccee1cbad1eff79452824fd4ea3ce5a4453c52e3d2d08f2"
    sha256 cellar: :any, arm64_tahoe:       "813a5ce123a80b107ccee1cbad1eff79452824fd4ea3ce5a4453c52e3d2d08f2"
    sha256 cellar: :any, arm64_sequoia:     "813a5ce123a80b107ccee1cbad1eff79452824fd4ea3ce5a4453c52e3d2d08f2"
    sha256 cellar: :any, arm64_linux:       "053e1378d6455827bf1c99416878bb815b176b1409db0e0d76d9faba94b3a89a"
    sha256 cellar: :any, x86_64_linux:      "90376f4a1ee2b4d3142514373bbccb6e449b75a3b55c9c7f445c30d1c3b45920"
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
