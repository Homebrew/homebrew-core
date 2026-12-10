class Wrangler < Formula
  desc "CLI tool for Cloudflare Workers"
  homepage "https://developers.cloudflare.com/workers/"
  url "https://registry.npmjs.org/wrangler/-/wrangler-4.173.1.tgz"
  sha256 "08cf83eeaaec70b06f878bfbd5e810c2dbff71bd126c7e012ba084f440749327"
  license any_of: ["Apache-2.0", "MIT"]
  revision 1

  bottle do
    manifest_sha256 "0d386fcad29a37108f1165c51acebed4790ede41dad99340a9f27e818f74828c"
    sha256 cellar: :any, arm64_golden_gate: "760cc1be444b0c2b4a10b440e1d9cb9a35ea64eada33a78121d02ee979b7c078"
    sha256 cellar: :any, arm64_tahoe:       "760cc1be444b0c2b4a10b440e1d9cb9a35ea64eada33a78121d02ee979b7c078"
    sha256 cellar: :any, arm64_sequoia:     "760cc1be444b0c2b4a10b440e1d9cb9a35ea64eada33a78121d02ee979b7c078"
    sha256 cellar: :any, arm64_linux:       "7e6fff5fc7b93063134ce5614de985f733007518673f8234f605b087119ef7b2"
    sha256 cellar: :any, x86_64_linux:      "14a4c8ed088deb267777982796359c85850517da418d7ec275096d57cdf66588"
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
